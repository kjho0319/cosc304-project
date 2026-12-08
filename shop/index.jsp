<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>
<%
String userName = (String) session.getAttribute("authenticatedUser");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Logan and Jun's Grocery Main Page</title>
</head>
<body>
<h1 align="center">Welcome to Logan and Jun's Grocery</h1>

<h2 align="center"><a href="listprod.jsp">Begin Shopping</a></h2>
<h2 align="center"><a href="listorder.jsp">List All Orders</a></h2>

<h2 align="center"><a href="showcart.jsp">View Cart</a></h2>

<% if (userName == null) { %>
<h2 align="center"><a href="login.jsp">Log In</a></h2>
<h2 align="center"><a href="register.jsp">Create an Account</a></h2>
<% } else { %>
<h3 align="center">Signed in as: <%= escapeHtml(userName) %></h3>
<h2 align="center"><a href="account.jsp">My Account</a></h2>
<h2 align="center"><a href="logout.jsp">Log Out</a></h2>
<% } %>

<h2 align="center"><a href="customer.jsp">Customer Information</a></h2>

<%
boolean isAdmin = false;

if (userName != null) {
    try (java.sql.Connection con = getConnection();
         java.sql.PreparedStatement ps =
             con.prepareStatement("SELECT 1 FROM storeadmin WHERE userid = ?")) {

        ps.setString(1, userName);

        try (java.sql.ResultSet rs = ps.executeQuery()) {
            isAdmin = rs.next();
        }

    } catch (java.sql.SQLException ex) {
        application.log("Unable to check administrator status", ex);
    }
}

if (isAdmin) {
%>

<h2 align="center"><a href="productmanagement.jsp">Product Management</a></h2>
<h2 align="center"><a href="admin.jsp">Administrator Report</a></h2>
<h2 align="center"><a href="salescharts.jsp">Sales Charts</a></h2>
<h2 align="center"><a href="inventory.jsp">Warehouse Inventory</a></h2>

<%
}
%>
<h3 align="center">Shipment Tests</h3>
<p align="center"><a href="ship.jsp?orderId=1">Process order 1</a> |
    <a href="ship.jsp?orderId=3">Process order 3</a></p>
<p align="center"><small>Shipment processing changes inventory once implemented. Use the lab sample database for these tests.</small></p>
</body>
</html>
