package com.fruitshop.model;

import java.io.Serializable;

public class OrderItem implements Serializable {
    private static final long serialVersionUID = 1L;

    private int id;
    private int orderId;
    private int fruitId;
    private String fruitName;
    private double weightKg;
    private double pricePerKg;
    private double itemTotal;

    public OrderItem() {}

    public OrderItem(int id, int orderId, int fruitId, String fruitName, double weightKg, double pricePerKg, double itemTotal) {
        this.id = id;
        this.orderId = orderId;
        this.fruitId = fruitId;
        this.fruitName = fruitName;
        this.weightKg = weightKg;
        this.pricePerKg = pricePerKg;
        this.itemTotal = itemTotal;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getOrderId() { return orderId; }
    public void setOrderId(int orderId) { this.orderId = orderId; }

    public int getFruitId() { return fruitId; }
    public void setFruitId(int fruitId) { this.fruitId = fruitId; }

    public String getFruitName() { return fruitName; }
    public void setFruitName(String fruitName) { this.fruitName = fruitName; }

    public double getWeightKg() { return weightKg; }
    public void setWeightKg(double weightKg) { this.weightKg = weightKg; }

    public double getPricePerKg() { return pricePerKg; }
    public void setPricePerKg(double pricePerKg) { this.pricePerKg = pricePerKg; }

    public double getItemTotal() { return itemTotal; }
    public void setItemTotal(double itemTotal) { this.itemTotal = itemTotal; }

    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", "\\n").replace("\r", "");
    }

    public String toJson() {
        return "{"
            + "\"id\":" + id + ","
            + "\"orderId\":" + orderId + ","
            + "\"fruitId\":" + fruitId + ","
            + "\"fruitName\":\"" + escapeJson(fruitName) + "\","
            + "\"weightKg\":" + weightKg + ","
            + "\"pricePerKg\":" + pricePerKg + ","
            + "\"itemTotal\":" + itemTotal
            + "}";
    }
}
