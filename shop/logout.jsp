
<%
session.removeAttribute("authenticatedUser");
session.removeAttribute("loginMessage");
session.removeAttribute("isAdmin");
session.removeAttribute("productAdminMessage");

response.sendRedirect("index.jsp");
%>
