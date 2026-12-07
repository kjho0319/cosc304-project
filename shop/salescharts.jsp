<%@ page import="java.sql.*,java.util.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="auth.jsp" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>
<%!
// Turn a Java string into a safe JavaScript string literal for the chart labels.
private String jsString(String s)
{
    if (s == null) s = "";
    StringBuilder b = new StringBuilder("\"");
    for (char ch : s.toCharArray())
    {
        if (ch == '"' || ch == '\\') b.append('\\').append(ch);
        else if (ch == '<') b.append("\\u003c");   // stops "</script>" inside a name
        else if (ch < 0x20) b.append(String.format("\\u%04x", (int) ch));
        else b.append(ch);
    }
    return b.append('"').toString();
}

// Runs a two-column query (label, number) and returns {labelsJson, valuesJson}.
private String[] chartData(Connection con, String sql, int days) throws SQLException
{
    StringJoiner labels = new StringJoiner(",", "[", "]");
    StringJoiner values = new StringJoiner(",", "[", "]");
    try (PreparedStatement ps = con.prepareStatement(sql))
    {
        if (days > 0) ps.setInt(1, -days);
        try (ResultSet rs = ps.executeQuery())
        {
            while (rs.next())
            {
                labels.add(jsString(rs.getString(1)));
                java.math.BigDecimal v = rs.getBigDecimal(2);
                values.add(v == null ? "0" : v.toPlainString());
            }
        }
    }
    return new String[] { labels.toString(), values.toString() };
}
%>
<%
// Lab 10: advanced administrator reporting with charts (Chart.js).
// Period filter: number of days back from today (0 = all time).
int days = 0;
try { days = Integer.parseInt(request.getParameter("days")); } catch (Exception e) { days = 0; }
if (days != 7 && days != 30 && days != 90 && days != 365) days = 0;

String dateFilter = days > 0 ? " AND os.orderDate >= DATEADD(day, ?, CAST(GETDATE() AS DATE)) " : " ";

String[] daily = null, byCategory = null, topProducts = null, topCustomers = null;
String totalsHtml = "";
String error = null;

try (Connection con = getConnection())
{
    daily = chartData(con,
        "SELECT CONVERT(VARCHAR(10), CAST(os.orderDate AS DATE), 23) AS d, SUM(os.totalAmount) "
      + "FROM ordersummary os WHERE os.orderDate IS NOT NULL" + dateFilter
      + "GROUP BY CAST(os.orderDate AS DATE) ORDER BY CAST(os.orderDate AS DATE)", days);

    byCategory = chartData(con,
        "SELECT ISNULL(c.categoryName, 'Uncategorized'), SUM(op.quantity * op.price) "
      + "FROM orderproduct op JOIN ordersummary os ON op.orderId = os.orderId "
      + "JOIN product p ON op.productId = p.productId "
      + "LEFT JOIN category c ON p.categoryId = c.categoryId "
      + "WHERE 1 = 1" + dateFilter
      + "GROUP BY ISNULL(c.categoryName, 'Uncategorized') ORDER BY 2 DESC", days);

    topProducts = chartData(con,
        "SELECT TOP 5 p.productName, SUM(op.quantity) "
      + "FROM orderproduct op JOIN ordersummary os ON op.orderId = os.orderId "
      + "JOIN product p ON op.productId = p.productId "
      + "WHERE 1 = 1" + dateFilter
      + "GROUP BY p.productId, p.productName ORDER BY 2 DESC", days);

    topCustomers = chartData(con,
        "SELECT TOP 5 c.firstName + ' ' + c.lastName, SUM(os.totalAmount) "
      + "FROM ordersummary os JOIN customer c ON os.customerId = c.customerId "
      + "WHERE 1 = 1" + dateFilter
      + "GROUP BY c.customerId, c.firstName, c.lastName ORDER BY 2 DESC", days);

    try (PreparedStatement ps = con.prepareStatement(
            "SELECT COUNT(*), ISNULL(SUM(os.totalAmount), 0), ISNULL(AVG(os.totalAmount), 0) "
          + "FROM ordersummary os WHERE 1 = 1" + dateFilter))
    {
        if (days > 0) ps.setInt(1, -days);
        try (ResultSet rs = ps.executeQuery())
        {
            rs.next();
            java.text.NumberFormat cur = java.text.NumberFormat.getCurrencyInstance(Locale.CANADA);
            totalsHtml = "<b>Orders:</b> " + rs.getInt(1)
                + " &nbsp; <b>Revenue:</b> " + cur.format(rs.getBigDecimal(2))
                + " &nbsp; <b>Average order:</b> " + cur.format(rs.getBigDecimal(3));
        }
    }
}
catch (SQLException ex)
{
    log("Unable to build sales charts", ex);
    error = ex.getMessage();
}
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Sales Charts</title>
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>
<style>
    .grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(420px, 1fr)); gap: 24px; }
    .card { border: 1px solid #ccc; padding: 12px; }
    .card h3 { margin-top: 0; }
</style>
</head>
<body>
<%@ include file="header.jsp" %>
<h2>Sales Charts</h2>

<form method="get" action="salescharts.jsp">
    Period:
    <select name="days" onchange="this.form.submit()">
        <option value="0" <%= days == 0 ? "selected" : "" %>>All time</option>
        <option value="7" <%= days == 7 ? "selected" : "" %>>Last 7 days</option>
        <option value="30" <%= days == 30 ? "selected" : "" %>>Last 30 days</option>
        <option value="90" <%= days == 90 ? "selected" : "" %>>Last 90 days</option>
        <option value="365" <%= days == 365 ? "selected" : "" %>>Last 12 months</option>
    </select>
    <noscript><input type="submit" value="Show"></noscript>
</form>

<% if (error != null) { %>
<p>Unable to load sales data: <%= escapeHtml(error) %></p>
<% } else { %>
<p><%= totalsHtml %></p>
<div class="grid">
    <div class="card"><h3>Daily Sales ($)</h3><canvas id="dailyChart"></canvas></div>
    <div class="card"><h3>Revenue by Category ($)</h3><canvas id="categoryChart"></canvas></div>
    <div class="card"><h3>Top 5 Products (units sold)</h3><canvas id="productChart"></canvas></div>
    <div class="card"><h3>Top 5 Customers ($ spent)</h3><canvas id="customerChart"></canvas></div>
</div>

<script>
function makeChart(id, type, labels, values, label) {
    var el = document.getElementById(id);
    if (labels.length === 0) {
        el.insertAdjacentHTML('afterend', '<p>No sales in this period.</p>');
        el.remove();
        return;
    }
    new Chart(el, {
        type: type,
        data: { labels: labels, datasets: [{ label: label, data: values, borderWidth: 2, tension: 0.2 }] },
        options: {
            responsive: true,
            plugins: { legend: { display: type === 'doughnut' } },
            scales: type === 'doughnut' ? {} : { y: { beginAtZero: true } },
            indexAxis: (id === 'productChart' || id === 'customerChart') ? 'y' : 'x'
        }
    });
}
makeChart('dailyChart', 'line', <%= daily[0] %>, <%= daily[1] %>, 'Sales');
makeChart('categoryChart', 'doughnut', <%= byCategory[0] %>, <%= byCategory[1] %>, 'Revenue');
makeChart('productChart', 'bar', <%= topProducts[0] %>, <%= topProducts[1] %>, 'Units sold');
makeChart('customerChart', 'bar', <%= topCustomers[0] %>, <%= topCustomers[1] %>, 'Spent');
</script>
<% } %>

<p><a href="admin.jsp">Administrator Report</a> | <a href="inventory.jsp">Warehouse Inventory</a> | <a href="index.jsp">Main Page</a></p>
</body>
</html>
