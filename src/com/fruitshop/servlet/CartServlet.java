package com.fruitshop.servlet;

import com.fruitshop.dao.FruitDAO;
import com.fruitshop.model.Cart;
import com.fruitshop.model.Fruit;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;

@WebServlet(name = "CartServlet", urlPatterns = {"/cart", "/api/cart", "/CartServlet"})
public class CartServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private FruitDAO fruitDAO;

    @Override
    public void init() throws ServletException {
        fruitDAO = new FruitDAO();
    }

    private Cart getCart(HttpSession session) {
        Cart cart = (Cart) session.getAttribute("cart");
        if (cart == null) {
            cart = new Cart();
            session.setAttribute("cart", cart);
        }
        return cart;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();
        HttpSession session = request.getSession(true);
        Cart cart = getCart(session);
        out.print("{\"success\":true,\"cart\":" + cart.toJson() + "}");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();
        HttpSession session = request.getSession(true);
        Cart cart = getCart(session);

        String action = request.getParameter("action");
        if (action == null) action = "view";

        if ("add".equalsIgnoreCase(action)) {
            int fruitId = getIntParameter(request, "fruitId", 0);
            double weightKg = getDoubleParameter(request, "weightKg", 1.0);

            if (fruitId <= 0 || weightKg <= 0) {
                out.print("{\"success\":false,\"message\":\"Invalid fruit ID or weight in kg.\"}");
                return;
            }

            Fruit fruit = fruitDAO.getFruitById(fruitId);
            if (fruit == null) {
                out.print("{\"success\":false,\"message\":\"Fruit not found in store.\"}");
                return;
            }

            if (fruit.getStockKg() <= 0) {
                out.print("{\"success\":false,\"message\":\"Sorry, " + fruit.getName() + " is currently out of stock.\"}");
                return;
            }

            if (weightKg > fruit.getStockKg()) {
                weightKg = fruit.getStockKg();
            }

            cart.addItem(fruit, weightKg);
            out.print("{\"success\":true,\"message\":\"Added " + weightKg + " kg of " + fruit.getName() + " to cart!\",\"cart\":" + cart.toJson() + "}");

        } else if ("update".equalsIgnoreCase(action)) {
            int fruitId = getIntParameter(request, "fruitId", 0);
            double weightKg = getDoubleParameter(request, "weightKg", 0.0);

            if (fruitId <= 0) {
                out.print("{\"success\":false,\"message\":\"Invalid fruit ID.\"}");
                return;
            }

            Fruit fruit = fruitDAO.getFruitById(fruitId);
            if (fruit != null && weightKg > fruit.getStockKg()) {
                weightKg = fruit.getStockKg();
            }

            cart.updateWeight(fruitId, weightKg);
            out.print("{\"success\":true,\"message\":\"Cart weight updated!\",\"cart\":" + cart.toJson() + "}");

        } else if ("remove".equalsIgnoreCase(action)) {
            int fruitId = getIntParameter(request, "fruitId", 0);
            cart.removeItem(fruitId);
            out.print("{\"success\":true,\"message\":\"Item removed from cart.\",\"cart\":" + cart.toJson() + "}");

        } else if ("clear".equalsIgnoreCase(action)) {
            cart.clear();
            out.print("{\"success\":true,\"message\":\"Cart cleared.\",\"cart\":" + cart.toJson() + "}");

        } else if ("coupon".equalsIgnoreCase(action)) {
            String code = request.getParameter("code");
            boolean applied = cart.applyCoupon(code);
            if (applied) {
                out.print("{\"success\":true,\"message\":\"Coupon '" + code + "' applied! You got " + (int)(cart.getDiscountPercent() * 100) + "% off.\",\"cart\":" + cart.toJson() + "}");
            } else {
                out.print("{\"success\":false,\"message\":\"Invalid coupon code. Try 'FRUITFRESH' or 'HEALTHY20'.\",\"cart\":" + cart.toJson() + "}");
            }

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

    private double getDoubleParameter(HttpServletRequest request, String name, double defaultVal) {
        String val = request.getParameter(name);
        if (val == null) return defaultVal;
        try {
            return Double.parseDouble(val.trim());
        } catch (NumberFormatException e) {
            return defaultVal;
        }
    }
}
