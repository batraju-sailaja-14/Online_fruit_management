package com.fruitshop.dao;

import com.fruitshop.model.FruitCustomerPurchase;
import com.fruitshop.model.Order;
import com.fruitshop.model.OrderItem;
import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class OrderDAO {

    public synchronized int createOrder(Order order) {
        String insertOrderSql = "INSERT INTO FS_ORDERS (user_id, customer_name, customer_phone, delivery_address, total_amount, payment_method, status) VALUES (?, ?, ?, ?, ?, ?, ?)";
        String insertItemSql = "INSERT INTO FS_ORDER_ITEMS (order_id, fruit_id, fruit_name, weight_kg, price_per_kg, item_total) VALUES (?, ?, ?, ?, ?, ?)";
        String updateStockSql = "UPDATE FS_FRUITS SET stock_kg = GREATEST(0, stock_kg - ?) WHERE id = ?";

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            int orderId = -1;
            try (PreparedStatement psOrder = conn.prepareStatement(insertOrderSql, Statement.RETURN_GENERATED_KEYS)) {
                psOrder.setInt(1, order.getUserId());
                psOrder.setString(2, order.getCustomerName());
                psOrder.setString(3, order.getCustomerPhone());
                psOrder.setString(4, order.getDeliveryAddress());
                psOrder.setDouble(5, order.getTotalAmount());
                psOrder.setString(6, order.getPaymentMethod());
                psOrder.setString(7, order.getStatus() != null ? order.getStatus() : "Order Placed");
                psOrder.executeUpdate();

                try (ResultSet rsKeys = psOrder.getGeneratedKeys()) {
                    if (rsKeys.next()) {
                        orderId = rsKeys.getInt(1);
                    }
                }
            }

            if (orderId <= 0) {
                conn.rollback();
                return -1;
            }

            // Insert Order Items and decrement stock
            try (PreparedStatement psItem = conn.prepareStatement(insertItemSql);
                 PreparedStatement psStock = conn.prepareStatement(updateStockSql)) {
                for (OrderItem item : order.getItems()) {
                    psItem.setInt(1, orderId);
                    psItem.setInt(2, item.getFruitId());
                    psItem.setString(3, item.getFruitName());
                    psItem.setDouble(4, item.getWeightKg());
                    psItem.setDouble(5, item.getPricePerKg());
                    psItem.setDouble(6, item.getItemTotal());
                    psItem.executeUpdate();

                    // Deduct stock in kg
                    psStock.setDouble(1, item.getWeightKg());
                    psStock.setInt(2, item.getFruitId());
                    psStock.executeUpdate();
                }
            }

            conn.commit();
            order.setId(orderId);
            return orderId;
        } catch (SQLException e) {
            e.printStackTrace();
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ignored) {}
            }
            return -1;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException ignored) {}
            }
        }
    }

    public List<Order> getOrdersByUserId(int userId) {
        List<Order> list = new ArrayList<>();
        String sql = "SELECT * FROM FS_ORDERS WHERE user_id = ? ORDER BY id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Order o = mapResultSetToOrder(rs);
                    o.setItems(getOrderItems(conn, o.getId()));
                    list.add(o);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Order> getAllOrders() {
        List<Order> list = new ArrayList<>();
        String sql = "SELECT * FROM FS_ORDERS ORDER BY id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Order o = mapResultSetToOrder(rs);
                o.setItems(getOrderItems(conn, o.getId()));
                list.add(o);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public Order getOrderById(int orderId) {
        String sql = "SELECT * FROM FS_ORDERS WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Order o = mapResultSetToOrder(rs);
                    o.setItems(getOrderItems(conn, o.getId()));
                    return o;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean updateOrderStatus(int orderId, String newStatus) {
        String sql = "UPDATE FS_ORDERS SET status = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, newStatus);
            ps.setInt(2, orderId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public double getTotalRevenue() {
        String sql = "SELECT SUM(total_amount) FROM FS_ORDERS WHERE status != 'Cancelled'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return Math.round(rs.getDouble(1) * 100.0) / 100.0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0.0;
    }

    public int getTotalOrderCount() {
        String sql = "SELECT COUNT(*) FROM FS_ORDERS";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    public int getPendingOrderCount() {
        String sql = "SELECT COUNT(*) FROM FS_ORDERS WHERE status IN ('Order Placed', 'Confirmed', 'Packed', 'Out for Delivery')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    private List<OrderItem> getOrderItems(Connection conn, int orderId) throws SQLException {
        List<OrderItem> items = new ArrayList<>();
        String sql = "SELECT * FROM FS_ORDER_ITEMS WHERE order_id = ? ORDER BY id ASC";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    OrderItem item = new OrderItem();
                    item.setId(rs.getInt("id"));
                    item.setOrderId(rs.getInt("order_id"));
                    item.setFruitId(rs.getInt("fruit_id"));
                    item.setFruitName(rs.getString("fruit_name"));
                    item.setWeightKg(rs.getDouble("weight_kg"));
                    item.setPricePerKg(rs.getDouble("price_per_kg"));
                    item.setItemTotal(rs.getDouble("item_total"));
                    items.add(item);
                }
            }
        }
        return items;
    }

    public List<FruitCustomerPurchase> getFruitCustomerPurchases(int fruitId) {
        List<FruitCustomerPurchase> list = new ArrayList<>();
        String sql = "SELECT oi.order_id, o.user_id, o.customer_name, o.customer_phone, o.delivery_address, "
                   + "       o.order_date, oi.weight_kg, oi.price_per_kg, oi.item_total, o.payment_method, o.status "
                   + "FROM FS_ORDER_ITEMS oi "
                   + "JOIN FS_ORDERS o ON oi.order_id = o.id "
                   + "WHERE oi.fruit_id = ? "
                   + "ORDER BY o.order_date DESC, o.id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, fruitId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    FruitCustomerPurchase p = new FruitCustomerPurchase(
                        rs.getInt("order_id"),
                        rs.getInt("user_id"),
                        rs.getString("customer_name"),
                        rs.getString("customer_phone"),
                        rs.getString("delivery_address"),
                        rs.getTimestamp("order_date"),
                        rs.getDouble("weight_kg"),
                        rs.getDouble("price_per_kg"),
                        rs.getDouble("item_total"),
                        rs.getString("payment_method"),
                        rs.getString("status")
                    );
                    list.add(p);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public Map<Integer, Double> getTotalSoldKgByFruit() {
        Map<Integer, Double> map = new HashMap<>();
        String sql = "SELECT fruit_id, SUM(weight_kg) AS total_sold FROM FS_ORDER_ITEMS GROUP BY fruit_id";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                map.put(rs.getInt("fruit_id"), Math.round(rs.getDouble("total_sold") * 100.0) / 100.0);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return map;
    }

    private Order mapResultSetToOrder(ResultSet rs) throws SQLException {
        Order o = new Order();
        o.setId(rs.getInt("id"));
        o.setUserId(rs.getInt("user_id"));
        o.setCustomerName(rs.getString("customer_name"));
        o.setCustomerPhone(rs.getString("customer_phone"));
        o.setDeliveryAddress(rs.getString("delivery_address"));
        o.setTotalAmount(rs.getDouble("total_amount"));
        o.setPaymentMethod(rs.getString("payment_method"));
        o.setStatus(rs.getString("status"));
        o.setOrderDate(rs.getTimestamp("order_date"));
        return o;
    }
}
