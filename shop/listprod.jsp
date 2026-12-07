<%@ page import="java.sql.*,java.net.URLEncoder,java.math.BigDecimal" %>
<%@ page import="java.text.NumberFormat,java.util.ArrayList,java.util.List" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Jun and Logan's Grocery</title>
</head>
<body>
<%@ include file="header.jsp" %>

<h2>Search for the products you want to buy:</h2>

<%
// Advanced search (Lab 10): name keyword, category filter, price range, sorting.
// Read every value before the form so the form keeps what the user picked.
String name = request.getParameter("productName");
String sort = request.getParameter("sort");
String categoryText = request.getParameter("categoryId");
String minText = request.getParameter("minPrice");
String maxText = request.getParameter("maxPrice");
if (name == null) name = "";
if (sort == null) sort = "name";
if (minText == null) minText = "";
if (maxText == null) maxText = "";

// Validate the category id (0 = all categories)
int categoryId = 0;
try { categoryId = Integer.parseInt(categoryText == null ? "0" : categoryText.trim()); }
catch (NumberFormatException e) { categoryId = 0; }

// Validate the price range; a bad value is reported and ignored
List<String> searchErrors = new ArrayList<>();
BigDecimal minPrice = null, maxPrice = null;
try { if (!minText.trim().isEmpty()) minPrice = new BigDecimal(minText.trim()); }
catch (NumberFormatException e) { searchErrors.add("Minimum price must be a number."); }
try { if (!maxText.trim().isEmpty()) maxPrice = new BigDecimal(maxText.trim()); }
catch (NumberFormatException e) { searchErrors.add("Maximum price must be a number."); }
if (minPrice != null && minPrice.signum() < 0) { searchErrors.add("Minimum price cannot be negative."); minPrice = null; }
if (maxPrice != null && maxPrice.signum() < 0) { searchErrors.add("Maximum price cannot be negative."); maxPrice = null; }
if (minPrice != null && maxPrice != null && minPrice.compareTo(maxPrice) > 0) {
    searchErrors.add("Minimum price is higher than maximum price, so the price range was ignored.");
    minPrice = null; maxPrice = null;
}

// Load categories for the dropdown
List<Integer> catIds = new ArrayList<>();
List<String> catNames = new ArrayList<>();
try (Connection con = getConnection();
     PreparedStatement ps = con.prepareStatement("SELECT categoryId, categoryName FROM category ORDER BY categoryName");
     ResultSet rs = ps.executeQuery()) {
    while (rs.next()) {
        catIds.add(rs.getInt(1));
        catNames.add(rs.getString(2));
    }
} catch (SQLException e) {
    application.log("Error loading categories", e);
}
%>

<form method="get" action="listprod.jsp">
    <p>
        <input type="text" name="productName" size="40" placeholder="Product name" value="<%= escapeHtml(name) %>">
        <select name="categoryId">
            <option value="0">All categories</option>
<%  for (int i = 0; i < catIds.size(); i++) { %>
            <option value="<%= catIds.get(i) %>" <%= catIds.get(i) == categoryId ? "selected" : "" %>><%= escapeHtml(catNames.get(i)) %></option>
<%  } %>
        </select>
    </p>
    <p>
        Price from $<input type="number" name="minPrice" min="0" step="0.01" style="width:80px" value="<%= escapeHtml(minText) %>">
        to $<input type="number" name="maxPrice" min="0" step="0.01" style="width:80px" value="<%= escapeHtml(maxText) %>">
        Sort by
        <select name="sort">
            <option value="name" <%= sort.equals("name") ? "selected" : "" %>>Name (A-Z)</option>
            <option value="name_desc" <%= sort.equals("name_desc") ? "selected" : "" %>>Name (Z-A)</option>
            <option value="price_asc" <%= sort.equals("price_asc") ? "selected" : "" %>>Price: Low to High</option>
            <option value="price_desc" <%= sort.equals("price_desc") ? "selected" : "" %>>Price: High to Low</option>
            <option value="popular" <%= sort.equals("popular") ? "selected" : "" %>>Best Selling</option>
            <option value="rating" <%= sort.equals("rating") ? "selected" : "" %>>Highest Rated</option>
        </select>
        <input type="submit" value="Search">
        <a href="listprod.jsp">Clear</a>
    </p>
</form>

<%
for (String err : searchErrors)
    out.println("<p style='color:#b00'>" + escapeHtml(err) + "</p>");

// Build the query. User values only go in as ? parameters.
// The sold/rating subqueries are used for the Best Selling and Highest Rated sorts.
StringBuilder sql = new StringBuilder(
    "SELECT p.productId, p.productName, p.productPrice, c.categoryName, "
  + "ISNULL(s.totalSold, 0) AS totalSold, r.avgRating, ISNULL(r.numReviews, 0) AS numReviews "
  + "FROM product p "
  + "LEFT JOIN category c ON p.categoryId = c.categoryId "
  + "LEFT JOIN (SELECT productId, SUM(quantity) AS totalSold FROM orderproduct GROUP BY productId) s "
  + "  ON p.productId = s.productId "
  + "LEFT JOIN (SELECT productId, AVG(CAST(reviewRating AS DECIMAL(4,2))) AS avgRating, COUNT(*) AS numReviews "
  + "           FROM review GROUP BY productId) r ON p.productId = r.productId "
  + "WHERE 1 = 1");
List<Object> params = new ArrayList<>();

if (!name.trim().isEmpty()) {
    sql.append(" AND p.productName LIKE ?");
    params.add("%" + name.trim() + "%");
}
if (categoryId > 0) {
    sql.append(" AND p.categoryId = ?");
    params.add(categoryId);
}
if (minPrice != null) {
    sql.append(" AND p.productPrice >= ?");
    params.add(minPrice);
}
if (maxPrice != null) {
    sql.append(" AND p.productPrice <= ?");
    params.add(maxPrice);
}

// Only hardcoded ORDER BY strings are used, so user input never goes into the SQL
switch (sort) {
    case "name_desc":  sql.append(" ORDER BY p.productName DESC"); break;
    case "price_asc":  sql.append(" ORDER BY p.productPrice ASC, p.productName"); break;
    case "price_desc": sql.append(" ORDER BY p.productPrice DESC, p.productName"); break;
    case "popular":    sql.append(" ORDER BY totalSold DESC, p.productName"); break;
    case "rating":     sql.append(" ORDER BY CASE WHEN r.avgRating IS NULL THEN 1 ELSE 0 END, r.avgRating DESC, p.productName"); break;
    default:           sql.append(" ORDER BY p.productName");
}

NumberFormat currFormat = NumberFormat.getCurrencyInstance(java.util.Locale.CANADA);

try (Connection con = getConnection();
     PreparedStatement pstmt = con.prepareStatement(sql.toString())) {

    for (int i = 0; i < params.size(); i++)
        pstmt.setObject(i + 1, params.get(i));

    try (ResultSet rst = pstmt.executeQuery()) {
        StringBuilder rows = new StringBuilder();
        int count = 0;

        while (rst.next()) {
            count++;
            int productId = rst.getInt("productId");
            String productName = rst.getString("productName");
            BigDecimal productPrice = rst.getBigDecimal("productPrice");
            String categoryName = rst.getString("categoryName");
            int totalSold = rst.getInt("totalSold");
            BigDecimal avgRating = rst.getBigDecimal("avgRating");
            int numReviews = rst.getInt("numReviews");

            String encodedName = URLEncoder.encode(productName, "UTF-8");
            String ratingText = (avgRating == null) ? "No reviews"
                : avgRating.setScale(1, java.math.RoundingMode.HALF_UP) + " / 5 (" + numReviews + ")";

            rows.append("<tr>")
                .append("<td><a href='product.jsp?id=").append(productId).append("'>")
                .append(escapeHtml(productName)).append("</a></td>")
                .append("<td>").append(escapeHtml(categoryName)).append("</td>")
                .append("<td align='right'>").append(productPrice == null ? "" : currFormat.format(productPrice)).append("</td>")
                .append("<td align='center'>").append(ratingText).append("</td>")
                .append("<td align='center'>").append(totalSold).append("</td>")
                .append("<td><a href='addcart.jsp?id=").append(productId)
                .append("&name=").append(encodedName)
                .append("&price=").append(productPrice == null ? "0" : productPrice.toPlainString())
                .append("'>Add to Cart</a></td>")
                .append("</tr>");
        }

        out.println("<h2>Products (" + count + " found)</h2>");
        if (count == 0) {
            out.println("<p>No products match your search. Try fewer filters.</p>");
        } else {
            out.println("<table border='1' cellpadding='4'>");
            out.println("<tr><th>Product Name</th><th>Category</th><th>Price</th>"
                      + "<th>Rating</th><th>Sold</th><th>Action</th></tr>");
            out.println(rows.toString());
            out.println("</table>");
        }
    }

} catch (SQLException e) {
    application.log("Error retrieving products", e);
    out.println("<p>Error retrieving products.</p>");
}
%>

<p><a href="showcart.jsp">View Cart</a> | <a href="index.jsp">Main Page</a></p>
</body>
</html>
