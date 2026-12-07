<%@ page import="java.sql.*,java.util.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>
<%@ include file="accountfields.jspf" %>
<%
// Lab 10: new customer registration.
// GET shows the form; POST validates, checks for duplicates, inserts, and logs the user in.
request.setCharacterEncoding("UTF-8");

Map<String, String> values = new HashMap<>();
for (String[] f : ACCOUNT_FIELDS)
    values.put(f[0], trimOrEmpty(request.getParameter(f[0])));
String newUserId = trimOrEmpty(request.getParameter("userid"));

List<String> errors = new ArrayList<>();

if ("POST".equalsIgnoreCase(request.getMethod()))
{
    String pw = request.getParameter("password") == null ? "" : request.getParameter("password");
    String confirm = request.getParameter("confirmPassword") == null ? "" : request.getParameter("confirmPassword");

    errors.addAll(validateProfile(values));
    if (!USERID_PATTERN.matcher(newUserId).matches())
        errors.add("User ID must be 3 to 20 letters, digits or underscores.");
    String pwError = checkPassword(pw, confirm);
    if (pwError != null)
        errors.add(pwError);

    if (errors.isEmpty())
    {
        try (Connection con = getConnection())
        {
            con.setAutoCommit(false);
            try
            {
                // Duplicate checks. UPDLOCK + HOLDLOCK stop two people registering
                // the same user id at the same moment.
                try (PreparedStatement ps = con.prepareStatement(
                        "SELECT userid, email FROM customer WITH (UPDLOCK, HOLDLOCK) WHERE userid = ? OR email = ?"))
                {
                    ps.setString(1, newUserId);
                    ps.setString(2, values.get("email"));
                    try (ResultSet rs = ps.executeQuery())
                    {
                        while (rs.next())
                        {
                            if (newUserId.equalsIgnoreCase(rs.getString("userid")))
                                errors.add("That user ID is already taken.");
                            if (values.get("email").equalsIgnoreCase(rs.getString("email")))
                                errors.add("An account with that email already exists.");
                        }
                    }
                }

                if (errors.isEmpty())
                {
                    try (PreparedStatement ps = con.prepareStatement(
                            "INSERT INTO customer (firstName, lastName, email, phonenum, address, city, "
                          + "state, postalCode, country, userid, password) VALUES (?,?,?,?,?,?,?,?,?,?,?)"))
                    {
                        int i = 1;
                        for (String[] f : ACCOUNT_FIELDS)
                            ps.setString(i++, values.get(f[0]));
                        ps.setString(i++, newUserId);
                        // NOTE: the course schema stores plaintext passwords (VARCHAR(30)).
                        // A real system would store a salted hash instead.
                        ps.setString(i, pw);
                        ps.executeUpdate();
                    }
                    con.commit();

                    session.setAttribute("authenticatedUser", newUserId);
                    session.setAttribute("accountMessage", "Welcome, " + values.get("firstName") + "! Your account was created.");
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
            log("Registration failed", ex);
            errors.add("A database error occurred. Please try again.");
        }
    }
}
%>
<!DOCTYPE html>
<html lang="en">
<head><meta charset="UTF-8"><title>Create an Account</title></head>
<body>
<%@ include file="header.jsp" %>
<h2>Create an Account</h2>

<% if (!errors.isEmpty()) { %>
<ul style="color:#b00">
<%   for (String e : errors) { %><li><%= escapeHtml(e) %></li><% } %>
</ul>
<% } %>

<form method="post" action="register.jsp">
<table>
<% for (String[] f : ACCOUNT_FIELDS) { %>
<tr>
    <td><label for="<%= f[0] %>"><%= f[1] %><%= Boolean.parseBoolean(f[3]) ? " *" : "" %></label></td>
    <td><input id="<%= f[0] %>" name="<%= f[0] %>" type="<%= f[0].equals("email") ? "email" : "text" %>"
               maxlength="<%= f[2] %>" value="<%= escapeHtml(values.get(f[0])) %>"
               <%= Boolean.parseBoolean(f[3]) ? "required" : "" %>></td>
</tr>
<% } %>
<tr>
    <td><label for="userid">User ID *</label></td>
    <td><input id="userid" name="userid" type="text" maxlength="20" pattern="[A-Za-z0-9_]{3,20}"
               title="3 to 20 letters, digits or underscores" value="<%= escapeHtml(newUserId) %>" required></td>
</tr>
<tr>
    <td><label for="password">Password *</label></td>
    <td><input id="password" name="password" type="password" minlength="6" maxlength="30" required>
        <small>6-30 characters, at least one letter and one number</small></td>
</tr>
<tr>
    <td><label for="confirmPassword">Confirm Password *</label></td>
    <td><input id="confirmPassword" name="confirmPassword" type="password" minlength="6" maxlength="30" required></td>
</tr>
</table>
<p><button type="submit">Create Account</button></p>
</form>
<p>Already have an account? <a href="login.jsp">Log in</a> | <a href="index.jsp">Main Page</a></p>
</body>
</html>
