package com.fruitshop.dao;

import com.fruitshop.model.Fruit;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class FruitDAO {

    public List<Fruit> getAllFruits() {
        List<Fruit> list = new ArrayList<>();
        String sql = "SELECT * FROM FS_FRUITS ORDER BY id ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapResultSetToFruit(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Fruit> searchFruits(String keyword, String category, String sortBy) {
        List<Fruit> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder("SELECT * FROM FS_FRUITS WHERE 1=1 ");
        List<Object> params = new ArrayList<>();

        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append("AND (LOWER(name) LIKE ? OR LOWER(category) LIKE ? OR LOWER(origin) LIKE ? OR LOWER(description) LIKE ?) ");
            String term = "%" + keyword.trim().toLowerCase() + "%";
            params.add(term);
            params.add(term);
            params.add(term);
            params.add(term);
        }

        if (category != null && !category.trim().isEmpty() && !"ALL".equalsIgnoreCase(category)) {
            sql.append("AND LOWER(category) = ? ");
            params.add(category.trim().toLowerCase());
        }

        if ("price_asc".equalsIgnoreCase(sortBy)) {
            sql.append("ORDER BY price_per_kg ASC");
        } else if ("price_desc".equalsIgnoreCase(sortBy)) {
            sql.append("ORDER BY price_per_kg DESC");
        } else if ("name_asc".equalsIgnoreCase(sortBy)) {
            sql.append("ORDER BY name ASC");
        } else if ("stock_asc".equalsIgnoreCase(sortBy)) {
            sql.append("ORDER BY stock_kg ASC");
        } else {
            sql.append("ORDER BY id ASC");
        }

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapResultSetToFruit(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public Fruit getFruitById(int id) {
        String sql = "SELECT * FROM FS_FRUITS WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToFruit(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean addFruit(Fruit fruit) {
        String sql = "INSERT INTO FS_FRUITS (name, category, price_per_kg, stock_kg, image_url, origin, description, nutrition, benefits) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, fruit.getName());
            ps.setString(2, fruit.getCategory());
            ps.setDouble(3, fruit.getPricePerKg());
            ps.setDouble(4, fruit.getStockKg());
            ps.setString(5, fruit.getImageUrl());
            ps.setString(6, fruit.getOrigin());
            ps.setString(7, fruit.getDescription());
            ps.setString(8, fruit.getNutrition());
            ps.setString(9, fruit.getBenefits());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean updateFruit(Fruit fruit) {
        String sql = "UPDATE FS_FRUITS SET name = ?, category = ?, price_per_kg = ?, stock_kg = ?, image_url = ?, origin = ?, description = ?, nutrition = ?, benefits = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, fruit.getName());
            ps.setString(2, fruit.getCategory());
            ps.setDouble(3, fruit.getPricePerKg());
            ps.setDouble(4, fruit.getStockKg());
            ps.setString(5, fruit.getImageUrl());
            ps.setString(6, fruit.getOrigin());
            ps.setString(7, fruit.getDescription());
            ps.setString(8, fruit.getNutrition());
            ps.setString(9, fruit.getBenefits());
            ps.setInt(10, fruit.getId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean deleteFruit(int id) {
        String sql = "DELETE FROM FS_FRUITS WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean updateStock(int id, double newStockKg) {
        String sql = "UPDATE FS_FRUITS SET stock_kg = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setDouble(1, Math.max(0.0, newStockKg));
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean restock(int id, double addedKg) {
        String sql = "UPDATE FS_FRUITS SET stock_kg = stock_kg + ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setDouble(1, Math.max(0.0, addedKg));
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public int getTotalFruitCount() {
        String sql = "SELECT COUNT(*) FROM FS_FRUITS";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    public double getTotalStockKg() {
        String sql = "SELECT SUM(stock_kg) FROM FS_FRUITS";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return Math.round(rs.getDouble(1) * 100.0) / 100.0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0.0;
    }

    public List<Fruit> getLowStockFruits(double thresholdKg) {
        List<Fruit> list = new ArrayList<>();
        String sql = "SELECT * FROM FS_FRUITS WHERE stock_kg <= ? ORDER BY stock_kg ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setDouble(1, thresholdKg);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapResultSetToFruit(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    private Fruit mapResultSetToFruit(ResultSet rs) throws SQLException {
        Fruit f = new Fruit();
        f.setId(rs.getInt("id"));
        f.setName(rs.getString("name"));
        f.setCategory(rs.getString("category"));
        f.setPricePerKg(rs.getDouble("price_per_kg"));
        f.setStockKg(rs.getDouble("stock_kg"));
        f.setImageUrl(rs.getString("image_url"));
        f.setOrigin(rs.getString("origin"));
        f.setDescription(rs.getString("description"));
        f.setNutrition(rs.getString("nutrition"));
        f.setBenefits(rs.getString("benefits"));
        return f;
    }
}
