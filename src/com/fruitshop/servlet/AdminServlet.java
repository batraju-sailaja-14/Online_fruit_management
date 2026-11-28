package com.fruitshop.servlet;

import com.fruitshop.dao.FruitDAO;
import com.fruitshop.dao.OrderDAO;
import com.fruitshop.dao.UserDAO;
import com.fruitshop.model.Fruit;
import com.fruitshop.model.FruitCustomerPurchase;
import com.fruitshop.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

@WebServlet(name = "AdminServlet", urlPatterns = {"/admin-stats", "/api/admin-stats", "/AdminServlet"})
public class AdminServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private FruitDAO fruitDAO;
    private OrderDAO orderDAO;
    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        fruitDAO = new FruitDAO();
        orderDAO = new OrderDAO();
        userDAO = new UserDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        HttpSession session = request.getSession(false);
        User currentUser = session != null ? (User) session.getAttribute("user") : null;

        if (currentUser == null || !currentUser.isAdmin()) {
            out.print("{\"success\":false,\"message\":\"Unauthorized. Admin role required.\"}");
            return;
        }

        String action = request.getParameter("action");

        // Action: Fetch detailed customer purchase records for a specific fruit
        if ("fruitPurchases".equalsIgnoreCase(action)) {
            int fruitId = 0;
            try {
                fruitId = Integer.parseInt(request.getParameter("fruitId"));
            } catch (Exception ignored) {}

            Fruit fruit = fruitDAO.getFruitById(fruitId);
            if (fruit == null) {
                out.print("{\"success\":false,\"message\":\"Fruit not found with ID: " + fruitId + "\"}");
                return;
            }

            List<FruitCustomerPurchase> purchases = orderDAO.getFruitCustomerPurchases(fruitId);
            double totalKgSold = 0.0;
            double totalRevenue = 0.0;
            Set<String> uniqueCustomers = new HashSet<>();

            for (FruitCustomerPurchase p : purchases) {
                totalKgSold += p.getWeightKg();
                totalRevenue += p.getItemTotal();
                if (p.getCustomerName() != null && !p.getCustomerName().trim().isEmpty()) {
                    uniqueCustomers.add(p.getCustomerName().trim().toLowerCase());
                }
            }

            totalKgSold = Math.round(totalKgSold * 100.0) / 100.0;
            totalRevenue = Math.round(totalRevenue * 100.0) / 100.0;

            StringBuilder sb = new StringBuilder("{");
            sb.append("\"success\":true,");
            sb.append("\"fruit\":").append(fruit.toJson()).append(",");
            sb.append("\"totalKgSold\":").append(totalKgSold).append(",");
            sb.append("\"totalRevenue\":").append(currentUser.canViewFinancials() ? totalRevenue : -1.0).append(",");
            sb.append("\"canViewFinancials\":").append(currentUser.canViewFinancials()).append(",");
            sb.append("\"totalOrders\":").append(purchases.size()).append(",");
            sb.append("\"uniqueCustomers\":").append(uniqueCustomers.size()).append(",");
            sb.append("\"purchases\":[");
            for (int i = 0; i < purchases.size(); i++) {
                if (i > 0) sb.append(",");
                sb.append(purchases.get(i).toJson());
            }
            sb.append("]}");
            out.print(sb.toString());
            return;
        }

        // Default: Full KPI summary & low stock & fruit sales map
        int totalFruits = fruitDAO.getTotalFruitCount();
        double totalStockKg = fruitDAO.getTotalStockKg();
        // Hide/mask financial revenue numbers from Store Staff
        double totalRevenue = currentUser.canViewFinancials() ? orderDAO.getTotalRevenue() : -1.0;
        int totalOrders = orderDAO.getTotalOrderCount();
        int pendingOrders = orderDAO.getPendingOrderCount();
        int totalCustomers = userDAO.getTotalCustomerCount();
        List<Fruit> lowStock = fruitDAO.getLowStockFruits(15.0);
        Map<Integer, Double> salesMap = orderDAO.getTotalSoldKgByFruit();

        StringBuilder sb = new StringBuilder("{");
        sb.append("\"success\":true,");
        sb.append("\"userRole\":\"").append(currentUser.getRole()).append("\",");
        sb.append("\"canManageCatalog\":").append(currentUser.canManageCatalog()).append(",");
        sb.append("\"canViewFinancials\":").append(currentUser.canViewFinancials()).append(",");
        sb.append("\"canRestock\":").append(currentUser.canRestock()).append(",");
        sb.append("\"canDispatchOrders\":").append(currentUser.canDispatchOrders()).append(",");
        sb.append("\"totalFruits\":").append(totalFruits).append(",");
        sb.append("\"totalStockKg\":").append(totalStockKg).append(",");
        sb.append("\"totalRevenue\":").append(totalRevenue).append(",");
        sb.append("\"totalOrders\":").append(totalOrders).append(",");
        sb.append("\"pendingOrders\":").append(pendingOrders).append(",");
        sb.append("\"totalCustomers\":").append(totalCustomers).append(",");
        sb.append("\"fruitSales\":{");
        int count = 0;
        for (Map.Entry<Integer, Double> e : salesMap.entrySet()) {
            if (count > 0) sb.append(",");
            sb.append("\"").append(e.getKey()).append("\":").append(e.getValue());
            count++;
        }
        sb.append("},");
        sb.append("\"lowStockFruits\":[");
        for (int i = 0; i < lowStock.size(); i++) {
            if (i > 0) sb.append(",");
            sb.append(lowStock.get(i).toJson());
        }
        sb.append("]}");
        out.print(sb.toString());
    }
}
