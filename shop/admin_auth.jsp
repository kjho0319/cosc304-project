
<%
String adminUser = (String) session.getAttribute("authenticatedUser");

if (adminUser == null) {
    session.setAttribute("loginMessage", "Please log in first.");
    response.sendRedirect("login.jsp");
    return;
}

boolean isAdmin = false;

try (Connection adminCon = getConnection();
     PreparedStatement adminPs = adminCon.prepareStatement(
         "SELECT 1 FROM storeadmin WHERE userid = ?")) {

    adminPs.setString(1, adminUser);

    try (ResultSet adminRs = adminPs.executeQuery()) {
        isAdmin = adminRs.next();
    }

} catch (SQLException ex) {
    application.log("Unable to verify administrator access", ex);
}

session.setAttribute("isAdmin", isAdmin);
if (!isAdmin) {
    response.sendError(HttpServletResponse.SC_FORBIDDEN,
        "You do not have administrator permission.");
    return;
}
%>
