package com.fruitshop.model;

import java.io.Serializable;

public class CartItem implements Serializable {
    private static final long serialVersionUID = 1L;

    private Fruit fruit;
    private double weightKg;

    public CartItem() {}

    public CartItem(Fruit fruit, double weightKg) {
        this.fruit = fruit;
        this.weightKg = Math.round(weightKg * 100.0) / 100.0;
    }

    public Fruit getFruit() { return fruit; }
    public void setFruit(Fruit fruit) { this.fruit = fruit; }

    public double getWeightKg() { return weightKg; }
    public void setWeightKg(double weightKg) {
        this.weightKg = Math.round(weightKg * 100.0) / 100.0;
    }

    public double getItemTotal() {
        if (fruit == null) return 0.0;
        return Math.round(weightKg * fruit.getPricePerKg() * 100.0) / 100.0;
    }

    public String toJson() {
        return "{"
            + "\"fruit\":" + (fruit != null ? fruit.toJson() : "null") + ","
            + "\"weightKg\":" + weightKg + ","
            + "\"itemTotal\":" + getItemTotal()
            + "}";
    }
}
