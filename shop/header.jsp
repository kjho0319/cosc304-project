
<header style="text-align:center">
    <h1><a href="index.jsp">Logan and Jun's Grocery</a></h1>

    <% if (Boolean.TRUE.equals(session.getAttribute("isAdmin"))) { %>
        <p>
            <a href="productmanagement.jsp">Product Management</a>
            |
            <a href="admin.jsp">Sales Report</a>
            |
            <a href="inventory.jsp">Inventory Management</a>
        </p>
    <% } %>
</header>
<hr>
