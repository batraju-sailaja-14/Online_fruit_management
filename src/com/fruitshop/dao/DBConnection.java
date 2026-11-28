package com.fruitshop.dao;

import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.Properties;

public class DBConnection {

    private static String dbType = "mysql";

    // MySQL defaults
    private static String mysqlUrl = "jdbc:mysql://localhost:3306/fruitshop_db?createDatabaseIfNotExist=true&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8";
    private static String mysqlUser = "root";
    private static String mysqlPassword = "root";

    // Oracle defaults
    private static String oracleUrl = "jdbc:oracle:thin:@localhost:1521:XE";
    private static String oracleUser = "system";
    private static String oraclePassword = "admin";

    // Resolved active connection info
    private static String activeUrl = null;
    private static String activeUser = null;
    private static String activePassword = null;
    private static boolean isMySql = true;

    private static volatile boolean initialized = false;

    static {
        loadConfig();
        registerDrivers();
    }

    private static void loadConfig() {
        Properties props = new Properties();
        try (InputStream in = DBConnection.class.getClassLoader().getResourceAsStream("db.properties")) {
            if (in != null) {
                props.load(in);
                dbType = props.getProperty("db.type", dbType).trim().toLowerCase();
                mysqlUrl = props.getProperty("db.mysql.url", mysqlUrl).trim();
                mysqlUser = props.getProperty("db.mysql.user", mysqlUser).trim();
                mysqlPassword = props.getProperty("db.mysql.password", mysqlPassword).trim();

                oracleUrl = props.getProperty("db.oracle.url", oracleUrl).trim();
                oracleUser = props.getProperty("db.oracle.user", oracleUser).trim();
                oraclePassword = props.getProperty("db.oracle.password", oraclePassword).trim();
            }
        } catch (Exception e) {
            System.err.println("[DBConnection] Could not read db.properties, using built-in defaults: " + e.getMessage());
        }
    }

    private static void registerDrivers() {
        // Try to register MySQL driver
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e1) {
            try {
                Class.forName("com.mysql.jdbc.Driver");
            } catch (ClassNotFoundException ignored) {}
        }

        // Try to register Oracle driver
        try {
            Class.forName("oracle.jdbc.OracleDriver");
        } catch (ClassNotFoundException ignored) {}
    }

    public static Connection getConnection() throws SQLException {
        ensureInitialized();
        if (activeUrl != null) {
            return DriverManager.getConnection(activeUrl, activeUser, activePassword);
        }
        throw new SQLException("No active database connection configured.");
    }

    public static synchronized void ensureInitialized() {
        if (initialized) return;

        loadConfig();
        boolean connected = false;

        if ("mysql".equalsIgnoreCase(dbType)) {
            connected = tryConnectMySql();
            if (!connected) {
                System.err.println("==========================================================================");
                System.err.println("[DBConnection] WARNING: Could not connect to MySQL at localhost:3306.");
                System.err.println("  1. Ensure your MySQL server / XAMPP MySQL is started.");
                System.err.println("  2. Check username/password in WebContent/WEB-INF/classes/db.properties.");
                System.err.println("  3. You can also import 'fruitshop_mysql.sql' into MySQL Workbench / phpMyAdmin.");
                System.err.println("[DBConnection] Attempting fallback to Oracle 21c XE...");
                System.err.println("==========================================================================");
                connected = tryConnectOracle();
            }
        } else {
            connected = tryConnectOracle();
            if (!connected) {
                System.err.println("[DBConnection] Oracle failed, trying MySQL fallback...");
                connected = tryConnectMySql();
            }
        }

        if (!connected) {
            System.err.println("[DBConnection] ERROR: Neither MySQL nor Oracle could be connected. Please start your database server.");
            return;
        }

        try (Connection conn = getConnectionDirect()) {
            initTables(conn);
            seedData(conn);
            initialized = true;
            System.out.println("[DBConnection] Online Fruit Shop Database initialized successfully on: " + (isMySql ? "MySQL" : "Oracle"));
        } catch (Exception e) {
            System.err.println("[DBConnection] Database schema initialization warning: " + e.getMessage());
            e.printStackTrace();
        }
    }

    private static Connection getConnectionDirect() throws SQLException {
        return DriverManager.getConnection(activeUrl, activeUser, activePassword);
    }

    private static boolean tryConnectMySql() {
        // Check with configured password
        String[] passwordsToTry = { mysqlPassword, "system", "", "root", "admin", "1234", "password" };
        for (String pwd : passwordsToTry) {
            try {
                // Ensure database exists first
                ensureMySqlDatabaseExists(pwd);
                try (Connection conn = DriverManager.getConnection(mysqlUrl, mysqlUser, pwd)) {
                    if (conn != null && !conn.isClosed()) {
                        activeUrl = mysqlUrl;
                        activeUser = mysqlUser;
                        activePassword = pwd;
                        isMySql = true;
                        System.out.println("[DBConnection] Connected to MySQL successfully (User: " + mysqlUser + ")");
                        return true;
                    }
                }
            } catch (SQLException ignored) {
                // Try next password
            }
        }
        return false;
    }

    private static void ensureMySqlDatabaseExists(String pwd) {
        String baseUrl = "jdbc:mysql://localhost:3306/?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8";
        try (Connection rootConn = DriverManager.getConnection(baseUrl, mysqlUser, pwd);
             Statement stmt = rootConn.createStatement()) {
            stmt.executeUpdate("CREATE DATABASE IF NOT EXISTS fruitshop_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci");
        } catch (Exception ignored) {}
    }

    private static boolean tryConnectOracle() {
        try (Connection conn = DriverManager.getConnection(oracleUrl, oracleUser, oraclePassword)) {
            if (conn != null && !conn.isClosed()) {
                activeUrl = oracleUrl;
                activeUser = oracleUser;
                activePassword = oraclePassword;
                isMySql = false;
                System.out.println("[DBConnection] Connected to Oracle XE successfully (User: " + oracleUser + ")");
                return true;
            }
        } catch (Exception ignored) {}
        return false;
    }

    private static void initTables(Connection conn) {
        try {
            String dbProduct = conn.getMetaData().getDatabaseProductName().toLowerCase();
            isMySql = dbProduct.contains("mysql") || dbProduct.contains("mariadb");
        } catch (Exception ignored) {}

        Statement stmt = null;
        try {
            stmt = conn.createStatement();

            if (isMySql) {
                // MySQL Tables
                stmt.execute(
                    "CREATE TABLE IF NOT EXISTS FS_USERS (" +
                    "  id INT AUTO_INCREMENT PRIMARY KEY, " +
                    "  username VARCHAR(50) UNIQUE NOT NULL, " +
                    "  password VARCHAR(100) NOT NULL, " +
                    "  full_name VARCHAR(100), " +
                    "  email VARCHAR(100), " +
                    "  phone VARCHAR(20), " +
                    "  address VARCHAR(300), " +
                    "  role VARCHAR(20) DEFAULT 'CUSTOMER', " +
                    "  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP" +
                    ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4"
                );

                stmt.execute(
                    "CREATE TABLE IF NOT EXISTS FS_FRUITS (" +
                    "  id INT AUTO_INCREMENT PRIMARY KEY, " +
                    "  name VARCHAR(150) NOT NULL, " +
                    "  category VARCHAR(50) NOT NULL, " +
                    "  price_per_kg DECIMAL(10,2) NOT NULL, " +
                    "  stock_kg DECIMAL(10,2) NOT NULL, " +
                    "  image_url VARCHAR(500), " +
                    "  origin VARCHAR(100), " +
                    "  description TEXT, " +
                    "  nutrition VARCHAR(500), " +
                    "  benefits VARCHAR(500), " +
                    "  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP" +
                    ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4"
                );

                stmt.execute(
                    "CREATE TABLE IF NOT EXISTS FS_ORDERS (" +
                    "  id INT AUTO_INCREMENT PRIMARY KEY, " +
                    "  user_id INT, " +
                    "  customer_name VARCHAR(100) NOT NULL, " +
                    "  customer_phone VARCHAR(20) NOT NULL, " +
                    "  delivery_address VARCHAR(300) NOT NULL, " +
                    "  total_amount DECIMAL(10,2) NOT NULL, " +
                    "  payment_method VARCHAR(50) NOT NULL, " +
                    "  status VARCHAR(50) DEFAULT 'Order Placed', " +
                    "  order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP" +
                    ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4"
                );

                stmt.execute(
                    "CREATE TABLE IF NOT EXISTS FS_ORDER_ITEMS (" +
                    "  id INT AUTO_INCREMENT PRIMARY KEY, " +
                    "  order_id INT NOT NULL, " +
                    "  fruit_id INT, " +
                    "  fruit_name VARCHAR(150) NOT NULL, " +
                    "  weight_kg DECIMAL(10,2) NOT NULL, " +
                    "  price_per_kg DECIMAL(10,2) NOT NULL, " +
                    "  item_total DECIMAL(10,2) NOT NULL, " +
                    "  FOREIGN KEY (order_id) REFERENCES FS_ORDERS(id) ON DELETE CASCADE" +
                    ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4"
                );
            } else {
                // Oracle Tables
                try {
                    stmt.execute(
                        "CREATE TABLE FS_USERS (" +
                        "  id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY, " +
                        "  username VARCHAR2(50) UNIQUE NOT NULL, " +
                        "  password VARCHAR2(100) NOT NULL, " +
                        "  full_name VARCHAR2(100), " +
                        "  email VARCHAR2(100), " +
                        "  phone VARCHAR2(20), " +
                        "  address VARCHAR2(300), " +
                        "  role VARCHAR2(20) DEFAULT 'CUSTOMER', " +
                        "  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP" +
                        ")"
                    );
                } catch (SQLException ignored) {}

                try {
                    stmt.execute(
                        "CREATE TABLE FS_FRUITS (" +
                        "  id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY, " +
                        "  name VARCHAR2(150) NOT NULL, " +
                        "  category VARCHAR2(50) NOT NULL, " +
                        "  price_per_kg NUMBER(10,2) NOT NULL, " +
                        "  stock_kg NUMBER(10,2) NOT NULL, " +
                        "  image_url VARCHAR2(500), " +
                        "  origin VARCHAR2(100), " +
                        "  description VARCHAR2(1000), " +
                        "  nutrition VARCHAR2(500), " +
                        "  benefits VARCHAR2(500), " +
                        "  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP" +
                        ")"
                    );
                } catch (SQLException ignored) {}

                try {
                    stmt.execute(
                        "CREATE TABLE FS_ORDERS (" +
                        "  id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY, " +
                        "  user_id NUMBER, " +
                        "  customer_name VARCHAR2(100) NOT NULL, " +
                        "  customer_phone VARCHAR2(20) NOT NULL, " +
                        "  delivery_address VARCHAR2(300) NOT NULL, " +
                        "  total_amount NUMBER(10,2) NOT NULL, " +
                        "  payment_method VARCHAR2(50) NOT NULL, " +
                        "  status VARCHAR2(50) DEFAULT 'Order Placed', " +
                        "  order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP" +
                        ")"
                    );
                } catch (SQLException ignored) {}

                try {
                    stmt.execute(
                        "CREATE TABLE FS_ORDER_ITEMS (" +
                        "  id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY, " +
                        "  order_id NUMBER REFERENCES FS_ORDERS(id) ON DELETE CASCADE, " +
                        "  fruit_id NUMBER, " +
                        "  fruit_name VARCHAR2(150) NOT NULL, " +
                        "  weight_kg NUMBER(10,2) NOT NULL, " +
                        "  price_per_kg NUMBER(10,2) NOT NULL, " +
                        "  item_total NUMBER(10,2) NOT NULL" +
                        ")"
                    );
                } catch (SQLException ignored) {}
            }

        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            if (stmt != null) {
                try { stmt.close(); } catch (SQLException ignored) {}
            }
        }
    }

    private static void seedData(Connection conn) {
        // Seed Users if none exist
        try (Statement checkStmt = conn.createStatement();
             ResultSet rs = checkStmt.executeQuery("SELECT COUNT(*) FROM FS_USERS")) {
            if (rs.next() && rs.getInt(1) == 0) {
                try (PreparedStatement ps = conn.prepareStatement(
                    "INSERT INTO FS_USERS (username, password, full_name, email, phone, address, role) VALUES (?, ?, ?, ?, ?, ?, ?)")) {
                    // Admin user
                    ps.setString(1, "admin");
                    ps.setString(2, "admin123");
                    ps.setString(3, "Fruit Store Administrator");
                    ps.setString(4, "admin@freshfruit.com");
                    ps.setString(5, "+91 98888 77777");
                    ps.setString(6, "Central Cold Storage Hub, Sector 18, Fruit Mandi");
                    ps.setString(7, "ADMIN");
                    ps.executeUpdate();

                    // Customer user
                    ps.setString(1, "customer");
                    ps.setString(2, "customer123");
                    ps.setString(3, "Priya Sharma");
                    ps.setString(4, "priya.sharma@example.com");
                    ps.setString(5, "+91 98765 43210");
                    ps.setString(6, "Flat 402, Green Valley Apartments, Indiranagar, Bengaluru");
                    ps.setString(7, "CUSTOMER");
                    ps.executeUpdate();

                    // Staff user
                    ps.setString(1, "staff");
                    ps.setString(2, "staff123");
                    ps.setString(3, "Kavita Nair (Store Staff)");
                    ps.setString(4, "staff@freshfruit.com");
                    ps.setString(5, "+91 97777 66666");
                    ps.setString(6, "Fruit Mandi Depot Counter #4, Bengaluru");
                    ps.setString(7, "STAFF");
                    ps.executeUpdate();
                    System.out.println("[DBConnection] Default users seeded (Admin, Customer, Staff).");
                }
            }

            // Ensure staff user exists even if DB was already seeded
            try (PreparedStatement checkStaff = conn.prepareStatement("SELECT COUNT(*) FROM FS_USERS WHERE LOWER(username) = 'staff'");
                 ResultSet rsStaff = checkStaff.executeQuery()) {
                if (rsStaff.next() && rsStaff.getInt(1) == 0) {
                    try (PreparedStatement insertStaff = conn.prepareStatement(
                        "INSERT INTO FS_USERS (username, password, full_name, email, phone, address, role) VALUES (?, ?, ?, ?, ?, ?, ?)")) {
                        insertStaff.setString(1, "staff");
                        insertStaff.setString(2, "staff123");
                        insertStaff.setString(3, "Kavita Nair (Store Staff)");
                        insertStaff.setString(4, "staff@freshfruit.com");
                        insertStaff.setString(5, "+91 97777 66666");
                        insertStaff.setString(6, "Fruit Mandi Depot Counter #4, Bengaluru");
                        insertStaff.setString(7, "STAFF");
                        insertStaff.executeUpdate();
                    }
                }
            } catch (Exception ignored) {}
        } catch (Exception e) {
            System.err.println("[DBConnection] Error seeding users: " + e.getMessage());
        }

        // Seed Fruits if none exist
        try (Statement checkStmt = conn.createStatement();
             ResultSet rs = checkStmt.executeQuery("SELECT COUNT(*) FROM FS_FRUITS")) {
            if (rs.next() && rs.getInt(1) == 0) {
                String sql = "INSERT INTO FS_FRUITS (name, category, price_per_kg, stock_kg, image_url, origin, description, nutrition, benefits) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
                try (PreparedStatement ps = conn.prepareStatement(sql)) {

                    Object[][] fruitList = {
                        {
                            "Alphonso Mango (Ratnagiri)",
                            "Tropical",
                            240.00,
                            65.0,
                            "https://images.unsplash.com/photo-1553279768-865429fa0078?auto=format&fit=crop&w=600&q=80",
                            "Ratnagiri, Maharashtra",
                            "The undisputed 'King of Mangoes'. Renowned for its rich golden-orange pulp, saffron aroma, and ultra-smooth fiberless texture. Harvested directly from coastal Devgad and Ratnagiri orchards.",
                            "Calories: 60 kcal | Vitamin C: 60% RDA | Vitamin A: 21% RDA | Potassium: 168 mg | Carbs: 15 g",
                            "Immunity booster, supports ocular vision health, promotes radiant skin glow and gut digestion."
                        },
                        {
                            "Royal Gala Apple (Himachal)",
                            "Tree Fruits",
                            160.00,
                            80.0,
                            "https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?auto=format&fit=crop&w=600&q=80",
                            "Shimla Valley, Himachal Pradesh",
                            "Hand-picked crisp, juicy Royal Gala apples from high-altitude Himalayan orchards. Features attractive golden-red blush, dense crunchy bite, and refreshing natural sweetness.",
                            "Calories: 52 kcal | Dietary Fiber: 2.4 g | Vitamin C: 14% RDA | Quercetin: High | Water: 85%",
                            "Cardiovascular protection, regulates blood sugar spikes, high soluble pectin fiber for gut microbiome."
                        },
                        {
                            "Nagpur Mandarin Orange",
                            "Citrus",
                            95.00,
                            90.0,
                            "https://images.unsplash.com/photo-1582979512210-99b6a53386f9?auto=format&fit=crop&w=600&q=80",
                            "Nagpur, Maharashtra",
                            "Geographically Indicated (GI) tagged Nagpur oranges. Characterized by easy-to-peel skin, succulent tender vesicles, and an invigorating balance of tart citrus and sweet juice.",
                            "Calories: 47 kcal | Vitamin C: 88% RDA | Folate: 8% RDA | Potassium: 181 mg | Calcium: 40 mg",
                            "Powerful cellular defense against cold, aids collagen production for youthful skin, stimulates hydration."
                        },
                        {
                            "Robusta Cavendish Banana",
                            "Tropical",
                            45.00,
                            120.0,
                            "https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?auto=format&fit=crop&w=600&q=80",
                            "Jalgaon, Maharashtra",
                            "Naturally ripened premium grade Cavendish bananas. Smooth, velvety flesh with wholesome carbohydrates and essential electrolytes. Perfect everyday energy fruit.",
                            "Calories: 89 kcal | Potassium: 358 mg | Vitamin B6: 20% RDA | Magnesium: 27 mg | Fiber: 2.6 g",
                            "Instant stamina release, supports healthy blood pressure levels, soothes stomach acidity."
                        },
                        {
                            "Kashmiri Red Cherry",
                            "Stone Fruits",
                            320.00,
                            35.0,
                            "https://images.unsplash.com/photo-1528825871115-3581a5387919?auto=format&fit=crop&w=600&q=80",
                            "Shopian, Kashmir Valley",
                            "Rare burgundy-red Kashmiri cherries harvested from cold mountain slopes. Sweet, firm, and succulent with intense aromatic flavor profile.",
                            "Calories: 50 kcal | Anthocyanins: High | Melatonin: Natural source | Vitamin C: 16% RDA",
                            "Reduces joint soreness and inflammation, aids restful natural sleep patterns, protects brain cells."
                        },
                        {
                            "Thompson Seedless Green Grapes",
                            "Berries",
                            110.00,
                            75.0,
                            "https://images.unsplash.com/photo-1537640538966-79f369143f8f?auto=format&fit=crop&w=600&q=80",
                            "Nashik Valley, Maharashtra",
                            "Crisp, oval amber-green table grapes with delightful crunch and zero seeds. Cultivated in India's premier wine-and-grape capital Nashik.",
                            "Calories: 69 kcal | Resveratrol: Present | Vitamin K: 18% RDA | Vitamin B1: 5% RDA",
                            "Optimizes vascular blood flow, combats oxidative cellular stress, provides clean natural hydration."
                        },
                        {
                            "Sharad Seedless Black Grapes",
                            "Berries",
                            130.00,
                            60.0,
                            "https://images.unsplash.com/photo-1596363505729-4190a9506133?auto=format&fit=crop&w=600&q=80",
                            "Nashik, Maharashtra",
                            "Deep midnight-purple seedless grapes packed with rich dark pigments and intense honeyed sweetness. Crisp bite and velvety juice.",
                            "Calories: 71 kcal | Anthocyanins: Ultra Rich | Iron: 0.36 mg | Fiber: 1.4 g",
                            "Maintains cardiovascular health, fortifies capillary strength, supports sharp vision."
                        },
                        {
                            "Mahabaleshwar Fresh Strawberry",
                            "Berries",
                            260.00,
                            40.0,
                            "https://images.unsplash.com/photo-1464965911861-746a04b4bca6?auto=format&fit=crop&w=600&q=80",
                            "Mahabaleshwar, Maharashtra",
                            "Farm-plucked bright crimson conical strawberries with sweet fragrant aroma and soft succulent bite. Grown in cool misty western ghat slopes.",
                            "Calories: 32 kcal | Vitamin C: 98% RDA | Manganese: 20% RDA | Folate: 6% RDA",
                            "Low glycemic index superfood, heart tonic, anti-inflammatory antioxidants."
                        },
                        {
                            "Golden Sweet Pineapple (Queen)",
                            "Tropical",
                            85.00,
                            55.0,
                            "https://images.unsplash.com/photo-1550258987-190a2d41a8ba?auto=format&fit=crop&w=600&q=80",
                            "Siliguri, West Bengal",
                            "Sun-matured Queen pineapples boasting deep yellow fragrant flesh, low acid bite, and pleasant tropical sweetness.",
                            "Calories: 50 kcal | Bromelain Enzyme: Active | Vitamin C: 79% RDA | Manganese: 44% RDA",
                            "Contains natural enzyme bromelain which digests complex proteins and clears sinus inflammation."
                        },
                        {
                            "Taiwan Red Lady Papaya",
                            "Tropical",
                            55.00,
                            70.0,
                            "https://images.unsplash.com/photo-1517282009859-f000ec3b26fe?auto=format&fit=crop&w=600&q=80",
                            "Anantapur, Andhra Pradesh",
                            "Lush coral-red flesh with silky buttery texture and musky sweet flavor. Rich in gentle natural papain digestive enzymes.",
                            "Calories: 43 kcal | Vitamin A: 19% RDA | Vitamin C: 70% RDA | Papain: Active | Fiber: 1.7 g",
                            "Aids digestive comfort, relieves bloating, enhances ocular health and skin revitalization."
                        },
                        {
                            "Kiran Crimson Watermelon",
                            "Melons",
                            35.00,
                            150.0,
                            "https://images.unsplash.com/photo-1587049352846-4a222e784d38?auto=format&fit=crop&w=600&q=80",
                            "Kolar, Karnataka",
                            "Extra-crisp, deep crimson flesh bursting with ultra-refreshing sweet juice and over 92% pure hydration. Harvested fresh from Karnataka plains.",
                            "Calories: 30 kcal | Lycopene: 4.5 mg | Citrulline: High | Vitamin A: 11% RDA | Water: 92%",
                            "Electrolyte hydration, relieves post-workout muscle fatigue through citrulline, sun defense."
                        },
                        {
                            "Ruby Red Pomegranate (Bhagwa)",
                            "Exotic",
                            190.00,
                            50.0,
                            "https://images.unsplash.com/photo-1541344999736-83eca872f242?auto=format&fit=crop&w=600&q=80",
                            "Solapur, Maharashtra",
                            "Prized Bhagwa variety loaded with dark ruby, soft-seeded arils dripping with sweet ruby nectar. Celebrated worldwide for medicinal purity.",
                            "Calories: 83 kcal | Punicalagins: Concentrated | Fiber: 4.0 g | Vitamin K: 21% RDA",
                            "Strengthens arterial elasticity, helps regulate blood pressure, supreme anti-aging defense."
                        },
                        {
                            "New Zealand Zespri Green Kiwi",
                            "Exotic",
                            280.00,
                            45.0,
                            "https://images.unsplash.com/photo-1585059895524-72359e06133a?auto=format&fit=crop&w=600&q=80",
                            "Bay of Plenty, New Zealand",
                            "Premium Zespri green kiwifruit with emerald green flesh, unique edible black seeds, and a zesty sweet-tart profile.",
                            "Calories: 61 kcal | Actinidin: Active | Vitamin C: 155% RDA | Potassium: 312 mg | Fiber: 3.0 g",
                            "Doubles the Vitamin C of oranges, eases protein digestion, fosters respiratory vitality."
                        },
                        {
                            "Allahabad Safeda Guava",
                            "Tropical",
                            75.00,
                            65.0,
                            "https://images.unsplash.com/photo-1536511135899-7360098df677?auto=format&fit=crop&w=600&q=80",
                            "Prayagraj, Uttar Pradesh",
                            "Classic creamy Allahabad Safeda guavas with pale yellow rind, aromatic white pulp, and mild sweet flavour. Soft tender seeds.",
                            "Calories: 68 kcal | Vitamin C: 380% RDA | Dietary Fiber: 5.4 g | Potassium: 417 mg",
                            "Immunity juggernaut with nearly 4x Vitamin C of citrus, maintains steady glucose levels."
                        },
                        {
                            "Pink Pitaya Dragon Fruit",
                            "Exotic",
                            220.00,
                            30.0,
                            "https://images.unsplash.com/photo-1527325678964-54921661f888?auto=format&fit=crop&w=600&q=80",
                            "Baramati, Maharashtra",
                            "Exotic magenta-skinned dragon fruit filled with brilliant fuchsia flesh and poppy-seed crunches. Lightly sweet with floral undertones.",
                            "Calories: 57 kcal | Betalain Pigments: High | Prebiotics: Rich | Iron: 10% RDA",
                            "Prebiotic fiber feeds beneficial probiotic bacteria, assists iron absorption and hemoglobin synthesis."
                        },
                        {
                            "Kashmiri Babgousha Pear",
                            "Tree Fruits",
                            140.00,
                            50.0,
                            "https://images.unsplash.com/photo-1615484477778-ca3b77940c25?auto=format&fit=crop&w=600&q=80",
                            "Baramulla, Kashmir",
                            "Tender, bell-shaped Kashmiri Babgousha pears. Pale green skin with delicate melting flesh that dissolves into aromatic sweet juice.",
                            "Calories: 57 kcal | Soluble Pectin: 3.1 g | Copper: 16% RDA | Vitamin K: 5% RDA",
                            "Gentle on sensitive stomachs, promotes fullness and healthy weight management."
                        },
                        {
                            "Hass Avocado (Grade A)",
                            "Exotic",
                            340.00,
                            25.0,
                            "https://images.unsplash.com/photo-1523049673857-eb18f1d7b578?auto=format&fit=crop&w=600&q=80",
                            "Kodaikanal Hills, Tamil Nadu",
                            "Silky, buttery Hass avocados with pebbled dark skin and rich nutty-green flesh. Grown in the pristine mist of Kodaikanal.",
                            "Calories: 160 kcal | Oleic Monounsaturated Fats: 10 g | Potassium: 485 mg | Fiber: 6.7 g",
                            "Boosts brain cognition, supports glowing hair and skin, maximizes absorption of nutrients."
                        },
                        {
                            "Golden Honey Muskmelon",
                            "Melons",
                            48.00,
                            85.0,
                            "https://images.unsplash.com/photo-1598170845058-32b9d6a5da37?auto=format&fit=crop&w=600&q=80",
                            "Dindigul, Tamil Nadu",
                            "Netted skin with luscious deep apricot-orange flesh that exudes intense honey-floral aroma. Refreshing and cooling.",
                            "Calories: 34 kcal | Beta-Carotene: Rich | Vitamin A: 68% RDA | Potassium: 267 mg",
                            "Soothes heated internal body temperature, promotes eye acuity, gentle natural diuretic."
                        }
                    };

                    for (Object[] row : fruitList) {
                        ps.setString(1, (String) row[0]);
                        ps.setString(2, (String) row[1]);
                        ps.setDouble(3, (Double) row[2]);
                        ps.setDouble(4, (Double) row[3]);
                        ps.setString(5, (String) row[4]);
                        ps.setString(6, (String) row[5]);
                        ps.setString(7, (String) row[6]);
                        ps.setString(8, (String) row[7]);
                        ps.setString(9, (String) row[8]);
                        ps.executeUpdate();
                    }
                    System.out.println("[DBConnection] Seeded 18 authentic fruits into " + (isMySql ? "MySQL" : "Oracle") + ".");
                }
            }
        } catch (Exception e) {
            System.err.println("[DBConnection] Error seeding fruits: " + e.getMessage());
        }

        // Seed a demo initial order if none exist
        try (Statement checkStmt = conn.createStatement();
             ResultSet rs = checkStmt.executeQuery("SELECT COUNT(*) FROM FS_ORDERS")) {
            if (rs.next() && rs.getInt(1) == 0) {
                String orderSql = "INSERT INTO FS_ORDERS (user_id, customer_name, customer_phone, delivery_address, total_amount, payment_method, status) VALUES (?, ?, ?, ?, ?, ?, ?)";
                try (PreparedStatement psOrder = conn.prepareStatement(orderSql, Statement.RETURN_GENERATED_KEYS)) {
                    psOrder.setInt(1, 2);
                    psOrder.setString(2, "Priya Sharma");
                    psOrder.setString(3, "+91 98765 43210");
                    psOrder.setString(4, "Flat 402, Green Valley Apartments, Indiranagar, Bengaluru");
                    psOrder.setDouble(5, 780.00);
                    psOrder.setString(6, "UPI (Google Pay)");
                    psOrder.setString(7, "Out for Delivery");
                    psOrder.executeUpdate();

                    ResultSet generatedKeys = psOrder.getGeneratedKeys();
                    int orderId = 1;
                    if (generatedKeys.next()) {
                        orderId = generatedKeys.getInt(1);
                    }

                    String itemSql = "INSERT INTO FS_ORDER_ITEMS (order_id, fruit_id, fruit_name, weight_kg, price_per_kg, item_total) VALUES (?, ?, ?, ?, ?, ?)";
                    try (PreparedStatement psItem = conn.prepareStatement(itemSql)) {
                        psItem.setInt(1, orderId);
                        psItem.setInt(2, 1);
                        psItem.setString(3, "Alphonso Mango (Ratnagiri)");
                        psItem.setDouble(4, 2.0);
                        psItem.setDouble(5, 240.00);
                        psItem.setDouble(6, 480.00);
                        psItem.executeUpdate();

                        psItem.setInt(1, orderId);
                        psItem.setInt(2, 2);
                        psItem.setString(3, "Royal Gala Apple (Himachal)");
                        psItem.setDouble(4, 1.5);
                        psItem.setDouble(5, 160.00);
                        psItem.setDouble(6, 240.00);
                        psItem.executeUpdate();

                        psItem.setInt(1, orderId);
                        psItem.setInt(2, 4);
                        psItem.setString(3, "Robusta Cavendish Banana");
                        psItem.setDouble(4, 1.0);
                        psItem.setDouble(5, 45.00);
                        psItem.setDouble(6, 45.00);
                        psItem.executeUpdate();
                    }
                    System.out.println("[DBConnection] Seeded demo order with items into " + (isMySql ? "MySQL" : "Oracle") + ".");
                }
            }
        } catch (Exception e) {
            System.err.println("[DBConnection] Error seeding demo order: " + e.getMessage());
        }
    }

    public static void main(String[] args) {
        System.out.println("Testing Fruit Shop Database connection...");
        ensureInitialized();
        try (Connection conn = getConnection()) {
            System.out.println("Active Database: " + (isMySql ? "MySQL" : "Oracle"));
            System.out.println("Connection successful: " + (conn != null && !conn.isClosed()));
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
