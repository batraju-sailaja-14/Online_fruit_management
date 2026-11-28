package com.fruitshop.model;

import java.io.Serializable;

public class Fruit implements Serializable {
    private static final long serialVersionUID = 1L;

    private int id;
    private String name;
    private String category;
    private double pricePerKg;
    private double stockKg;
    private String imageUrl;
    private String origin;
    private String description;
    private String nutrition;
    private String benefits;

    public Fruit() {}

    public Fruit(int id, String name, String category, double pricePerKg, double stockKg,
                 String imageUrl, String origin, String description, String nutrition, String benefits) {
        this.id = id;
        this.name = name;
        this.category = category;
        this.pricePerKg = pricePerKg;
        this.stockKg = stockKg;
        this.imageUrl = imageUrl;
        this.origin = origin;
        this.description = description;
        this.nutrition = nutrition;
        this.benefits = benefits;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }

    public double getPricePerKg() { return pricePerKg; }
    public void setPricePerKg(double pricePerKg) { this.pricePerKg = pricePerKg; }

    public double getStockKg() { return stockKg; }
    public void setStockKg(double stockKg) { this.stockKg = stockKg; }

    public String getImageUrl() { return imageUrl; }
    public void setImageUrl(String imageUrl) { this.imageUrl = imageUrl; }

    public String getOrigin() { return origin; }
    public void setOrigin(String origin) { this.origin = origin; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public String getNutrition() { return nutrition; }
    public void setNutrition(String nutrition) { this.nutrition = nutrition; }

    public String getBenefits() { return benefits; }
    public void setBenefits(String benefits) { this.benefits = benefits; }

    public String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "");
    }

    public String toJson() {
        return "{"
            + "\"id\":" + id + ","
            + "\"name\":\"" + escapeJson(name) + "\","
            + "\"category\":\"" + escapeJson(category) + "\","
            + "\"pricePerKg\":" + pricePerKg + ","
            + "\"stockKg\":" + stockKg + ","
            + "\"imageUrl\":\"" + escapeJson(imageUrl) + "\","
            + "\"origin\":\"" + escapeJson(origin) + "\","
            + "\"description\":\"" + escapeJson(description) + "\","
            + "\"nutrition\":\"" + escapeJson(nutrition) + "\","
            + "\"benefits\":\"" + escapeJson(benefits) + "\""
            + "}";
    }
}
