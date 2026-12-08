
<%@ page import="java.sql.*,java.math.BigDecimal,java.text.NumberFormat,java.util.*,java.time.LocalDate" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>
<%@ include file="admin_auth.jsp" %>

<%!
    private String jsString(String value) {
        if (value == null) return "";
        return value
            .replace("\\", "\\\\")
            .replace("\"", "\\\"")
            .replace("'", "\\'")
            .replace("<", "\\u003c")
            .replace(">", "\\u003e")
            .replace("&", "\\u0026")
            .replace("\n", "\\n")
            .replace("\r", "\\r")
            .replace("\t", "\\t")
            .replace("\u2028", "\\u2028")
            .replace("\u2029", "\\u2029");
    }

    private String chartData(List<String> labels, List<String> values) {
        StringBuilder result = new StringBuilder("{labels:[");
        for (int i = 0; i < labels.size(); i++) {
            if (i > 0) result.append(",");
            result.append("\"").append(jsString(labels.get(i))).append("\"");
        }
        result.append("],values:[");
        for (int i = 0; i < values.size(); i++) {
            if (i > 0) result.append(",");
            result.append(values.get(i));
        }
        result.append("]}");
        return result.toString();
    }
%>

<%
    request.setCharacterEncoding("UTF-8");

    int days = 0;
    try {
        days = Integer.parseInt(request.getParameter("days"));
    } catch (Exception ignored) {}

    if (days != 7 && days != 30 && days != 90 && days != 365) {
        days = 0;
    }

    NumberFormat money = NumberFormat.getCurrencyInstance(Locale.CANADA);

    int totalOrders = 0;
    BigDecimal totalRevenue = BigDecimal.ZERO;
    BigDecimal averageOrder = BigDecimal.ZERO;

    List<String> dailyLabels = new ArrayList<>();
    List<String> dailyValues = new ArrayList<>();

    List<String> categoryLabels = new ArrayList<>();
    List<String> categoryValues = new ArrayList<>();

    List<String> productLabels = new ArrayList<>();
    List<String> productValues = new ArrayList<>();

    List<String> customerLabels = new ArrayList<>();
    List<String> customerValues = new ArrayList<>();

    try (Connection con = getConnection()) {
        String dateCondition = days > 0
            ? " WHERE orderDate >= DATEADD(day, ?, CAST(GETDATE() AS DATE))"
            : "";

        String kpiSql =
            "SELECT COUNT(*) AS orderCount, " +
            "COALESCE(SUM(totalAmount), 0) AS revenue, " +
            "COALESCE(AVG(totalAmount), 0) AS averageOrder " +
            "FROM ordersummary" + dateCondition;

        try (PreparedStatement ps = con.prepareStatement(kpiSql)) {
            if (days > 0) ps.setInt(1, -days);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    totalOrders = rs.getInt("orderCount");
                    totalRevenue = rs.getBigDecimal("revenue");
                    averageOrder = rs.getBigDecimal("averageOrder");
                }
            }
        }

        String dailySql =
            "SELECT CAST(orderDate AS DATE) AS salesDate, " +
            "SUM(totalAmount) AS revenue " +
            "FROM ordersummary" + dateCondition +
            " GROUP BY CAST(orderDate AS DATE) " +
            "ORDER BY salesDate";

        try (PreparedStatement ps = con.prepareStatement(dailySql)) {
            if (days > 0) ps.setInt(1, -days);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    dailyLabels.add(rs.getDate("salesDate").toString());
                    dailyValues.add(rs.getBigDecimal("revenue").toPlainString());
                }
            }
        }

        String categorySql =
            "SELECT COALESCE(c.categoryName, 'Uncategorized') AS categoryName, " +
            "SUM(op.quantity * op.price) AS revenue " +
            "FROM orderproduct op " +
            "JOIN ordersummary o ON op.orderId = o.orderId " +
            "JOIN product p ON op.productId = p.productId " +
            "LEFT JOIN category c ON p.categoryId = c.categoryId " +
            (days > 0 ? "WHERE o.orderDate >= DATEADD(day, ?, CAST(GETDATE() AS DATE)) " : "") +
            "GROUP BY c.categoryName ORDER BY revenue DESC";

        try (PreparedStatement ps = con.prepareStatement(categorySql)) {
            if (days > 0) ps.setInt(1, -days);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    categoryLabels.add(rs.getString("categoryName"));
                    categoryValues.add(rs.getBigDecimal("revenue").toPlainString());
                }
            }
        }

        String productSql =
            "SELECT TOP 5 p.productName, SUM(op.quantity) AS unitsSold " +
            "FROM orderproduct op " +
            "JOIN ordersummary o ON op.orderId = o.orderId " +
            "JOIN product p ON op.productId = p.productId " +
            (days > 0 ? "WHERE o.orderDate >= DATEADD(day, ?, CAST(GETDATE() AS DATE)) " : "") +
            "GROUP BY p.productName ORDER BY unitsSold DESC, p.productName";

        try (PreparedStatement ps = con.prepareStatement(productSql)) {
            if (days > 0) ps.setInt(1, -days);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    productLabels.add(rs.getString("productName"));
                    productValues.add(String.valueOf(rs.getInt("unitsSold")));
                }
            }
        }

        String customerSql =
            "SELECT TOP 5 c.firstName, c.lastName, " +
            "SUM(o.totalAmount) AS customerRevenue " +
            "FROM ordersummary o " +
            "JOIN customer c ON o.customerId = c.customerId " +
            (days > 0 ? "WHERE o.orderDate >= DATEADD(day, ?, CAST(GETDATE() AS DATE)) " : "") +
            "GROUP BY c.firstName, c.lastName " +
            "ORDER BY customerRevenue DESC";

        try (PreparedStatement ps = con.prepareStatement(customerSql)) {
            if (days > 0) ps.setInt(1, -days);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    customerLabels.add(
                        rs.getString("firstName") + " " + rs.getString("lastName")
                    );
                    customerValues.add(
                        rs.getBigDecimal("customerRevenue").toPlainString()
                    );
                }
            }
        }
    } catch (SQLException ex) {
        application.log("Unable to load sales charts", ex);
        request.setAttribute("chartError", "Sales data could not be loaded. Please try again.");
    }

    String dailyData = chartData(dailyLabels, dailyValues);
    String categoryData = chartData(categoryLabels, categoryValues);
    String productData = chartData(productLabels, productValues);
    String customerData = chartData(customerLabels, customerValues);
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Sales Analytics | Summit Supply</title>
    <link rel="stylesheet" href="styles.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>

    <style>
        .analytics-page {
            max-width: 1250px;
            margin: 0 auto;
            padding: 38px 24px 65px;
        }

        .analytics-heading {
            display: flex;
            justify-content: space-between;
            align-items: flex-end;
            flex-wrap: wrap;
            gap: 20px;
            margin-bottom: 28px;
        }

        .analytics-eyebrow {
            color: var(--orange);
            font-size: 12px;
            font-weight: 800;
            letter-spacing: 2px;
            text-transform: uppercase;
        }

        .analytics-heading h1 {
            margin: 7px 0;
            font-size: clamp(32px, 5vw, 48px);
        }

        .analytics-heading p {
            color: var(--muted);
            margin: 0;
        }

        .period-filter {
            display: flex;
            align-items: center;
            gap: 10px;
            flex-wrap: wrap;
        }

        .period-filter select {
            min-width: 170px;
            padding: 11px 14px;
            border: 1px solid var(--line);
            border-radius: 8px;
            background: var(--surface);
        }

        .analytics-kpis {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 18px;
            margin-bottom: 22px;
        }

        .analytics-kpi {
            background: var(--forest);
            color: white;
            padding: 24px;
            border-radius: 13px;
            min-width: 0;
        }

        .analytics-kpi:nth-child(2) {
            background: var(--forest-deep);
        }

        .analytics-kpi:nth-child(3) {
            background: #526d55;
        }

        .analytics-kpi span {
            display: block;
            color: #d6e0d5;
            font-size: 12px;
            font-weight: 700;
            letter-spacing: 1.2px;
            text-transform: uppercase;
        }

        .analytics-kpi strong {
            display: block;
            margin-top: 12px;
            font-size: clamp(24px, 3vw, 34px);
            overflow-wrap: anywhere;
        }

        .analytics-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 20px;
        }

        .chart-panel {
            background: var(--surface);
            border: 1px solid var(--line);
            border-radius: 13px;
            padding: 22px;
            min-width: 0;
            box-shadow: 0 5px 20px rgba(23, 35, 31, 0.04);
        }

        .chart-panel.wide {
            grid-column: 1 / -1;
        }

        .chart-panel h2 {
            font-size: 20px;
            margin: 0 0 5px;
        }

        .chart-panel p {
            color: var(--muted);
            font-size: 13px;
            margin: 0 0 18px;
        }

        .chart-wrap {
            position: relative;
            height: 290px;
        }

        .chart-empty {
            display: flex;
            min-height: 220px;
            align-items: center;
            justify-content: center;
            color: var(--muted);
            text-align: center;
            background: var(--paper);
            border-radius: 9px;
            padding: 20px;
        }

        .analytics-error {
            padding: 14px 18px;
            margin-bottom: 20px;
            border-radius: 9px;
            background: #fff0e9;
            color: #8b3b1d;
        }

        .analytics-back {
            display: inline-block;
            margin-top: 26px;
            color: var(--forest);
            font-weight: 700;
            text-decoration: none;
        }

        .analytics-back:hover {
            text-decoration: underline;
        }

        @media (max-width: 760px) {
            .analytics-kpis {
                grid-template-columns: 1fr;
            }

            .analytics-grid {
                grid-template-columns: 1fr;
            }

            .chart-panel.wide {
                grid-column: auto;
            }

            .analytics-page {
                padding: 25px 15px 45px;
            }
        }
    </style>
</head>

<body>
<%@ include file="header.jsp" %>

<main class="analytics-page">
    <div class="analytics-heading">
        <div>
            <div class="analytics-eyebrow">Summit Supply / Admin</div>
            <h1>Sales Analytics</h1>
            <p>Track revenue, product performance, and customer activity.</p>
        </div>

        <form method="get" action="salescharts.jsp" class="period-filter">
            <label for="days">Reporting period</label>
            <select name="days" id="days" onchange="this.form.submit()">
                <option value="0" <%= days == 0 ? "selected" : "" %>>All time</option>
                <option value="7" <%= days == 7 ? "selected" : "" %>>Last 7 days</option>
                <option value="30" <%= days == 30 ? "selected" : "" %>>Last 30 days</option>
                <option value="90" <%= days == 90 ? "selected" : "" %>>Last 90 days</option>
                <option value="365" <%= days == 365 ? "selected" : "" %>>Last year</option>
            </select>
        </form>
    </div>

    <% if (request.getAttribute("chartError") != null) { %>
        <div class="analytics-error">
            <%= escapeHtml((String) request.getAttribute("chartError")) %>
        </div>
    <% } %>

    <section class="analytics-kpis">
        <div class="analytics-kpi">
            <span>Total orders</span>
            <strong><%= totalOrders %></strong>
        </div>

        <div class="analytics-kpi">
            <span>Total revenue</span>
            <strong><%= money.format(totalRevenue) %></strong>
        </div>

        <div class="analytics-kpi">
            <span>Average order</span>
            <strong><%= money.format(averageOrder) %></strong>
        </div>
    </section>

    <section class="analytics-grid">
        <div class="chart-panel wide">
            <h2>Revenue over time</h2>
            <p>Daily sales revenue for the selected reporting period.</p>
            <% if (dailyLabels.isEmpty()) { %>
                <div class="chart-empty">No sales data available for this period.</div>
            <% } else { %>
                <div class="chart-wrap">
                    <canvas id="dailyChart"></canvas>
                </div>
            <% } %>
        </div>

        <div class="chart-panel">
            <h2>Revenue by category</h2>
            <p>See which gear categories generate the most revenue.</p>
            <% if (categoryLabels.isEmpty()) { %>
                <div class="chart-empty">No category sales data available.</div>
            <% } else { %>
                <div class="chart-wrap">
                    <canvas id="categoryChart"></canvas>
                </div>
            <% } %>
        </div>

        <div class="chart-panel">
            <h2>Top-selling products</h2>
            <p>The five products with the highest units sold.</p>
            <% if (productLabels.isEmpty()) { %>
                <div class="chart-empty">No product sales data available.</div>
            <% } else { %>
                <div class="chart-wrap">
                    <canvas id="productChart"></canvas>
                </div>
            <% } %>
        </div>

        <div class="chart-panel wide">
            <h2>Top customers</h2>
            <p>Customers ranked by total order revenue.</p>
            <% if (customerLabels.isEmpty()) { %>
                <div class="chart-empty">No customer sales data available.</div>
            <% } else { %>
                <div class="chart-wrap">
                    <canvas id="customerChart"></canvas>
                </div>
            <% } %>
        </div>
    </section>

    <a class="analytics-back" href="admin.jsp">← Back to Admin Dashboard</a>
</main>

<script>
    const dailyData = <%= dailyData %>;
    const categoryData = <%= categoryData %>;
    const productData = <%= productData %>;
    const customerData = <%= customerData %>;

    Chart.defaults.font.family = "'DM Sans', sans-serif";
    Chart.defaults.color = "#66736d";

    const forest = "#183d32";
    const moss = "#8da58b";
    const orange = "#e47745";
    const lime = "#d4e36b";

    function moneyLabel(value) {
        return new Intl.NumberFormat("en-CA", {
            style: "currency",
            currency: "CAD"
        }).format(value);
    }

    function makeBarChart(id, data, label, color, formatMoney) {
        const canvas = document.getElementById(id);
        if (!canvas) return;

        new Chart(canvas, {
            type: "bar",
            data: {
                labels: data.labels,
                datasets: [{
                    label: label,
                    data: data.values,
                    backgroundColor: color,
                    borderRadius: 6,
                    maxBarThickness: 48
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: { display: false },
                    tooltip: {
                        callbacks: {
                            label: function(context) {
                                const value = context.parsed.y;
                                return formatMoney
                                    ? moneyLabel(value)
                                    : value + " units";
                            }
                        }
                    }
                },
                scales: {
                    y: {
                        beginAtZero: true,
                        ticks: {
                            callback: function(value) {
                                return formatMoney ? moneyLabel(value) : value;
                            }
                        },
                        grid: { color: "#e9ece6" }
                    },
                    x: {
                        grid: { display: false }
                    }
                }
            }
        });
    }

    const dailyCanvas = document.getElementById("dailyChart");
    if (dailyCanvas) {
        new Chart(dailyCanvas, {
            type: "line",
            data: {
                labels: dailyData.labels,
                datasets: [{
                    label: "Revenue",
                    data: dailyData.values,
                    borderColor: forest,
                    backgroundColor: "rgba(141,165,139,0.22)",
                    fill: true,
                    tension: 0.3,
                    pointRadius: 3
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: { display: false },
                    tooltip: {
                        callbacks: {
                            label: function(context) {
                                return moneyLabel(context.parsed.y);
                            }
                        }
                    }
                },
                scales: {
                    y: {
                        beginAtZero: true,
                        ticks: {
                            callback: function(value) {
                                return moneyLabel(value);
                            }
                        },
                        grid: { color: "#e9ece6" }
                    },
                    x: { grid: { display: false } }
                }
            }
        });
    }

    const categoryCanvas = document.getElementById("categoryChart");
    if (categoryCanvas) {
        new Chart(categoryCanvas, {
            type: "doughnut",
            data: {
                labels: categoryData.labels,
                datasets: [{
                    data: categoryData.values,
                    backgroundColor: [forest, moss, orange, lime, "#526d55", "#b5c6a8"]
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: {
                        position: "bottom"
                    },
                    tooltip: {
                        callbacks: {
                            label: function(context) {
                                return context.label + ": " + moneyLabel(context.parsed);
                            }
                        }
                    }
                }
            }
        });
    }

    makeBarChart("productChart", productData, "Units sold", moss, false);
    makeBarChart("customerChart", customerData, "Revenue", orange, true);
</script>
</body>
</html>
