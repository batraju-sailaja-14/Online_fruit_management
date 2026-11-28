package com.fruitshop.model;

import java.io.Serializable;

public class User implements Serializable {
    private static final long serialVersionUID = 1L;

    private int id;
    private String username;
    private String password;
    private String fullName;
    private String email;
    private String phone;
    private String address;
    private String role; // "CUSTOMER" or "ADMIN"

    public User() {}

    public User(int id, String username, String password, String fullName, String email, String phone, String address, String role) {
        this.id = id;
        this.username = username;
        this.password = password;
        this.fullName = fullName;
        this.email = email;
        this.phone = phone;
        this.address = address;
        this.role = role;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }

    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }

    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }

    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }

    public boolean isAdmin() {
        return "ADMIN".equalsIgnoreCase(role) || "STAFF".equalsIgnoreCase(role);
    }

    public boolean isSuperAdmin() {
        return "ADMIN".equalsIgnoreCase(role);
    }

    public boolean isStaff() {
        return "STAFF".equalsIgnoreCase(role);
    }

    public boolean canManageCatalog() {
        return isSuperAdmin();
    }

    public boolean canViewFinancials() {
        return isSuperAdmin();
    }

    public boolean canRestock() {
        return isSuperAdmin() || isStaff();
    }

    public boolean canDispatchOrders() {
        return isSuperAdmin() || isStaff();
    }

    public boolean isCustomer() {
        return role == null || "CUSTOMER".equalsIgnoreCase(role);
    }

    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", "\\n").replace("\r", "");
    }

    public String toJson() {
        return "{"
            + "\"id\":" + id + ","
            + "\"username\":\"" + escapeJson(username) + "\","
            + "\"fullName\":\"" + escapeJson(fullName) + "\","
            + "\"email\":\"" + escapeJson(email) + "\","
            + "\"phone\":\"" + escapeJson(phone) + "\","
            + "\"address\":\"" + escapeJson(address) + "\","
            + "\"role\":\"" + escapeJson(role) + "\""
            + "}";
    }
}
