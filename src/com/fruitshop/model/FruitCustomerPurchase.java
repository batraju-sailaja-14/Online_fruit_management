package com.fruitshop.model;

import java.io.Serializable;
import java.sql.Timestamp;
import java.text.SimpleDateFormat;

public class FruitCustomerPurchase implements Serializable {
    private static final long serialVersionUID = 1L;

    private int orderId;
    private int userId;
    private String customerName;
    private String customerPhone;
    private String deliveryAddress;
    private Timestamp purchaseDate;
    private double weightKg;
    private double pricePerKg;
    private double itemTotal;
    private String paymentMethod;
    private String orderStatus;

    public FruitCustomerPurchase() {}

    public FruitCustomerPurchase(int orderId, int userId, String customerName, String customerPhone,
                                 String deliveryAddress, Timestamp purchaseDate, double weightKg,
                                 double pricePerKg, double itemTotal, String paymentMethod, String orderStatus) {
        this.orderId = orderId;
        this.userId = userId;
        this.customerName = customerName;
        this.customerPhone = customerPhone;
        this.deliveryAddress = deliveryAddress;
        this.purchaseDate = purchaseDate;
        this.weightKg = weightKg;
        this.pricePerKg = pricePerKg;
        this.itemTotal = itemTotal;
        this.paymentMethod = paymentMethod;
        this.orderStatus = orderStatus;
    }

    public int getOrderId() { return orderId; }
    public void setOrderId(int orderId) { this.orderId = orderId; }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }

    public String getCustomerPhone() { return customerPhone; }
    public void setCustomerPhone(String customerPhone) { this.customerPhone = customerPhone; }

    public String getDeliveryAddress() { return deliveryAddress; }
    public void setDeliveryAddress(String deliveryAddress) { this.deliveryAddress = deliveryAddress; }

    public Timestamp getPurchaseDate() { return purchaseDate; }
    public void setPurchaseDate(Timestamp purchaseDate) { this.purchaseDate = purchaseDate; }

    public double getWeightKg() { return weightKg; }
    public void setWeightKg(double weightKg) { this.weightKg = weightKg; }

    public double getPricePerKg() { return pricePerKg; }
    public void setPricePerKg(double pricePerKg) { this.pricePerKg = pricePerKg; }

    public double getItemTotal() { return itemTotal; }
    public void setItemTotal(double itemTotal) { this.itemTotal = itemTotal; }

    public String getPaymentMethod() { return paymentMethod; }
    public void setPaymentMethod(String paymentMethod) { this.paymentMethod = paymentMethod; }

    public String getOrderStatus() { return orderStatus; }
    public void setOrderStatus(String orderStatus) { this.orderStatus = orderStatus; }

    public String getFormattedDate() {
        if (purchaseDate == null) return "";
        SimpleDateFormat sdf = new SimpleDateFormat("dd MMM yyyy, hh:mm a");
        return sdf.format(purchaseDate);
    }

    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", "\\n").replace("\r", "");
    }

    public String toJson() {
        return "{"
            + "\"orderId\":" + orderId + ","
            + "\"userId\":" + userId + ","
            + "\"customerName\":\"" + escapeJson(customerName) + "\","
            + "\"customerPhone\":\"" + escapeJson(customerPhone) + "\","
            + "\"deliveryAddress\":\"" + escapeJson(deliveryAddress) + "\","
            + "\"purchaseDate\":\"" + getFormattedDate() + "\","
            + "\"weightKg\":" + weightKg + ","
            + "\"pricePerKg\":" + pricePerKg + ","
            + "\"itemTotal\":" + itemTotal + ","
            + "\"paymentMethod\":\"" + escapeJson(paymentMethod) + "\","
            + "\"orderStatus\":\"" + escapeJson(orderStatus) + "\""
            + "}";
    }
}
