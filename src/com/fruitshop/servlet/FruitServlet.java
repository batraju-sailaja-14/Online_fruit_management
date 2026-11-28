package com.fruitshop.servlet;

import com.fruitshop.dao.FruitDAO;
import com.fruitshop.model.Fruit;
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

@WebServlet(name = "FruitServlet", urlPatterns = {"/fruits", "/api/fruits", "/FruitServlet"})
public class FruitServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private FruitDAO fruitDAO;

    @Override
    public void init() throws ServletException {
        fruitDAO = new FruitDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        String action = request.getParameter("action");
        if (action == null) action = "list";

        if ("detail".equalsIgnoreCase(action)) {
            // Full specifications / access for a specific fruit
            int id = getIntParameter(request, "id", 0);
            Fruit fruit = fruitDAO.getFruitById(id);
            if (fruit != null) {
                out.print("{\"success\":true,\"fruit\":" + fruit.toJson() + "}");
            } else {
                out.print("{\"success\":false,\"message\":\"Fruit not found\"}");
            }
            return;
        }

        // List / Search / Filter
        String keyword = request.getParameter("q");
        String category = request.getParameter("category");
        String sortBy = request.getParameter("sort");

        List<Fruit> fruits;
        if ((keyword != null && !keyword.trim().isEmpty()) || (category != null && !category.trim().isEmpty()) || sortBy != null) {
            fruits = fruitDAO.searchFruits(keyword, category, sortBy);
        } else {
            fruits = fruitDAO.getAllFruits();
        }

        StringBuilder sb = new StringBuilder("{\"success\":true,\"count\":")
                .append(fruits.size())
                .append(",\"fruits\":[");
        for (int i = 0; i < fruits.size(); i++) {
            if (i > 0) sb.append(",");
            sb.append(fruits.get(i).toJson());
        }
        sb.append("]}");
        out.print(sb.toString());
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        request.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();

        HttpSession session = request.getSession(false);
        User currentUser = session != null ? (User) session.getAttribute("user") : null;

        String action = request.getParameter("action");

        if ("restock".equalsIgnoreCase(action)) {
            // Both Admin and Staff can restock kilograms
            if (currentUser == null || !currentUser.canRestock()) {
                out.print("{\"success\":false,\"message\":\"Unauthorized: Staff or Administrator privileges required to restock.\"}");
                return;
            }

            int id = getIntParameter(request, "id", 0);
            double additionalKg = getDoubleParameter(request, "additionalKg", 0.0);
            if (id <= 0 || additionalKg <= 0) {
                out.print("{\"success\":false,\"message\":\"Valid fruit ID and additional kg required.\"}");
                return;
            }
            boolean success = fruitDAO.restock(id, additionalKg);
            out.print("{\"success\":" + success + ",\"message\":\"" + (success ? "Restocked successfully" : "Failed to restock") + "\"}");
            return;
        }

        // Add, Update, and Delete are strictly restricted to ADMINISTRATOR role
        if (currentUser == null || !currentUser.canManageCatalog()) {
            if (currentUser != null && currentUser.isStaff()) {
                out.print("{\"success\":false,\"message\":\"Permission Denied: Only Administrators can create, edit, or delete fruit varieties. Store Staff are restricted to inventory restocking and order dispatch.\"}");
            } else {
                out.print("{\"success\":false,\"message\":\"Unauthorized: Administrator privileges required.\"}");
            }
            return;
        }

        if ("add".equalsIgnoreCase(action)) {
            String name = request.getParameter("name");
            String category = request.getParameter("category");
            double pricePerKg = getDoubleParameter(request, "pricePerKg", 0.0);
            double stockKg = getDoubleParameter(request, "stockKg", 0.0);
            String imageUrl = request.getParameter("imageUrl");
            String origin = request.getParameter("origin");
            String description = request.getParameter("description");
            String nutrition = request.getParameter("nutrition");
            String benefits = request.getParameter("benefits");

            if (name == null || name.trim().isEmpty() || pricePerKg <= 0) {
                out.print("{\"success\":false,\"message\":\"Fruit name and valid price per kg are required.\"}");
                return;
            }

            if (imageUrl == null || imageUrl.trim().isEmpty()) {
                imageUrl = "https://images.unsplash.com/photo-1619566636858-adf3ef46400b?auto=format&fit=crop&w=600&q=80";
            }

            Fruit fruit = new Fruit(0, name.trim(), category != null ? category.trim() : "Fresh",
                    pricePerKg, stockKg, imageUrl.trim(), origin, description, nutrition, benefits);
            boolean success = fruitDAO.addFruit(fruit);
            out.print("{\"success\":" + success + ",\"message\":\"" + (success ? "Fruit added successfully" : "Failed to add fruit") + "\"}");

        } else if ("update".equalsIgnoreCase(action)) {
            int id = getIntParameter(request, "id", 0);
            String name = request.getParameter("name");
            String category = request.getParameter("category");
            double pricePerKg = getDoubleParameter(request, "pricePerKg", 0.0);
            double stockKg = getDoubleParameter(request, "stockKg", 0.0);
            String imageUrl = request.getParameter("imageUrl");
            String origin = request.getParameter("origin");
            String description = request.getParameter("description");
            String nutrition = request.getParameter("nutrition");
            String benefits = request.getParameter("benefits");

            if (id <= 0 || name == null || name.trim().isEmpty() || pricePerKg <= 0) {
                out.print("{\"success\":false,\"message\":\"Valid fruit details required.\"}");
                return;
            }

            Fruit fruit = new Fruit(id, name.trim(), category != null ? category.trim() : "Fresh",
                    pricePerKg, stockKg, imageUrl, origin, description, nutrition, benefits);
            boolean success = fruitDAO.updateFruit(fruit);
            out.print("{\"success\":" + success + ",\"message\":\"" + (success ? "Fruit updated successfully" : "Failed to update fruit") + "\"}");

        } else if ("delete".equalsIgnoreCase(action)) {
            int id = getIntParameter(request, "id", 0);
            boolean success = fruitDAO.deleteFruit(id);
            out.print("{\"success\":" + success + ",\"message\":\"" + (success ? "Fruit deleted successfully" : "Failed to delete fruit") + "\"}");

        } else {
            out.print("{\"success\":false,\"message\":\"Unknown action\"}");
        }
    }

    private boolean isAdmin(User user) {
        return user != null && user.isAdmin();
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
