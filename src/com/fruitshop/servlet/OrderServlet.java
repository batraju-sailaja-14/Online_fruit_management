package com.fruitshop.servlet;

import com.fruitshop.dao.OrderDAO;
import com.fruitshop.model.Cart;
import com.fruitshop.model.CartItem;
import com.fruitshop.model.Order;
import com.fruitshop.model.OrderItem;
import com.fruitshop.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

@WebServlet(name = "OrderServlet", urlPatterns = {"/order", "/api/order", "/OrderServlet"})
public class OrderServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private OrderDAO orderDAO;

    @Override
    public void init() throws ServletException {
        orderDAO = new OrderDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        HttpSession session = request.getSession(false);
        User currentUser = session != null ? (User) session.getAttribute("user") : null;

        String action = request.getParameter("action");
        if (action == null) action = "myOrders";

        if ("detail".equalsIgnoreCase(action)) {
            int orderId = getIntParameter(request, "id", 0);
            Order order = orderDAO.getOrderById(orderId);
            if (order != null) {
                out.print("{\"success\":true,\"order\":" + order.toJson() + "}");
            } else {
                out.print("{\"success\":false,\"message\":\"Order not found\"}");
            }
            return;
        }

        if ("allOrders".equalsIgnoreCase(action)) {
            if (currentUser == null || !currentUser.canDispatchOrders()) {
                out.print("{\"success\":false,\"message\":\"Unauthorized. Staff or Administrator role required to view dispatch orders.\"}");
                return;
            }
            List<Order> orders = orderDAO.getAllOrders();
            StringBuilder sb = new StringBuilder("{\"success\":true,\"orders\":[");
            for (int i = 0; i < orders.size(); i++) {
                if (i > 0) sb.append(",");
                sb.append(orders.get(i).toJson());
            }
            sb.append("]}");
            out.print(sb.toString());
            return;
        }

        // Default: myOrders
        if (currentUser == null) {
            out.print("{\"success\":false,\"message\":\"Please log in to view order history.\"}");
            return;
        }

        List<Order> orders = orderDAO.getOrdersByUserId(currentUser.getId());
        StringBuilder sb = new StringBuilder("{\"success\":true,\"orders\":[");
        for (int i = 0; i < orders.size(); i++) {
            if (i > 0) sb.append(",");
            sb.append(orders.get(i).toJson());
        }
        sb.append("]}");
        out.print(sb.toString());
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        request.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();

        HttpSession session = request.getSession(true);
        User currentUser = session != null ? (User) session.getAttribute("user") : null;
        Cart cart = (Cart) session.getAttribute("cart");

        String action = request.getParameter("action");
        if (action == null) action = "checkout";

        if ("checkout".equalsIgnoreCase(action)) {
            if (cart == null || cart.getItems().isEmpty()) {
                out.print("{\"success\":false,\"message\":\"Your fruit cart is empty. Add fresh fruits before checking out.\"}");
                return;
            }

            String customerName = request.getParameter("customerName");
            String customerPhone = request.getParameter("customerPhone");
            String deliveryAddress = request.getParameter("deliveryAddress");
            String paymentMethod = request.getParameter("paymentMethod");

            if (currentUser != null) {
                if (customerName == null || customerName.trim().isEmpty()) customerName = currentUser.getFullName();
                if (customerPhone == null || customerPhone.trim().isEmpty()) customerPhone = currentUser.getPhone();
                if (deliveryAddress == null || deliveryAddress.trim().isEmpty()) deliveryAddress = currentUser.getAddress();
            }

            if (customerName == null || customerName.trim().isEmpty() ||
                customerPhone == null || customerPhone.trim().isEmpty() ||
                deliveryAddress == null || deliveryAddress.trim().isEmpty()) {
                out.print("{\"success\":false,\"message\":\"Please provide recipient name, contact phone, and delivery address.\"}");
                return;
            }

            if (paymentMethod == null || paymentMethod.trim().isEmpty()) {
                paymentMethod = "Cash on Delivery";
            }

            Order order = new Order();
            order.setUserId(currentUser != null ? currentUser.getId() : 0);
            order.setCustomerName(customerName.trim());
            order.setCustomerPhone(customerPhone.trim());
            order.setDeliveryAddress(deliveryAddress.trim());
            order.setTotalAmount(cart.getFinalTotal());
            order.setPaymentMethod(paymentMethod.trim());
            order.setStatus("Order Placed");

            for (CartItem ci : cart.getItems()) {
                OrderItem oi = new OrderItem();
                oi.setFruitId(ci.getFruit().getId());
                oi.setFruitName(ci.getFruit().getName());
                oi.setWeightKg(ci.getWeightKg());
                oi.setPricePerKg(ci.getFruit().getPricePerKg());
                oi.setItemTotal(ci.getItemTotal());
                order.addItem(oi);
            }

            int orderId = orderDAO.createOrder(order);
            if (orderId > 0) {
                // Clear cart on successful order placement
                cart.clear();
                Order placedOrder = orderDAO.getOrderById(orderId);
                out.print("{\"success\":true,\"message\":\"Your fruit order has been placed successfully! Order ID: #" + orderId + "\",\"order\":" + (placedOrder != null ? placedOrder.toJson() : "null") + "}");
            } else {
                out.print("{\"success\":false,\"message\":\"Unable to place order due to a system error. Please try again.\"}");
            }

        } else if ("updateStatus".equalsIgnoreCase(action)) {
            if (currentUser == null || !currentUser.canDispatchOrders()) {
                out.print("{\"success\":false,\"message\":\"Unauthorized: Staff or Administrator privileges required to update dispatch status.\"}");
                return;
            }

            int orderId = getIntParameter(request, "orderId", 0);
            String newStatus = request.getParameter("status");

            if (orderId <= 0 || newStatus == null || newStatus.trim().isEmpty()) {
                out.print("{\"success\":false,\"message\":\"Order ID and valid status required.\"}");
                return;
            }

            boolean success = orderDAO.updateOrderStatus(orderId, newStatus.trim());
            out.print("{\"success\":" + success + ",\"message\":\"" + (success ? "Order status updated to '" + newStatus + "'." : "Failed to update order status.") + "\"}");

        } else {
            out.print("{\"success\":false,\"message\":\"Unknown action\"}");
        }
    }

    private int getIntParameter(HttpServletRequest request, String name, int defaultVal) {
        String val = request.getParameter(name);
        if (val == null) return defaultVal;
        try {
            return Integer.parseInt(val.trim());
        } catch (NumberFormatException e) {
            return defaultVal;
        }
    }
}
