
<%@ page import="java.sql.*,java.math.BigDecimal,java.text.NumberFormat,java.util.Locale" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>
<%@ include file="admin_auth.jsp" %>

<%
NumberFormat currency = NumberFormat.getCurrencyInstance(Locale.CANADA);

int totalOrders = 0;
BigDecimal totalRevenue = BigDecimal.ZERO;
BigDecimal averageOrder = BigDecimal.ZERO;
BigDecimal highestOrder = BigDecimal.ZERO;

String error = null;
%>

<%
try (Connection con = getConnection())
{
    String summarySQL =
        "SELECT COUNT(*) AS totalOrders, " +
        "COALESCE(SUM(totalAmount), 0) AS totalRevenue, " +
        "COALESCE(AVG(totalAmount), 0) AS averageOrder, " +
        "COALESCE(MAX(totalAmount), 0) AS highestOrder " +
        "FROM ordersummary";

    try (PreparedStatement ps = con.prepareStatement(summarySQL);
         ResultSet rs = ps.executeQuery())
    {
        if (rs.next())
        {
            totalOrders = rs.getInt("totalOrders");
            totalRevenue = rs.getBigDecimal("totalRevenue");
            averageOrder = rs.getBigDecimal("averageOrder");
            highestOrder = rs.getBigDecimal("highestOrder");
        }
    }
}
catch (SQLException ex)
{
    log("Unable to retrieve administrator dashboard summary", ex);
    error = "Unable to retrieve sales information.";
}
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Admin Dashboard | Summit Supply</title>

<style>
.admin-container {
    max-width: 1150px;
    margin: 35px auto;
    padding: 0 22px;
}

.admin-hero {
    background: linear-gradient(115deg, #102a23, #285a46);
    color: white;
    padding: 38px;
    border-radius: 22px;
    margin-bottom: 28px;
    position: relative;
    overflow: hidden;
}

.admin-hero:after {
    content: "▲";
    position: absolute;
    right: 35px;
    top: -60px;
    font-size: 230px;
    color: rgba(212,227,107,.09);
}

.admin-hero .eyebrow {
    color: #d4e36b;
    font-size: 12px;
    font-weight: 700;
    letter-spacing: 2px;
    text-transform: uppercase;
}

.admin-hero h1 {
    color: white;
    font-size: 42px;
    margin: 10px 0;
    position: relative;
    z-index: 1;
}

.admin-hero p {
    color: #d5e2d8;
    margin: 0;
    position: relative;
    z-index: 1;
}

.admin-stats {
    display: grid;
    grid-template-columns: repeat(4, minmax(0, 1fr));
    gap: 16px;
    margin-bottom: 28px;
}

.stat-card {
    background: #fffefa;
    border: 1px solid #dce1d8;
    border-radius: 16px;
    padding: 22px;
    box-shadow: 0 8px 24px rgba(23,35,31,.05);
}

.stat-label {
    color: #66736d;
    font-size: 12px;
    font-weight: 700;
    letter-spacing: .8px;
    text-transform: uppercase;
}

.stat-value {
    display: block;
    color: #183d32;
    font: 600 29px Oswald, sans-serif;
    margin-top: 9px;
    overflow-wrap: anywhere;
}

.admin-panel {
    background: #fffefa;
    border: 1px solid #dce1d8;
    border-radius: 17px;
    padding: 24px;
    margin-bottom: 25px;
    box-shadow: 0 8px 24px rgba(23,35,31,.05);
}

.admin-panel h2 {
    margin-top: 0;
}

.admin-links {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(210px, 1fr));
    gap: 14px;
}

.admin-link {
    padding: 20px;
    background: #f4f2eb;
    border: 1px solid #dce1d8;
    border-radius: 13px;
    text-decoration: none;
}

.admin-link strong {
    display: block;
    font: 600 21px Oswald, sans-serif;
    color: #183d32;
    margin-bottom: 5px;
}

.admin-link span {
    font-size: 13px;
    color: #66736d;
    font-weight: 500;
}

.admin-link:hover {
    background: #e9eee5;
}

.admin-table {
    width: 100%;
    margin: 18px 0 0;
}

.admin-error {
    background: #fff1eb;
    border: 1px solid #e47745;
    color: #873d20;
    border-radius: 12px;
    padding: 16px;
}

@media(max-width:850px) {
    .admin-stats {
        grid-template-columns: repeat(2, 1fr);
    }
}

@media(max-width:500px) {
    .admin-stats {
        grid-template-columns: 1fr;
    }

    .admin-hero {
        padding: 25px;
    }
}
</style>
</head>

<body>

<%@ include file="header.jsp" %>

<main class="admin-container">

    <section class="admin-hero">
        <span class="eyebrow">Summit Supply / Administration</span>
        <h1>Business Overview</h1>
        <p>Monitor store performance and manage your climbing gear business.</p>
    </section>

<% if (error != null) { %>

    <div class="admin-error">
        <%= escapeHtml(error) %>
    </div>

<% } else { %>

    <section class="admin-stats">

        <div class="stat-card">
            <span class="stat-label">Total Revenue</span>
            <span class="stat-value"><%= currency.format(totalRevenue) %></span>
        </div>

        <div class="stat-card">
            <span class="stat-label">Total Orders</span>
            <span class="stat-value"><%= totalOrders %></span>
        </div>

        <div class="stat-card">
            <span class="stat-label">Average Order</span>
            <span class="stat-value"><%= currency.format(averageOrder) %></span>
        </div>

        <div class="stat-card">
            <span class="stat-label">Largest Order</span>
            <span class="stat-value"><%= currency.format(highestOrder) %></span>
        </div>

    </section>

<% } %>

    <section class="admin-panel">
        <h2>Sales Performance</h2>
        <p>Explore revenue trends, product performance, and customer purchasing activity.</p>

        <div class="admin-links">
            <a class="admin-link" href="salescharts.jsp">
                <strong>Sales Analytics</strong>
                <span>Interactive charts and sales trends</span>
            </a>

            <a class="admin-link" href="listorder.jsp">
                <strong>All Orders</strong>
                <span>Review customer purchases and order details</span>
            </a>

            <a class="admin-link" href="inventory.jsp">
                <strong>Inventory</strong>
                <span>Review warehouse inventory</span>
            </a>

            <a class="admin-link" href="productmanagement.jsp">
                <strong>Product Management</strong>
                <span>Manage the store's climbing gear catalog</span>
            </a>
        </div>
    </section>

    <section class="admin-panel">
        <h2>Daily Sales</h2>
        <p>Revenue grouped by order date.</p>

        <table class="admin-table">
            <thead>
                <tr>
                    <th>Date</th>
                    <th>Orders</th>
                    <th>Revenue</th>
                </tr>
            </thead>

            <tbody>
<%
try (Connection con = getConnection();
     PreparedStatement ps = con.prepareStatement(
        "SELECT CAST(orderDate AS DATE) AS orderDay, " +
        "COUNT(*) AS orderCount, SUM(totalAmount) AS dailyRevenue " +
        "FROM ordersummary " +
        "WHERE orderDate IS NOT NULL " +
        "GROUP BY CAST(orderDate AS DATE) " +
        "ORDER BY orderDay DESC");
     ResultSet rs = ps.executeQuery())
{
    boolean found = false;

    while (rs.next())
    {
        found = true;
        BigDecimal revenue = rs.getBigDecimal("dailyRevenue");
        if (revenue == null) revenue = BigDecimal.ZERO;
%>
                <tr>
                    <td><%= escapeHtml(String.valueOf(rs.getDate("orderDay"))) %></td>
                    <td><%= rs.getInt("orderCount") %></td>
                    <td><strong><%= currency.format(revenue) %></strong></td>
                </tr>
<%
    }

    if (!found)
    {
%>
                <tr>
                    <td colspan="3">No sales have been recorded yet.</td>
                </tr>
<%
    }
}
catch (SQLException ex)
{
    log("Unable to retrieve daily sales", ex);
%>
                <tr>
                    <td colspan="3">Unable to retrieve daily sales.</td>
                </tr>
<%
}
%>
            </tbody>
        </table>
    </section>

</main>

</body>
</html>
