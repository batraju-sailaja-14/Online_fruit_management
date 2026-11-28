-- =====================================================================
-- Online Fruit Shop Management System - MySQL Database Schema & Seed
-- Target Database: MySQL 5.7+ / MySQL 8.x / MariaDB
-- =====================================================================

CREATE DATABASE IF NOT EXISTS `fruitshop_db` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `fruitshop_db`;

-- ---------------------------------------------------------------------
-- 1. Table: FS_USERS
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `FS_USERS` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `username` VARCHAR(50) NOT NULL UNIQUE,
  `password` VARCHAR(100) NOT NULL,
  `full_name` VARCHAR(100) DEFAULT NULL,
  `email` VARCHAR(100) DEFAULT NULL,
  `phone` VARCHAR(20) DEFAULT NULL,
  `address` VARCHAR(300) DEFAULT NULL,
  `role` VARCHAR(20) DEFAULT 'CUSTOMER',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ---------------------------------------------------------------------
-- 2. Table: FS_FRUITS
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `FS_FRUITS` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `name` VARCHAR(150) NOT NULL,
  `category` VARCHAR(50) NOT NULL,
  `price_per_kg` DECIMAL(10,2) NOT NULL,
  `stock_kg` DECIMAL(10,2) NOT NULL,
  `image_url` VARCHAR(500) DEFAULT NULL,
  `origin` VARCHAR(100) DEFAULT NULL,
  `description` TEXT,
  `nutrition` VARCHAR(500) DEFAULT NULL,
  `benefits` VARCHAR(500) DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ---------------------------------------------------------------------
-- 3. Table: FS_ORDERS
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `FS_ORDERS` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `user_id` INT DEFAULT NULL,
  `customer_name` VARCHAR(100) NOT NULL,
  `customer_phone` VARCHAR(20) NOT NULL,
  `delivery_address` VARCHAR(300) NOT NULL,
  `total_amount` DECIMAL(10,2) NOT NULL,
  `payment_method` VARCHAR(50) NOT NULL,
  `status` VARCHAR(50) DEFAULT 'Order Placed',
  `order_date` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ---------------------------------------------------------------------
-- 4. Table: FS_ORDER_ITEMS
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `FS_ORDER_ITEMS` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `order_id` INT NOT NULL,
  `fruit_id` INT DEFAULT NULL,
  `fruit_name` VARCHAR(150) NOT NULL,
  `weight_kg` DECIMAL(10,2) NOT NULL,
  `price_per_kg` DECIMAL(10,2) NOT NULL,
  `item_total` DECIMAL(10,2) NOT NULL,
  CONSTRAINT `fk_order_items_order` FOREIGN KEY (`order_id`) REFERENCES `FS_ORDERS` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =====================================================================
-- SEED DATA
-- =====================================================================

-- Default Users
INSERT INTO `FS_USERS` (`id`, `username`, `password`, `full_name`, `email`, `phone`, `address`, `role`)
VALUES
  (1, 'admin', 'admin123', 'Fruit Store Administrator', 'admin@freshfruit.com', '+91 98888 77777', 'Central Cold Storage Hub, Sector 18, Fruit Mandi', 'ADMIN'),
  (2, 'customer', 'customer123', 'Priya Sharma', 'priya.sharma@example.com', '+91 98765 43210', 'Flat 402, Green Valley Apartments, Indiranagar, Bengaluru', 'CUSTOMER'),
  (3, 'staff', 'staff123', 'Kavita Nair (Store Staff)', 'staff@freshfruit.com', '+91 97777 66666', 'Fruit Mandi Depot Counter #4, Bengaluru', 'STAFF')
ON DUPLICATE KEY UPDATE `full_name` = VALUES(`full_name`);

-- Authentic Fruit Inventory with Per-KG Pricing & Origins
INSERT INTO `FS_FRUITS` (`id`, `name`, `category`, `price_per_kg`, `stock_kg`, `image_url`, `origin`, `description`, `nutrition`, `benefits`)
VALUES
  (1, 'Alphonso Mango (Ratnagiri)', 'Tropical', 240.00, 65.0, 'https://images.unsplash.com/photo-1553279768-865429fa0078?auto=format&fit=crop&w=600&q=80', 'Ratnagiri, Maharashtra', 'The undisputed King of Mangoes. Renowned for its rich golden-orange pulp, saffron aroma, and ultra-smooth fiberless texture. Harvested directly from coastal Devgad and Ratnagiri orchards.', 'Calories: 60 kcal | Vitamin C: 60% RDA | Vitamin A: 21% RDA | Potassium: 168 mg | Carbs: 15 g', 'Immunity booster, supports ocular vision health, promotes radiant skin glow and gut digestion.'),
  (2, 'Royal Gala Apple (Himachal)', 'Tree Fruits', 160.00, 80.0, 'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?auto=format&fit=crop&w=600&q=80', 'Shimla Valley, Himachal Pradesh', 'Hand-picked crisp, juicy Royal Gala apples from high-altitude Himalayan orchards. Features attractive golden-red blush, dense crunchy bite, and refreshing natural sweetness.', 'Calories: 52 kcal | Dietary Fiber: 2.4 g | Vitamin C: 14% RDA | Quercetin: High | Water: 85%', 'Cardiovascular protection, regulates blood sugar spikes, high soluble pectin fiber for gut microbiome.'),
  (3, 'Nagpur Mandarin Orange', 'Citrus', 95.00, 90.0, 'https://images.unsplash.com/photo-1582979512210-99b6a53386f9?auto=format&fit=crop&w=600&q=80', 'Nagpur, Maharashtra', 'Geographically Indicated (GI) tagged Nagpur oranges. Characterized by easy-to-peel skin, succulent tender vesicles, and an invigorating balance of tart citrus and sweet juice.', 'Calories: 47 kcal | Vitamin C: 88% RDA | Folate: 8% RDA | Potassium: 181 mg | Calcium: 40 mg', 'Powerful cellular defense against cold, aids collagen production for youthful skin, stimulates hydration.'),
  (4, 'Robusta Cavendish Banana', 'Tropical', 45.00, 120.0, 'https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?auto=format&fit=crop&w=600&q=80', 'Jalgaon, Maharashtra', 'Naturally ripened premium grade Cavendish bananas. Smooth, velvety flesh with wholesome carbohydrates and essential electrolytes. Perfect everyday energy fruit.', 'Calories: 89 kcal | Potassium: 358 mg | Vitamin B6: 20% RDA | Magnesium: 27 mg | Fiber: 2.6 g', 'Instant stamina release, supports healthy blood pressure levels, soothes stomach acidity.'),
  (5, 'Kashmiri Red Cherry', 'Stone Fruits', 320.00, 35.0, 'https://images.unsplash.com/photo-1528825871115-3581a5387919?auto=format&fit=crop&w=600&q=80', 'Shopian, Kashmir Valley', 'Rare burgundy-red Kashmiri cherries harvested from cold mountain slopes. Sweet, firm, and succulent with intense aromatic flavor profile.', 'Calories: 50 kcal | Anthocyanins: High | Melatonin: Natural source | Vitamin C: 16% RDA', 'Reduces joint soreness and inflammation, aids restful natural sleep patterns, protects brain cells.'),
  (6, 'Thompson Seedless Green Grapes', 'Berries', 110.00, 75.0, 'https://images.unsplash.com/photo-1537640538966-79f369143f8f?auto=format&fit=crop&w=600&q=80', 'Nashik Valley, Maharashtra', 'Crisp, oval amber-green table grapes with delightful crunch and zero seeds. Cultivated in India''s premier wine-and-grape capital Nashik.', 'Calories: 69 kcal | Resveratrol: Present | Vitamin K: 18% RDA | Vitamin B1: 5% RDA', 'Optimizes vascular blood flow, combats oxidative cellular stress, provides clean natural hydration.'),
  (7, 'Sharad Seedless Black Grapes', 'Berries', 130.00, 60.0, 'https://images.unsplash.com/photo-1596363505729-4190a9506133?auto=format&fit=crop&w=600&q=80', 'Nashik, Maharashtra', 'Deep midnight-purple seedless grapes packed with rich dark pigments and intense honeyed sweetness. Crisp bite and velvety juice.', 'Calories: 71 kcal | Anthocyanins: Ultra Rich | Iron: 0.36 mg | Fiber: 1.4 g', 'Maintains cardiovascular health, fortifies capillary strength, supports sharp vision.'),
  (8, 'Mahabaleshwar Fresh Strawberry', 'Berries', 260.00, 40.0, 'https://images.unsplash.com/photo-1464965911861-746a04b4bca6?auto=format&fit=crop&w=600&q=80', 'Mahabaleshwar, Maharashtra', 'Farm-plucked bright crimson conical strawberries with sweet fragrant aroma and soft succulent bite. Grown in cool misty western ghat slopes.', 'Calories: 32 kcal | Vitamin C: 98% RDA | Manganese: 20% RDA | Folate: 6% RDA', 'Low glycemic index superfood, heart tonic, anti-inflammatory antioxidants.'),
  (9, 'Golden Sweet Pineapple (Queen)', 'Tropical', 85.00, 55.0, 'https://images.unsplash.com/photo-1550258987-190a2d41a8ba?auto=format&fit=crop&w=600&q=80', 'Siliguri, West Bengal', 'Sun-matured Queen pineapples boasting deep yellow fragrant flesh, low acid bite, and pleasant tropical sweetness.', 'Calories: 50 kcal | Bromelain Enzyme: Active | Vitamin C: 79% RDA | Manganese: 44% RDA', 'Contains natural enzyme bromelain which digests complex proteins and clears sinus inflammation.'),
  (10, 'Taiwan Red Lady Papaya', 'Tropical', 55.00, 70.0, 'https://images.unsplash.com/photo-1517282009859-f000ec3b26fe?auto=format&fit=crop&w=600&q=80', 'Anantapur, Andhra Pradesh', 'Lush coral-red flesh with silky buttery texture and musky sweet flavor. Rich in gentle natural papain digestive enzymes.', 'Calories: 43 kcal | Vitamin A: 19% RDA | Vitamin C: 70% RDA | Papain: Active | Fiber: 1.7 g', 'Aids digestive comfort, relieves bloating, enhances ocular health and skin revitalization.'),
  (11, 'Kiran Crimson Watermelon', 'Melons', 35.00, 150.0, 'https://images.unsplash.com/photo-1587049352846-4a222e784d38?auto=format&fit=crop&w=600&q=80', 'Kolar, Karnataka', 'Extra-crisp, deep crimson flesh bursting with ultra-refreshing sweet juice and over 92% pure hydration. Harvested fresh from Karnataka plains.', 'Calories: 30 kcal | Lycopene: 4.5 mg | Citrulline: High | Vitamin A: 11% RDA | Water: 92%', 'Electrolyte hydration, relieves post-workout muscle fatigue through citrulline, sun defense.'),
  (12, 'Ruby Red Pomegranate (Bhagwa)', 'Exotic', 190.00, 50.0, 'https://images.unsplash.com/photo-1541344999736-83eca872f242?auto=format&fit=crop&w=600&q=80', 'Solapur, Maharashtra', 'Prized Bhagwa variety loaded with dark ruby, soft-seeded arils dripping with sweet ruby nectar. Celebrated worldwide for medicinal purity.', 'Calories: 83 kcal | Punicalagins: Concentrated | Fiber: 4.0 g | Vitamin K: 21% RDA', 'Strengthens arterial elasticity, helps regulate blood pressure, supreme anti-aging defense.'),
  (13, 'New Zealand Zespri Green Kiwi', 'Exotic', 280.00, 45.0, 'https://images.unsplash.com/photo-1585059895524-72359e06133a?auto=format&fit=crop&w=600&q=80', 'Bay of Plenty, New Zealand', 'Premium Zespri green kiwifruit with emerald green flesh, unique edible black seeds, and a zesty sweet-tart profile.', 'Calories: 61 kcal | Actinidin: Active | Vitamin C: 155% RDA | Potassium: 312 mg | Fiber: 3.0 g', 'Doubles the Vitamin C of oranges, eases protein digestion, fosters respiratory vitality.'),
  (14, 'Allahabad Safeda Guava', 'Tropical', 75.00, 65.0, 'https://images.unsplash.com/photo-1536511135899-7360098df677?auto=format&fit=crop&w=600&q=80', 'Prayagraj, Uttar Pradesh', 'Classic creamy Allahabad Safeda guavas with pale yellow rind, aromatic white pulp, and mild sweet flavour. Soft tender seeds.', 'Calories: 68 kcal | Vitamin C: 380% RDA | Dietary Fiber: 5.4 g | Potassium: 417 mg', 'Immunity juggernaut with nearly 4x Vitamin C of citrus, maintains steady glucose levels.'),
  (15, 'Pink Pitaya Dragon Fruit', 'Exotic', 220.00, 30.0, 'https://images.unsplash.com/photo-1527325678964-54921661f888?auto=format&fit=crop&w=600&q=80', 'Baramati, Maharashtra', 'Exotic magenta-skinned dragon fruit filled with brilliant fuchsia flesh and poppy-seed crunches. Lightly sweet with floral undertones.', 'Calories: 57 kcal | Betalain Pigments: High | Prebiotics: Rich | Iron: 10% RDA', 'Prebiotic fiber feeds beneficial probiotic bacteria, assists iron absorption and hemoglobin synthesis.'),
  (16, 'Kashmiri Babgousha Pear', 'Tree Fruits', 140.00, 50.0, 'https://images.unsplash.com/photo-1615484477778-ca3b77940c25?auto=format&fit=crop&w=600&q=80', 'Baramulla, Kashmir', 'Tender, bell-shaped Kashmiri Babgousha pears. Pale green skin with delicate melting flesh that dissolves into aromatic sweet juice.', 'Calories: 57 kcal | Soluble Pectin: 3.1 g | Copper: 16% RDA | Vitamin K: 5% RDA', 'Gentle on sensitive stomachs, promotes fullness and healthy weight management.'),
  (17, 'Hass Avocado (Grade A)', 'Exotic', 340.00, 25.0, 'https://images.unsplash.com/photo-1523049673857-eb18f1d7b578?auto=format&fit=crop&w=600&q=80', 'Kodaikanal Hills, Tamil Nadu', 'Silky, buttery Hass avocados with pebbled dark skin and rich nutty-green flesh. Grown in the pristine mist of Kodaikanal.', 'Calories: 160 kcal | Oleic Monounsaturated Fats: 10 g | Potassium: 485 mg | Fiber: 6.7 g', 'Boosts brain cognition, supports glowing hair and skin, maximizes absorption of nutrients.'),
  (18, 'Golden Honey Muskmelon', 'Melons', 48.00, 85.0, 'https://images.unsplash.com/photo-1598170845058-32b9d6a5da37?auto=format&fit=crop&w=600&q=80', 'Dindigul, Tamil Nadu', 'Netted skin with luscious deep apricot-orange flesh that exudes intense honey-floral aroma. Refreshing and cooling.', 'Calories: 34 kcal | Beta-Carotene: Rich | Vitamin A: 68% RDA | Potassium: 267 mg', 'Soothes heated internal body temperature, promotes eye acuity, gentle natural diuretic.')
ON DUPLICATE KEY UPDATE `name` = VALUES(`name`);

-- Demo Customer Order
INSERT INTO `FS_ORDERS` (`id`, `user_id`, `customer_name`, `customer_phone`, `delivery_address`, `total_amount`, `payment_method`, `status`)
VALUES
  (1, 2, 'Priya Sharma', '+91 98765 43210', 'Flat 402, Green Valley Apartments, Indiranagar, Bengaluru', 780.00, 'UPI (Google Pay)', 'Out for Delivery')
ON DUPLICATE KEY UPDATE `total_amount` = VALUES(`total_amount`);

INSERT INTO `FS_ORDER_ITEMS` (`order_id`, `fruit_id`, `fruit_name`, `weight_kg`, `price_per_kg`, `item_total`)
VALUES
  (1, 1, 'Alphonso Mango (Ratnagiri)', 2.0, 240.00, 480.00),
  (1, 2, 'Royal Gala Apple (Himachal)', 1.5, 160.00, 240.00),
  (1, 4, 'Robusta Cavendish Banana', 1.0, 45.00, 45.00);

-- Done!
