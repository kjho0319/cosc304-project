<%@ page import="java.sql.*,java.util.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="auth.jsp" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>
<%@ include file="accountfields.jspf" %>
<%
// Lab 10: the logged-in customer edits their own profile and (optionally) password.
// The customer is found ONLY from the session, never from a URL/form id.
request.setCharacterEncoding("UTF-8");
String userName = (String) session.getAttribute("authenticatedUser");

List<String> errors = new ArrayList<>();
String accountMessage = (String) session.getAttribute("accountMessage");
session.removeAttribute("accountMessage");

Map<String, String> values = new HashMap<>();
boolean customerFound = false;

if ("POST".equalsIgnoreCase(request.getMethod()))
{
    for (String[] f : ACCOUNT_FIELDS)
        values.put(f[0], trimOrEmpty(request.getParameter(f[0])));
    customerFound = true;   // re-show what the user typed if there are errors

    String currentPw = request.getParameter("currentPassword") == null ? "" : request.getParameter("currentPassword");
    String newPw = request.getParameter("newPassword") == null ? "" : request.getParameter("newPassword");
    String confirm = request.getParameter("confirmPassword") == null ? "" : request.getParameter("confirmPassword");
    boolean changePw = !newPw.isEmpty() || !confirm.isEmpty();

    errors.addAll(validateProfile(values));
    if (changePw)
    {
        String pwError = checkPassword(newPw, confirm);
        if (pwError != null) errors.add(pwError);
    }

    if (errors.isEmpty())
    {
        try (Connection con = getConnection())
        {
            con.setAutoCommit(false);
            try
            {
                // Email must not belong to a different customer
                try (PreparedStatement ps = con.prepareStatement(
                        "SELECT COUNT(*) FROM customer WITH (UPDLOCK, HOLDLOCK) WHERE email = ? AND userid <> ?"))
                {
                    ps.setString(1, values.get("email"));
                    ps.setString(2, userName);
                    try (ResultSet rs = ps.executeQuery())
                    {
                        rs.next();
                        if (rs.getInt(1) > 0)
                            errors.add("That email is already used by another account.");
                    }
                }

                // Changing the password requires the current password
                if (changePw && errors.isEmpty())
                {
                    try (PreparedStatement ps = con.prepareStatement(
                            "SELECT COUNT(*) FROM customer WHERE userid = ? AND password = ?"))
                    {
                        ps.setString(1, userName);
                        ps.setString(2, currentPw);
                        try (ResultSet rs = ps.executeQuery())
                        {
                            rs.next();
                            if (rs.getInt(1) == 0)
                                errors.add("Current password is incorrect, so nothing was changed.");
                        }
                    }
                }

                if (errors.isEmpty())
                {
                    StringBuilder sql = new StringBuilder("UPDATE customer SET ");
                    for (int i = 0; i < ACCOUNT_FIELDS.length; i++)
                        sql.append(i == 0 ? "" : ", ").append(ACCOUNT_FIELDS[i][0]).append(" = ?");
                    if (changePw)
                        sql.append(", password = ?");
                    sql.append(" WHERE userid = ?");

                    try (PreparedStatement ps = con.prepareStatement(sql.toString()))
                    {
                        int i = 1;
                        for (String[] f : ACCOUNT_FIELDS)
                            ps.setString(i++, values.get(f[0]));
                        if (changePw)
                            ps.setString(i++, newPw);
                        ps.setString(i, userName);
                        ps.executeUpdate();
                    }
                    con.commit();
                    session.setAttribute("accountMessage",
                        changePw ? "Your account and password were updated." : "Your account was updated.");
                    response.sendRedirect("account.jsp");
                    return;
                }
                con.rollback();
            }
            catch (SQLException ex)
            {
                con.rollback();
                throw ex;
            }
        }
        catch (SQLException ex)
        {
            log("Account update failed", ex);
            errors.add("A database error occurred. Please try again.");
        }
    }
}
else
{
    // GET: load the current values
    try (Connection con = getConnection();
         PreparedStatement ps = con.prepareStatement(
             "SELECT firstName, lastName, email, phonenum, address, city, state, postalCode, country "
           + "FROM customer WHERE userid = ?"))
    {
        ps.setString(1, userName);
        try (ResultSet rs = ps.executeQuery())
        {
            if (rs.next())
            {
                customerFound = true;
                for (String[] f : ACCOUNT_FIELDS)
                    values.put(f[0], trimOrEmpty(rs.getString(f[0])));
            }
        }
    }
    catch (SQLException ex)
    {
        log("Unable to load account", ex);
        errors.add("Unable to load your account.");
    }
}
%>
<!DOCTYPE html>
<html lang="en">
<head><meta charset="UTF-8"><title>My Account</title></head>
<body>
<%@ include file="header.jsp" %>
<h2>My Account (<%= escapeHtml(userName) %>)</h2>

<% if (accountMessage != null) { %><p style="color:#070"><b><%= escapeHtml(accountMessage) %></b></p><% } %>
<% if (!errors.isEmpty()) { %>
<ul style="color:#b00">
<%   for (String e : errors) { %><li><%= escapeHtml(e) %></li><% } %>
</ul>
<% } %>

<% if (!customerFound) { %>
<p>No customer record was found for your login.</p>
<% } else { %>
<form method="post" action="account.jsp">
<h3>Profile</h3>
<table>
<% for (String[] f : ACCOUNT_FIELDS) { %>
<tr>
    <td><label for="<%= f[0] %>"><%= f[1] %><%= Boolean.parseBoolean(f[3]) ? " *" : "" %></label></td>
    <td><input id="<%= f[0] %>" name="<%= f[0] %>" type="<%= f[0].equals("email") ? "email" : "text" %>"
               maxlength="<%= f[2] %>" value="<%= escapeHtml(values.get(f[0])) %>"
               <%= Boolean.parseBoolean(f[3]) ? "required" : "" %>></td>
</tr>
<% } %>
</table>

<h3>Change Password <small>(leave blank to keep your current password)</small></h3>
<table>
<tr><td><label for="currentPassword">Current Password</label></td>
    <td><input id="currentPassword" name="currentPassword" type="password" maxlength="30"></td></tr>
<tr><td><label for="newPassword">New Password</label></td>
    <td><input id="newPassword" name="newPassword" type="password" maxlength="30"></td></tr>
<tr><td><label for="confirmPassword">Confirm New Password</label></td>
    <td><input id="confirmPassword" name="confirmPassword" type="password" maxlength="30"></td></tr>
</table>
<p><button type="submit">Save Changes</button></p>
</form>
<% } %>

<p><a href="customer.jsp">View Customer Information</a> | <a href="index.jsp">Main Page</a></p>
</body>
</html>
