
<%@ page import="java.sql.*,java.text.NumberFormat,java.util.Locale" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="auth.jsp" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>

<%
String userName = (String) session.getAttribute("authenticatedUser");
boolean isAdmin = false;

// Check whether the logged-in user is an administrator.
try (Connection con = getConnection();
     PreparedStatement ps = con.prepareStatement(
         "SELECT 1 FROM storeadmin WHERE userid = ?"))
{
    ps.setString(1, userName);
    try (ResultSet rs = ps.executeQuery())
    {
        isAdmin = rs.next();
    }
}
catch (SQLException ex)
{
    log("Unable to verify administrator status", ex);
}

session.setAttribute("isAdmin", isAdmin);

NumberFormat currency = NumberFormat.getCurrencyInstance(Locale.CANADA);
int orderCount = 0;
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Order History | Summit Supply</title>
    <style>
        .orders-container {
            max-width: 1100px;
            margin: 30px auto;
            padding: 0 22px;
        }

        .orders-heading {
            margin-bottom: 8px;
        }

        .orders-subtitle {
            color: #66736d;
            margin-bottom: 28px;
        }

        .order-card {
            background: #fffefa;
            border: 1px solid #dce1d8;
            border-radius: 16px;
            margin-bottom: 22px;
            overflow: hidden;
            box-shadow: 0 8px 24px rgba(23,35,31,.06);
        }

        .order-header {
            background: #183d32;
            color: white;
            padding: 18px 22px;
            display: flex;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 12px;
        }

        .order-header strong {
            color: #d4e36b;
        }

        .order-info {
            padding: 16px 22px;
            display: flex;
            flex-wrap: wrap;
            gap: 25px;
            border-bottom: 1px solid #dce1d8;
        }

        .order-info span {
            color: #66736d;
            font-size: 13px;
        }

        .order-info strong {
            display: block;
            color: #17231f;
            font-size: 15px;
        }

        .order-products {
            width: 100%;
            margin: 0;
            border: 0;
            border-radius: 0;
            box-shadow: none;
        }

        .order-total {
            padding: 16px 22px;
            text-align: right;
            font-size: 18px;
            font-weight: 700;
            color: #183d32;
            border-top: 1px solid #dce1d8;
        }

        .empty-orders {
            padding: 40px;
            text-align: center;
            background: #fffefa;
            border-radius: 16px;
            border: 1px solid #dce1d8;
        }

        @media(max-width:600px) {
            .order-header {
                flex-direction: column;
            }
        }
    </style>
</head>

<body>

<%@ include file="header.jsp" %>

<main class="orders-container">

    <h1 class="orders-heading">
        <%= isAdmin ? "All Customer Orders" : "My Order History" %>
    </h1>

    <p class="orders-subtitle">
        <%= isAdmin
            ? "Review customer purchases and order details."
            : "Keep track of your Summit Supply purchases." %>
    </p>

<%
String orderSQL =
    "SELECT o.orderId, o.orderDate, o.customerId, " +
    "c.firstName, c.lastName, o.totalAmount " +
    "FROM ordersummary o " +
    "JOIN customer c ON o.customerId = c.customerId " +
    (isAdmin ? "" : "WHERE c.userid = ? ") +
    "ORDER BY o.orderDate DESC, o.orderId DESC";

try (Connection con = getConnection();
     PreparedStatement orderPS = con.prepareStatement(orderSQL))
{
    if (!isAdmin)
        orderPS.setString(1, userName);

    try (ResultSet orders = orderPS.executeQuery())
    {
        while (orders.next())
        {
            orderCount++;

            int orderId = orders.getInt("orderId");
            String orderDate = orders.getString("orderDate");
            int customerId = orders.getInt("customerId");

            String customerName =
                orders.getString("firstName") + " " +
                orders.getString("lastName");

            java.math.BigDecimal total =
                orders.getBigDecimal("totalAmount");

            if (total == null)
                total = java.math.BigDecimal.ZERO;
%>

    <section class="order-card">

        <div class="order-header">
            <div>
                <strong>ORDER #<%= orderId %></strong>
            </div>

            <div>
                <%= escapeHtml(orderDate) %>
            </div>
        </div>

        <div class="order-info">
            <div>
                <span>Customer</span>
                <strong><%= escapeHtml(customerName) %></strong>
            </div>

            <div>
                <span>Customer ID</span>
                <strong><%= customerId %></strong>
            </div>

            <div>
                <span>Order Number</span>
                <strong>#<%= orderId %></strong>
            </div>
        </div>

        <table class="order-products">
            <thead>
                <tr>
                    <th>Product</th>
                    <th>Product ID</th>
                    <th>Quantity</th>
                    <th>Unit Price</th>
                    <th>Subtotal</th>
                </tr>
            </thead>

            <tbody>
<%
            String productSQL =
                "SELECT op.productId, p.productName, " +
                "op.quantity, op.price " +
                "FROM orderproduct op " +
                "JOIN product p ON op.productId = p.productId " +
                "WHERE op.orderId = ?";

            try (PreparedStatement productPS =
                     con.prepareStatement(productSQL))
            {
                productPS.setInt(1, orderId);

                try (ResultSet products = productPS.executeQuery())
                {
                    while (products.next())
                    {
                        int productId = products.getInt("productId");
                        int quantity = products.getInt("quantity");

                        java.math.BigDecimal price =
                            products.getBigDecimal("price");

                        if (price == null)
                            price = java.math.BigDecimal.ZERO;

                        java.math.BigDecimal subtotal =
                            price.multiply(
                                java.math.BigDecimal.valueOf(quantity));
%>
                <tr>
                    <td>
                        <strong><%= escapeHtml(products.getString("productName")) %></strong>
                    </td>
                    <td><%= productId %></td>
                    <td><%= quantity %></td>
                    <td><%= currency.format(price) %></td>
                    <td><%= currency.format(subtotal) %></td>
                </tr>
<%
                    }
                }
            }
%>
            </tbody>
        </table>

        <div class="order-total">
            Order Total: <%= currency.format(total) %>
        </div>

    </section>

<%
        }
    }
}
catch (SQLException ex)
{
    log("Unable to retrieve order history", ex);
%>
    <div class="empty-orders">
        <h2>Unable to load orders</h2>
        <p>There was a problem retrieving order information.</p>
    </div>
<%
}

if (orderCount == 0)
{
%>
    <div class="empty-orders">
        <h2>No orders found yet</h2>
        <p>Your purchases will appear here once you place an order.</p>
        <a class="button" href="listprod.jsp">Browse Climbing Gear</a>
    </div>
<%
}
%>

</main>

</body>
</html>
