<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>
<%
String userName = (String) session.getAttribute("authenticatedUser");
boolean isAdmin = false;
if (userName != null) {
    try (java.sql.Connection con = getConnection();
         java.sql.PreparedStatement ps = con.prepareStatement("SELECT 1 FROM storeadmin WHERE userid = ?")) {
        ps.setString(1, userName);
        try (java.sql.ResultSet rs = ps.executeQuery()) { isAdmin = rs.next(); }
    } catch (java.sql.SQLException ex) {
        application.log("Unable to check administrator status", ex);
    }
}
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Summit Supply | Climbing Gear</title>
    <link rel="stylesheet" href="styles.css">
</head>
<body>
<%@ include file="header.jsp" %>

<section class="hero">
    <div class="eyebrow">Built for the next pitch</div>
    <h1>Find your next hold.</h1>
    <p>From your first session at the gym to long days on the rock, get the climbing gear you need for every move.</p>
    <div class="hero-actions">
        <a href="listprod.jsp">Explore climbing gear</a>
        <a class="secondary" href="showcart.jsp">View your cart</a>
    </div>
</section>

<div class="home-links">
    <a class="home-card" href="listprod.jsp"><strong>Shop the collection ↗</strong><span>Browse shoes, hardware, and essentials</span></a>
    <a class="home-card" href="showcart.jsp"><strong>Your gear bag ↗</strong><span>Review items before checkout</span></a>
    <a class="home-card" href="listorder.jsp"><strong>Order history ↗</strong><span>Keep track of your purchases</span></a>
    <% if (userName == null) { %>
        <a class="home-card" href="login.jsp"><strong>Log in ↗</strong><span>Access your account</span></a>
        <a class="home-card" href="register.jsp"><strong>Join the crew ↗</strong><span>Create your Summit Supply account</span></a>
    <% } else { %>
        <a class="home-card" href="account.jsp"><strong>My account ↗</strong><span>Signed in as <%= escapeHtml(userName) %></span></a>
        <a class="home-card" href="customer.jsp"><strong>Customer details ↗</strong><span>View your customer information</span></a>
    <% } %>
    <% if (isAdmin) { %>
        <a class="home-card" href="productmanagement.jsp"><strong>Product management ↗</strong><span>Manage the gear catalogue</span></a>
        <a class="home-card" href="admin.jsp"><strong>Sales report ↗</strong><span>Review store performance</span></a>
        <a class="home-card" href="salescharts.jsp"><strong>Sales charts ↗</strong><span>Explore sales trends</span></a>
        <a class="home-card" href="inventory.jsp"><strong>Inventory ↗</strong><span>Manage stock levels</span></a>
    <% } %>
</div>

<footer class="site-footer">SUMMIT SUPPLY · CLIMB HIGHER. GEAR SMARTER.</footer>
</body>
</html>
