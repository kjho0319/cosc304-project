
<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="auth.jsp" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>

<%
String userName = (String) session.getAttribute("authenticatedUser");

String sql =
    "SELECT customerId, firstName, lastName, email, phonenum, " +
    "address, city, state, postalCode, country, userid " +
    "FROM customer WHERE userid = ?";

boolean customerFound = false;
String firstName = "";
String lastName = "";
String email = "";
String phone = "";
String address = "";
String city = "";
String state = "";
String postalCode = "";
String country = "";
int customerId = 0;

try (Connection con = getConnection();
     PreparedStatement ps = con.prepareStatement(sql))
{
    ps.setString(1, userName);

    try (ResultSet rs = ps.executeQuery())
    {
        if (rs.next())
        {
            customerFound = true;
            customerId = rs.getInt("customerId");
            firstName = rs.getString("firstName");
            lastName = rs.getString("lastName");
            email = rs.getString("email");
            phone = rs.getString("phonenum");
            address = rs.getString("address");
            city = rs.getString("city");
            state = rs.getString("state");
            postalCode = rs.getString("postalCode");
            country = rs.getString("country");
        }
    }
}
catch (SQLException ex)
{
    log("Unable to retrieve customer information", ex);
}
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>My Profile | Summit Supply</title>

<style>
.profile-container {
    max-width: 1050px;
    margin: 35px auto;
    padding: 0 22px;
}

.profile-hero {
    background: linear-gradient(120deg, #102a23, #285a46);
    color: white;
    padding: 35px;
    border-radius: 22px;
    margin-bottom: 25px;
    position: relative;
    overflow: hidden;
}

.profile-hero:after {
    content: "S";
    position: absolute;
    right: 35px;
    top: -50px;
    font: 700 230px Oswald, sans-serif;
    color: rgba(212,227,107,.09);
}

.profile-hero h1 {
    color: white;
    margin: 0 0 8px;
    position: relative;
    z-index: 1;
}

.profile-hero p {
    color: #d5e2d8;
    margin: 0;
    position: relative;
    z-index: 1;
}

.profile-id {
    display: inline-block;
    margin-top: 20px;
    padding: 7px 13px;
    border-radius: 30px;
    background: rgba(212,227,107,.16);
    color: #d4e36b;
    font-size: 12px;
    font-weight: 700;
    letter-spacing: 1px;
    position: relative;
    z-index: 1;
}

.profile-grid {
    display: grid;
    grid-template-columns: repeat(2, minmax(0, 1fr));
    gap: 20px;
}

.profile-card {
    background: #fffefa;
    border: 1px solid #dce1d8;
    border-radius: 17px;
    padding: 24px;
    box-shadow: 0 8px 24px rgba(23,35,31,.05);
}

.profile-card h2 {
    font-size: 22px;
    margin-top: 0;
    padding-bottom: 13px;
    border-bottom: 1px solid #dce1d8;
}

.profile-field {
    padding: 12px 0;
    border-bottom: 1px solid #edf0e9;
}

.profile-field:last-child {
    border-bottom: 0;
}

.profile-label {
    display: block;
    font-size: 12px;
    color: #66736d;
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: .8px;
}

.profile-value {
    display: block;
    margin-top: 4px;
    font-size: 15px;
    font-weight: 600;
    color: #17231f;
    overflow-wrap: anywhere;
}

.profile-actions {
    display: flex;
    flex-wrap: wrap;
    gap: 12px;
    margin-top: 25px;
}

.profile-actions a {
    display: inline-block;
    padding: 12px 19px;
    border-radius: 30px;
    background: #183d32;
    color: white;
    text-decoration: none;
}

.profile-actions a.secondary {
    background: #e9eee5;
    color: #183d32;
}

.profile-empty {
    text-align: center;
    background: #fffefa;
    padding: 40px;
    border-radius: 18px;
}

@media(max-width:650px) {
    .profile-grid {
        grid-template-columns: 1fr;
    }

    .profile-hero {
        padding: 25px;
    }
}
</style>
</head>

<body>

<%@ include file="header.jsp" %>

<main class="profile-container">

<% if (customerFound) { %>

    <section class="profile-hero">
        <h1>Welcome, <%= escapeHtml(firstName) %></h1>
        <p>Your Summit Supply customer profile.</p>
        <span class="profile-id">
            CUSTOMER #<%= customerId %>
        </span>
    </section>

    <div class="profile-grid">

        <section class="profile-card">
            <h2>Personal Information</h2>

            <div class="profile-field">
                <span class="profile-label">First Name</span>
                <span class="profile-value"><%= escapeHtml(firstName) %></span>
            </div>

            <div class="profile-field">
                <span class="profile-label">Last Name</span>
                <span class="profile-value"><%= escapeHtml(lastName) %></span>
            </div>

            <div class="profile-field">
                <span class="profile-label">Email Address</span>
                <span class="profile-value"><%= escapeHtml(email) %></span>
            </div>

            <div class="profile-field">
                <span class="profile-label">Phone Number</span>
                <span class="profile-value">
                    <%= phone == null || phone.trim().isEmpty()
                        ? "Not provided" : escapeHtml(phone) %>
                </span>
            </div>
        </section>

        <section class="profile-card">
            <h2>Shipping Address</h2>

            <div class="profile-field">
                <span class="profile-label">Street Address</span>
                <span class="profile-value"><%= escapeHtml(address) %></span>
            </div>

            <div class="profile-field">
                <span class="profile-label">City</span>
                <span class="profile-value"><%= escapeHtml(city) %></span>
            </div>

            <div class="profile-field">
                <span class="profile-label">Province / State</span>
                <span class="profile-value"><%= escapeHtml(state) %></span>
            </div>

            <div class="profile-field">
                <span class="profile-label">Postal Code</span>
                <span class="profile-value"><%= escapeHtml(postalCode) %></span>
            </div>

            <div class="profile-field">
                <span class="profile-label">Country</span>
                <span class="profile-value"><%= escapeHtml(country) %></span>
            </div>
        </section>

        <section class="profile-card">
            <h2>Account Details</h2>

            <div class="profile-field">
                <span class="profile-label">Username</span>
                <span class="profile-value"><%= escapeHtml(userName) %></span>
            </div>

            <div class="profile-field">
                <span class="profile-label">Customer ID</span>
                <span class="profile-value"><%= customerId %></span>
            </div>
        </section>

        <section class="profile-card">
            <h2>Your Account</h2>
            <p>Keep your contact details and shipping information up to date.</p>

            <div class="profile-actions">
                <a href="account.jsp">Edit Profile</a>
                <a href="listorder.jsp" class="secondary">View Orders</a>
            </div>
        </section>

    </div>

<% } else { %>

    <div class="profile-empty">
        <h1>Profile Not Found</h1>
        <p>We couldn't find a customer profile associated with your account.</p>
        <a class="button" href="index.jsp">Return Home</a>
    </div>

<% } %>

</main>

</body>
</html>
