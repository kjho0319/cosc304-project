<%@ page import="java.sql.*,java.util.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="admin_auth.jsp" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>
<%
// Lab 10: administrator view and update of warehouse inventory.
// Shows every product in every warehouse (missing rows count as 0) and lets the
// admin set a new quantity or add/subtract stock. Changes run in a transaction.
request.setCharacterEncoding("UTF-8");

final int LOW_STOCK = 5;
final int MAX_STOCK = 100000;

String message = (String) session.getAttribute("inventoryMessage");
session.removeAttribute("inventoryMessage");

if ("POST".equalsIgnoreCase(request.getMethod()))
{
    String result;
    int productId = -1, warehouseId = -1, amount = Integer.MIN_VALUE;
    String mode = request.getParameter("mode");   // "set" or "adjust"
    try
    {
        productId = Integer.parseInt(request.getParameter("productId"));
        warehouseId = Integer.parseInt(request.getParameter("warehouseId"));
        amount = Integer.parseInt(request.getParameter("amount").trim());
    }
    catch (Exception e)
    {
        productId = -1;
    }

    if (productId <= 0 || warehouseId <= 0 || amount == Integer.MIN_VALUE)
    {
        result = "Please enter a whole number.";
    }
    else if (!"set".equals(mode) && !"adjust".equals(mode))
    {
        result = "Unknown update type.";
    }
    else
    {
        try (Connection con = getConnection())
        {
            con.setAutoCommit(false);
            try
            {
                // Current quantity, locked until commit so two admins cannot overwrite each other
                Integer current = null;
                try (PreparedStatement ps = con.prepareStatement(
                        "SELECT quantity FROM productinventory WITH (UPDLOCK, HOLDLOCK) "
                      + "WHERE productId = ? AND warehouseId = ?"))
                {
                    ps.setInt(1, productId);
                    ps.setInt(2, warehouseId);
                    try (ResultSet rs = ps.executeQuery())
                    {
                        if (rs.next()) current = rs.getInt(1);
                    }
                }

                int oldQty = current == null ? 0 : current;
                long newQtyLong = "set".equals(mode) ? amount : (long) oldQty + amount;

                if (newQtyLong < 0)
                {
                    con.rollback();
                    result = "Not enough stock: quantity cannot go below 0 (currently " + oldQty + ").";
                }
                else if (newQtyLong > MAX_STOCK)
                {
                    con.rollback();
                    result = "Quantity cannot be more than " + MAX_STOCK + ".";
                }
                else
                {
                    int newQty = (int) newQtyLong;
                    int updated;
                    if (current != null)
                    {
                        try (PreparedStatement ps = con.prepareStatement(
                                "UPDATE productinventory SET quantity = ? WHERE productId = ? AND warehouseId = ?"))
                        {
                            ps.setInt(1, newQty);
                            ps.setInt(2, productId);
                            ps.setInt(3, warehouseId);
                            updated = ps.executeUpdate();
                        }
                    }
                    else
                    {
                        // No inventory row yet: create one using the product's list price.
                        // The SELECT returns no row if the product or warehouse does not exist.
                        try (PreparedStatement ps = con.prepareStatement(
                                "INSERT INTO productinventory (productId, warehouseId, quantity, price) "
                              + "SELECT p.productId, w.warehouseId, ?, p.productPrice "
                              + "FROM product p, warehouse w WHERE p.productId = ? AND w.warehouseId = ?"))
                        {
                            ps.setInt(1, newQty);
                            ps.setInt(2, productId);
                            ps.setInt(3, warehouseId);
                            updated = ps.executeUpdate();
                        }
                    }

                    if (updated == 1)
                    {
                        con.commit();
                        result = "Product " + productId + " in warehouse " + warehouseId
                               + " updated: " + oldQty + " -> " + newQty + ".";
                    }
                    else
                    {
                        con.rollback();
                        result = "That product or warehouse does not exist.";
                    }
                }
            }
            catch (SQLException ex)
            {
                con.rollback();
                throw ex;
            }
        }
        catch (SQLException ex)
        {
            log("Inventory update failed", ex);
            result = "Database error. No inventory was changed.";
        }
    }

    // Post/Redirect/Get so refreshing the page does not repeat the update
    session.setAttribute("inventoryMessage", result);
    String keepFilter = request.getParameter("filterWarehouse");
    response.sendRedirect("inventory.jsp" + (keepFilter == null || keepFilter.isEmpty() ? "" : "?warehouseId=" + java.net.URLEncoder.encode(keepFilter, "UTF-8")));
    return;
}

// GET: optional warehouse filter and "low stock only" filter
int filterWarehouse = 0;
try { filterWarehouse = Integer.parseInt(request.getParameter("warehouseId")); } catch (Exception e) { filterWarehouse = 0; }
boolean lowOnly = "on".equals(request.getParameter("lowOnly"));
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Warehouse Inventory</title>
<style>
    table { border-collapse: collapse; }
    th, td { border: 1px solid #999; padding: 4px 8px; }
    tr.low td { background: #fde2e2; }
    form.inline { display: inline; margin: 0; }
</style>
</head>
<body>
<%@ include file="header.jsp" %>
<h2>Warehouse Inventory</h2>
<% if (message != null) { %><p><b><%= escapeHtml(message) %></b></p><% } %>
<%
List<int[]> warehouseIds = new ArrayList<>();
List<String> warehouseNames = new ArrayList<>();
try (Connection con = getConnection())
{
    try (PreparedStatement ps = con.prepareStatement("SELECT warehouseId, warehouseName FROM warehouse ORDER BY warehouseId");
         ResultSet rs = ps.executeQuery())
    {
        while (rs.next())
        {
            warehouseIds.add(new int[] { rs.getInt(1) });
            warehouseNames.add(rs.getString(2));
        }
    }
%>
<form method="get" action="inventory.jsp">
    Warehouse:
    <select name="warehouseId">
        <option value="0">All warehouses</option>
<%  for (int i = 0; i < warehouseIds.size(); i++) { int wid = warehouseIds.get(i)[0]; %>
        <option value="<%= wid %>" <%= wid == filterWarehouse ? "selected" : "" %>><%= escapeHtml(warehouseNames.get(i)) %></option>
<%  } %>
    </select>
    <label><input type="checkbox" name="lowOnly" <%= lowOnly ? "checked" : "" %>> Low stock only (under <%= LOW_STOCK %>)</label>
    <input type="submit" value="Filter">
</form>
<p><small>Rows in red are low on stock. Products with no inventory record show 0 and get a record when you save.</small></p>
<%
    // Every product x every warehouse, so products with no stock row still appear
    String sql = "SELECT p.productId, p.productName, w.warehouseId, w.warehouseName, "
               + "ISNULL(pi.quantity, 0) AS quantity "
               + "FROM product p CROSS JOIN warehouse w "
               + "LEFT JOIN productinventory pi ON pi.productId = p.productId AND pi.warehouseId = w.warehouseId "
               + "WHERE (? = 0 OR w.warehouseId = ?) "
               + "AND (? = 0 OR ISNULL(pi.quantity, 0) < ?) "
               + "ORDER BY w.warehouseId, p.productName";
    try (PreparedStatement ps = con.prepareStatement(sql))
    {
        ps.setInt(1, filterWarehouse);
        ps.setInt(2, filterWarehouse);
        ps.setInt(3, lowOnly ? 1 : 0);
        ps.setInt(4, LOW_STOCK);
        try (ResultSet rs = ps.executeQuery())
        {
%>
<table>
<tr><th>Warehouse</th><th>Product Id</th><th>Product Name</th><th>Quantity</th><th>Set Quantity</th><th>Add / Remove Stock</th></tr>
<%
            int rows = 0, totalUnits = 0;
            String filterValue = filterWarehouse == 0 ? "" : String.valueOf(filterWarehouse);
            while (rs.next())
            {
                rows++;
                int pid = rs.getInt("productId");
                int wid = rs.getInt("warehouseId");
                int qty = rs.getInt("quantity");
                totalUnits += qty;
%>
<tr class="<%= qty < LOW_STOCK ? "low" : "" %>">
    <td><%= escapeHtml(rs.getString("warehouseName")) %></td>
    <td><%= pid %></td>
    <td><a href="product.jsp?id=<%= pid %>"><%= escapeHtml(rs.getString("productName")) %></a></td>
    <td align="right"><b><%= qty %></b></td>
    <td>
        <form class="inline" method="post" action="inventory.jsp">
            <input type="hidden" name="mode" value="set">
            <input type="hidden" name="productId" value="<%= pid %>">
            <input type="hidden" name="warehouseId" value="<%= wid %>">
            <input type="hidden" name="filterWarehouse" value="<%= filterValue %>">
            <input type="number" name="amount" min="0" max="<%= MAX_STOCK %>" value="<%= qty %>" style="width:80px" required>
            <input type="submit" value="Set">
        </form>
    </td>
    <td>
        <form class="inline" method="post" action="inventory.jsp">
            <input type="hidden" name="mode" value="adjust">
            <input type="hidden" name="productId" value="<%= pid %>">
            <input type="hidden" name="warehouseId" value="<%= wid %>">
            <input type="hidden" name="filterWarehouse" value="<%= filterValue %>">
            <input type="number" name="amount" placeholder="+10 or -3" style="width:80px" required>
            <input type="submit" value="Apply">
        </form>
    </td>
</tr>
<%
            }
            if (rows == 0)
                out.println("<tr><td colspan='6'>No inventory matches the filter.</td></tr>");
%>
</table>
<p><%= rows %> row(s), <%= totalUnits %> total unit(s) shown.</p>
<%
        }
    }
}
catch (SQLException ex)
{
    log("Unable to load inventory", ex);
    out.println("<p>Unable to load inventory: " + escapeHtml(ex.getMessage()) + "</p>");
}
%>
<p><a href="admin.jsp">Administrator Report</a> | <a href="index.jsp">Main Page</a></p>
</body>
</html>
