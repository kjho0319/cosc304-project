
<%@ page import="java.sql.*,java.math.BigDecimal,java.text.NumberFormat,java.util.Locale" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>
<%@ include file="admin_auth.jsp" %>

<%
request.setCharacterEncoding("UTF-8");

String message = (String) session.getAttribute("productAdminMessage");
session.removeAttribute("productAdminMessage");

if ("POST".equalsIgnoreCase(request.getMethod())) {
    String action = request.getParameter("action");

    try (Connection con = getConnection()) {

        if ("delete".equals(action)) {
            int productId = Integer.parseInt(request.getParameter("productId"));

            if (productId <= 0) {
                throw new IllegalArgumentException("Invalid product ID.");
            }

            try (PreparedStatement ps = con.prepareStatement(
                    "DELETE FROM product WHERE productId = ?")) {
                ps.setInt(1, productId);

                if (ps.executeUpdate() == 1) {
                    message = "Product deleted successfully.";
                } else {
                    message = "Product was not found.";
                }
            }

        } else if ("add".equals(action) || "update".equals(action)) {
            String name = request.getParameter("productName");
            String priceText = request.getParameter("productPrice");
            String description = request.getParameter("productDesc");
            String imageURL = request.getParameter("productImageURL");
            String categoryText = request.getParameter("categoryId");

            if (name == null || name.trim().isEmpty() ||
                priceText == null || categoryText == null) {
                throw new IllegalArgumentException("Name, price and category are required.");
            }

            name = name.trim();
            description = description == null ? "" : description.trim();
            imageURL = imageURL == null ? "" : imageURL.trim();

            if (name.length() > 40 || description.length() > 1000 ||
                imageURL.length() > 100) {
                throw new IllegalArgumentException("One or more fields exceed the allowed length.");
            }

            BigDecimal price = new BigDecimal(priceText.trim());
            int categoryId = Integer.parseInt(categoryText);

            if (price.signum() < 0 || price.scale() > 2 ||
                price.precision() > 10) {
                throw new IllegalArgumentException("Enter a valid non-negative price with up to 2 decimal places.");
            }

            if (categoryId <= 0) {
                throw new IllegalArgumentException("Choose a valid category.");
            }

            // Confirm that the selected category exists.
            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT 1 FROM category WHERE categoryId = ?")) {
                ps.setInt(1, categoryId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        throw new IllegalArgumentException("The selected category does not exist.");
                    }
                }
            }

            if ("add".equals(action)) {
                String sql = "INSERT INTO product " +
                    "(productName, productPrice, productDesc, productImageURL, categoryId) " +
                    "VALUES (?, ?, ?, ?, ?)";

                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setString(1, name);
                    ps.setBigDecimal(2, price);
                    ps.setString(3, description);
                    ps.setString(4, imageURL.isEmpty() ? null : imageURL);
                    ps.setInt(5, categoryId);
                    ps.executeUpdate();
                }

                message = "Product added successfully.";

            } else {
                int productId = Integer.parseInt(request.getParameter("productId"));

                if (productId <= 0) {
                    throw new IllegalArgumentException("Invalid product ID.");
                }

                String sql = "UPDATE product SET productName = ?, productPrice = ?, " +
                    "productDesc = ?, productImageURL = ?, categoryId = ? WHERE productId = ?";

                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setString(1, name);
                    ps.setBigDecimal(2, price);
                    ps.setString(3, description);
                    ps.setString(4, imageURL.isEmpty() ? null : imageURL);
                    ps.setInt(5, categoryId);
                    ps.setInt(6, productId);

                    if (ps.executeUpdate() == 1) {
                        message = "Product updated successfully.";
                    } else {
                        message = "Product was not found.";
                    }
                }
            }

        } else {
            throw new IllegalArgumentException("Unknown product action.");
        }

    } catch (NumberFormatException ex) {
        message = "Please enter a valid product ID, price and category.";
    } catch (IllegalArgumentException ex) {
        message = ex.getMessage();
    } catch (SQLException ex) {
        application.log("Product management database error", ex);

        if ("delete".equals(action)) {
            message = "Could not delete this product. It may be referenced by an order, review or inventory record.";
        } else {
            message = "Unable to save the product. Please check the information and try again.";
        }
    }

    session.setAttribute("productAdminMessage", message);
    response.sendRedirect("productmanagement.jsp");
    return;
}

// Load an existing product when the administrator chooses Edit.
int editId = 0;
try {
    editId = Integer.parseInt(request.getParameter("edit"));
} catch (Exception ignored) {
    editId = 0;
}

String formName = "";
String formPrice = "";
String formDescription = "";
String formImageURL = "";
int formCategoryId = 0;
boolean editing = false;

if (editId > 0) {
    try (Connection con = getConnection();
         PreparedStatement ps = con.prepareStatement(
             "SELECT productName, productPrice, productDesc, productImageURL, categoryId " +
             "FROM product WHERE productId = ?")) {

        ps.setInt(1, editId);

        try (ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                editing = true;
                formName = rs.getString("productName");
                formPrice = rs.getBigDecimal("productPrice").toPlainString();
                formDescription = rs.getString("productDesc");
                formImageURL = rs.getString("productImageURL");
                formCategoryId = rs.getInt("categoryId");
            }
        }
    } catch (SQLException ex) {
        application.log("Unable to load product for editing", ex);
    }
}

NumberFormat currency = NumberFormat.getCurrencyInstance(Locale.CANADA);
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Product Management</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 25px; }
        table { border-collapse: collapse; width: 100%; margin-top: 20px; }
        th, td { border: 1px solid #ccc; padding: 9px; text-align: left; }
        th { background: #eee; }
        input[type=text], input[type=number], textarea, select {
            width: 100%; max-width: 450px; padding: 7px; box-sizing: border-box;
        }
        textarea { height: 90px; }
        .message { padding: 10px; background: #eef5ee; margin: 15px 0; }
        .form-row { margin-bottom: 12px; }
        .actions { white-space: nowrap; }
    </style>
</head>
<body>

<%@ include file="header.jsp" %>

<h2>Administrator — Product Management</h2>
<p>Logged in as: <strong><%= escapeHtml((String)session.getAttribute("authenticatedUser")) %></strong></p>

<% if (message != null) { %>
    <p class="message"><%= escapeHtml(message) %></p>
<% } %>

<h3><%= editing ? "Edit Product #" + editId : "Add New Product" %></h3>

<form method="post" action="productmanagement.jsp">
    <input type="hidden" name="action" value="<%= editing ? "update" : "add" %>">
    <% if (editing) { %>
        <input type="hidden" name="productId" value="<%= editId %>">
    <% } %>

    <div class="form-row">
        <label for="productName">Product name</label><br>
        <input id="productName" name="productName" type="text" maxlength="40"
               value="<%= escapeHtml(formName) %>" required>
    </div>

    <div class="form-row">
        <label for="productPrice">Price</label><br>
        <input id="productPrice" name="productPrice" type="number"
               min="0" step="0.01" value="<%= escapeHtml(formPrice) %>" required>
    </div>

    <div class="form-row">
        <label for="categoryId">Category</label><br>
        <select id="categoryId" name="categoryId" required>
            <option value="">Choose a category</option>
            <%
            try (Connection con = getConnection();
                 PreparedStatement ps = con.prepareStatement(
                     "SELECT categoryId, categoryName FROM category ORDER BY categoryName");
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    int cid = rs.getInt("categoryId");
            %>
                <option value="<%= cid %>" <%= cid == formCategoryId ? "selected" : "" %>>
                    <%= escapeHtml(rs.getString("categoryName")) %>
                </option>
            <%
                }
            } catch (SQLException ex) {
                application.log("Unable to load product categories", ex);
            }
            %>
        </select>
    </div>

    <div class="form-row">
        <label for="productDesc">Description</label><br>
        <textarea id="productDesc" name="productDesc" maxlength="1000"><%= escapeHtml(formDescription) %></textarea>
    </div>

    <div class="form-row">
        <label for="productImageURL">Product image URL (optional)</label><br>
        <input id="productImageURL" name="productImageURL" type="text" maxlength="100"
               value="<%= escapeHtml(formImageURL) %>">
        <small>Existing numbered images in shop/images/ are not changed by this form.</small>
    </div>

    <button type="submit"><%= editing ? "Save Changes" : "Add Product" %></button>
    <% if (editing) { %>
        <a href="productmanagement.jsp">Cancel editing</a>
    <% } %>
</form>

<hr>

<h3>Existing Products</h3>

<table>
    <tr>
        <th>ID</th>
        <th>Product</th>
        <th>Category</th>
        <th>Price</th>
        <th>Actions</th>
    </tr>

    <%
    String listSql = "SELECT p.productId, p.productName, p.productPrice, c.categoryName " +
                     "FROM product p LEFT JOIN category c ON p.categoryId = c.categoryId " +
                     "ORDER BY p.productId";

    try (Connection con = getConnection();
         PreparedStatement ps = con.prepareStatement(listSql);
         ResultSet rs = ps.executeQuery()) {

        while (rs.next()) {
            int pid = rs.getInt("productId");
    %>
    <tr>
        <td><%= pid %></td>
        <td><%= escapeHtml(rs.getString("productName")) %></td>
        <td><%= escapeHtml(rs.getString("categoryName")) %></td>
        <td><%= currency.format(rs.getBigDecimal("productPrice")) %></td>
        <td class="actions">
            <a href="productmanagement.jsp?edit=<%= pid %>">Edit</a>

            <form method="post" action="productmanagement.jsp"
                  style="display:inline"
                  onsubmit="return confirm('Delete this product? This cannot be undone.');">
                <input type="hidden" name="action" value="delete">
                <input type="hidden" name="productId" value="<%= pid %>">
                <button type="submit">Delete</button>
            </form>
        </td>
    </tr>
    <%
        }
    } catch (SQLException ex) {
        application.log("Unable to list products", ex);
    }
    %>
</table>

<p><a href="admin.jsp">Sales report</a> | <a href="inventory.jsp">Inventory management</a> | <a href="index.jsp">Main page</a></p>

</body>
</html>
