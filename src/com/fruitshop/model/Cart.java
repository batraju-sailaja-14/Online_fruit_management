package com.fruitshop.model;

import java.io.Serializable;
import java.util.*;

public class Cart implements Serializable {
    private static final long serialVersionUID = 1L;

    private Map<Integer, CartItem> items = new LinkedHashMap<>();
    private String couponCode = null;
    private double discountPercent = 0.0;

    public Cart() {}

    public synchronized void addItem(Fruit fruit, double weightKg) {
        if (fruit == null || weightKg <= 0) return;
        int id = fruit.getId();
        if (items.containsKey(id)) {
            CartItem existing = items.get(id);
            double newWeight = Math.min(existing.getWeightKg() + weightKg, fruit.getStockKg());
            existing.setWeightKg(newWeight);
        } else {
            double initialWeight = Math.min(weightKg, fruit.getStockKg());
            items.put(id, new CartItem(fruit, initialWeight));
        }
    }

    public synchronized void updateWeight(int fruitId, double weightKg) {
        if (!items.containsKey(fruitId)) return;
        if (weightKg <= 0) {
            items.remove(fruitId);
        } else {
            CartItem item = items.get(fruitId);
            double maxStock = item.getFruit() != null ? item.getFruit().getStockKg() : 999;
            item.setWeightKg(Math.min(weightKg, maxStock));
        }
    }

    public synchronized void removeItem(int fruitId) {
        items.remove(fruitId);
    }

    public synchronized void clear() {
        items.clear();
        couponCode = null;
        discountPercent = 0.0;
    }

    public Collection<CartItem> getItems() {
        return items.values();
    }

    public int getItemCount() {
        return items.size();
    }

    public double getTotalWeightKg() {
        double total = 0.0;
        for (CartItem item : items.values()) {
            total += item.getWeightKg();
        }
        return Math.round(total * 100.0) / 100.0;
    }

    public double getSubtotal() {
        double subtotal = 0.0;
        for (CartItem item : items.values()) {
            subtotal += item.getItemTotal();
        }
        return Math.round(subtotal * 100.0) / 100.0;
    }

    public boolean applyCoupon(String code) {
        if (code == null) return false;
        String clean = code.trim().toUpperCase();
        if ("FRUITFRESH".equals(clean) || "FRESH10".equals(clean)) {
            this.couponCode = clean;
            this.discountPercent = 0.10; // 10%
            return true;
        } else if ("HEALTHY20".equals(clean) || "SAVE20".equals(clean)) {
            this.couponCode = clean;
            this.discountPercent = 0.20; // 20%
            return true;
        }
        return false;
    }

    public double getDiscountAmount() {
        if (discountPercent <= 0) return 0.0;
        return Math.round(getSubtotal() * discountPercent * 100.0) / 100.0;
    }

    public double getDeliveryFee() {
        if (items.isEmpty()) return 0.0;
        // Free delivery on orders above 499
        return getSubtotal() >= 499.0 ? 0.0 : 40.0;
    }

    public double getFinalTotal() {
        if (items.isEmpty()) return 0.0;
        double total = getSubtotal() - getDiscountAmount() + getDeliveryFee();
        return Math.max(0.0, Math.round(total * 100.0) / 100.0);
    }

    public String getCouponCode() { return couponCode; }
    public double getDiscountPercent() { return discountPercent; }

    public String toJson() {
        StringBuilder sb = new StringBuilder("{");
        sb.append("\"itemCount\":").append(getItemCount()).append(",");
        sb.append("\"totalWeightKg\":").append(getTotalWeightKg()).append(",");
        sb.append("\"subtotal\":").append(getSubtotal()).append(",");
        sb.append("\"discountAmount\":").append(getDiscountAmount()).append(",");
        sb.append("\"discountPercent\":").append(discountPercent * 100).append(",");
        sb.append("\"couponCode\":").append(couponCode != null ? "\"" + couponCode + "\"" : "null").append(",");
        sb.append("\"deliveryFee\":").append(getDeliveryFee()).append(",");
        sb.append("\"finalTotal\":").append(getFinalTotal()).append(",");
        sb.append("\"items\":[");
        int i = 0;
        for (CartItem item : items.values()) {
            if (i > 0) sb.append(",");
            sb.append(item.toJson());
            i++;
        }
        sb.append("]}");
        return sb.toString();
    }
}
