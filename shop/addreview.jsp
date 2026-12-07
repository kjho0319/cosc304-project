<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true" %>
<%@ include file="auth.jsp" %>
<%@ include file="jdbc.jsp" %>
<%
// Lab 10: save a product review after validating it on the server.
// Rules: logged in, valid product, rating 1-5, comment 10-1000 chars,
// customer has purchased the product, one review per customer per product.
request.setCharacterEncoding("UTF-8");

if (!"POST".equalsIgnoreCase(request.getMethod()))
{
    response.sendRedirect("listprod.jsp");
    return;
}

String userName = (String) session.getAttribute("authenticatedUser");
String comment = request.getParameter("comment") == null ? "" : request.getParameter("comment").trim();

int productId, rating;
try
{
    productId = Integer.parseInt(request.getParameter("productId"));
}
catch (Exception e)
{
    response.sendRedirect("listprod.jsp");
    return;
}
try
{
    rating = Integer.parseInt(request.getParameter("rating"));
}
catch (Exception e)
{
    rating = 0;
}

String message;

if (rating < 1 || rating > 5)
{
    message = "Please choose a rating from 1 to 5.";
}
else if (comment.length() < 10 || comment.length() > 1000)
{
    message = "Your comment must be 10 to 1000 characters.";
}
else
{
    try (Connection con = getConnection())
    {
        con.setAutoCommit(false);
        try
        {
            int customerId = -1;
            try (PreparedStatement ps = con.prepareStatement("SELECT customerId FROM customer WHERE userid = ?"))
            {
                ps.setString(1, userName);
                try (ResultSet rs = ps.executeQuery())
                {
                    if (rs.next()) customerId = rs.getInt(1);
                }
            }

            boolean productExists;
            try (PreparedStatement ps = con.prepareStatement("SELECT 1 FROM product WHERE productId = ?"))
            {
                ps.setInt(1, productId);
                try (ResultSet rs = ps.executeQuery()) { productExists = rs.next(); }
            }

            boolean purchased = false;
            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT COUNT(*) FROM orderproduct op JOIN ordersummary os ON op.orderId = os.orderId "
                  + "WHERE os.customerId = ? AND op.productId = ?"))
            {
                ps.setInt(1, customerId);
                ps.setInt(2, productId);
                try (ResultSet rs = ps.executeQuery()) { rs.next(); purchased = rs.getInt(1) > 0; }
            }

            // Lock so a double-click cannot insert two reviews
            boolean alreadyReviewed;
            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT COUNT(*) FROM review WITH (UPDLOCK, HOLDLOCK) WHERE customerId = ? AND productId = ?"))
            {
                ps.setInt(1, customerId);
                ps.setInt(2, productId);
                try (ResultSet rs = ps.executeQuery()) { rs.next(); alreadyReviewed = rs.getInt(1) > 0; }
            }

            if (customerId < 0)
                message = "No customer record was found for your login.";
            else if (!productExists)
                message = "That product does not exist.";
            else if (!purchased)
                message = "Only customers who have purchased this product can review it.";
            else if (alreadyReviewed)
                message = "You have already reviewed this product.";
            else
            {
                try (PreparedStatement ps = con.prepareStatement(
                        "INSERT INTO review (reviewRating, reviewDate, customerId, productId, reviewComment) "
                      + "VALUES (?, CURRENT_TIMESTAMP, ?, ?, ?)"))
                {
                    ps.setInt(1, rating);
                    ps.setInt(2, customerId);
                    ps.setInt(3, productId);
                    ps.setString(4, comment);
                    ps.executeUpdate();
                }
                message = "Thank you! Your review was posted.";
            }
            con.commit();
        }
        catch (SQLException ex)
        {
            con.rollback();
            throw ex;
        }
    }
    catch (SQLException ex)
    {
        log("Unable to save review", ex);
        message = "A database error occurred. Your review was not saved.";
    }
}

session.setAttribute("reviewMessage", message);
response.sendRedirect("product.jsp?id=" + productId);
%>
