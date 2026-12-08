<header class="site-header">
    <div class="brand-row">
        <a class="brand-lockup" href="index.jsp">
            <span class="brand-mark">S</span>
            <span>
                <span class="brand-name">Summit Supply</span>
                <span class="brand-tagline">Climb higher. Gear smarter.</span>
            </span>
        </a>
        <nav class="site-nav" aria-label="Main navigation">
            <a href="index.jsp">Home</a>
            <a href="listprod.jsp">Shop Gear</a>
            <a href="showcart.jsp">Cart</a>
            <a href="listorder.jsp">Orders</a>
            <% if (session.getAttribute("authenticatedUser") != null) { %>
                <a href="account.jsp">My Account</a>
                <a href="logout.jsp">Log Out</a>
            <% } else { %>
                <a href="login.jsp">Log In</a>
            <% } %>
            <% if (Boolean.TRUE.equals(session.getAttribute("isAdmin"))) { %>
                <a href="productmanagement.jsp">Products</a>
                <a href="admin.jsp">Sales Report</a>
                <a href="inventory.jsp">Inventory</a>
            <% } %>
        </nav>
    </div>
</header>
<link rel="stylesheet" href="styles.css">
