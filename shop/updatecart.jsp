<%@ page import="java.util.HashMap, java.util.ArrayList" %>
<%
// Lab 10: update the quantity of a cart item, remove an item, or empty the cart.
// Only POST is accepted so a link or page refresh cannot change the cart by accident.
if (!"POST".equalsIgnoreCase(request.getMethod()))
{
    response.sendRedirect("showcart.jsp");
    return;
}

final int MAX_QTY = 99;

String action = request.getParameter("action");
String id = request.getParameter("id");
String qtyText = request.getParameter("qty");

@SuppressWarnings("unchecked")
HashMap<String, ArrayList<Object>> productList =
    (HashMap<String, ArrayList<Object>>) session.getAttribute("productList");

String message;

if (productList == null || productList.isEmpty())
{
    message = "Your cart is already empty.";
}
else if ("clear".equals(action))
{
    productList.clear();
    message = "Your cart was emptied.";
}
else if (id == null || !productList.containsKey(id))
{
    message = "That product is not in your cart.";
}
else if ("remove".equals(action))
{
    String removedName = String.valueOf(productList.get(id).get(1));
    productList.remove(id);
    message = removedName + " was removed from your cart.";
}
else if ("update".equals(action))
{
    int qty;
    try
    {
        qty = Integer.parseInt(qtyText == null ? "" : qtyText.trim());
    }
    catch (NumberFormatException e)
    {
        qty = -1;
    }

    ArrayList<Object> product = productList.get(id);
    String productName = String.valueOf(product.get(1));

    if (qty < 0 || qty > MAX_QTY)
    {
        message = "Quantity must be a whole number from 0 to " + MAX_QTY + ".";
    }
    else if (qty == 0)
    {
        productList.remove(id);
        message = productName + " was removed from your cart.";
    }
    else
    {
        product.set(3, qty);
        message = "Quantity of " + productName + " updated to " + qty + ".";
    }
}
else
{
    message = "Unknown cart action.";
}

if (productList != null)
    session.setAttribute("productList", productList);
session.setAttribute("cartMessage", message);
response.sendRedirect("showcart.jsp");
%>
