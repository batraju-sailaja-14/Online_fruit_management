# Online Fruit Shop Management System (Java Servlet & MySQL / Oracle DB)

An enterprise-grade Full Stack Java Web Application developed using **Java Servlets**, **JSP**, **Apache Tomcat 9**, and **MySQL Database** (with Oracle 21c XE support).

---

## 🌟 Key Features & Requirements Addressed

### 1. 🍎 Exact Fruit Names & Authentic Varieties
All fruits in the catalog feature real, verified botanical & trade varieties with Geographical Indication (GI) origins:
- **Alphonso Mango (Ratnagiri)** – Coastal Maharashtra
- **Royal Gala Apple (Himachal)** – Shimla Valley
- **Nagpur Mandarin Orange** – Nagpur, Maharashtra
- **Robusta Cavendish Banana** – Jalgaon, Maharashtra
- **Kashmiri Red Cherry** – Shopian, Kashmir Valley
- **Thompson Seedless Green Grapes** – Nashik Valley
- **Sharad Seedless Black Grapes** – Nashik, Maharashtra
- **Mahabaleshwar Fresh Strawberry** – Western Ghats
- **Golden Sweet Pineapple (Queen)** – Siliguri, West Bengal
- **Taiwan Red Lady Papaya** – Andhra Pradesh
- **Kiran Crimson Watermelon** – Kolar, Karnataka
- **Ruby Red Pomegranate (Bhagwa)** – Solapur, Maharashtra
- **New Zealand Zespri Green Kiwi** – Bay of Plenty
- **Allahabad Safeda Guava** – Prayagraj, UP
- **Pink Pitaya Dragon Fruit** – Baramati, Maharashtra
- **Kashmiri Babgousha Pear** – Baramulla, Kashmir
- **Hass Avocado (Grade A)** – Kodaikanal Hills
- **Golden Honey Muskmelon** – Dindigul, Tamil Nadu

### 2. ⚖️ Pricing & Stock Strictly in Kilograms (KG)
- Every price is clearly designated **per kg** (e.g., `₹240.00 / kg`, `₹160.00 / kg`).
- Customers can choose exact quantities in kilograms (e.g., `0.5 kg`, `1.0 kg`, `1.5 kg`, `2.0 kg`, `5.0 kg`).
- Cart totals and checkout bills accurately calculate `weight (kg) × price_per_kg`.
- Stock is monitored and decremented in kilograms in the Oracle database.

### 3. 🔍 High-Performance Instant Search Bar & Filtering
- Real-time debounced search by fruit name, variety, origin, or keyword.
- Category filter pills: *All Fruits, Tropical, Citrus, Berries, Tree Fruits, Melons, Exotic Superfoods*.
- Sort dropdown: *Price (Low to High), Price (High to Low), Name (A-Z), Highest Stock Available*.
- Instant search clear button (✕) and dynamic search counter.

### 4. 🧪 Complete Fruit Access & Specifications ("Exacces")
Clicking **"Inspect Fruit Access & Specs"** on any fruit opens a dedicated modal with:
- High-definition fruit imagery and farm origin tags
- Exact botanical & common variety details
- Comprehensive **Nutritional Facts per 100g** (Calories, Vitamin C % RDA, Dietary Fiber, Potassium, etc.)
- **Health & Wellness Benefits** (immunity, cardiovascular, digestive enzymes)
- Farm origin & harvest freshness guarantee
- Quick kilogram presets (`0.5 kg`, `1 kg`, `2 kg`, `3 kg`, `5 kg`) with one-click Add to Cart.

### 5. 🛒 Smart Shopping Cart & Order Placement
- Add items with custom weight in kg.
- Cart drawer with live weight steppers (`+ 0.5 kg / - 0.5 kg`) and remove actions.
- Coupon code support:
  * `FRUITFRESH` → 10% instant discount
  * `HEALTHY20` → 20% discount
- Automatic Free Doorstep Delivery on orders above ₹499.
- Checkout form with customer recipient details and payment modes (Cash on Delivery, UPI, Cards, Net Banking).
- **Automatic Stock Deduction**: Confirmed orders automatically deduct ordered kilograms from the Oracle database.
- Printable Order Confirmation Receipt with unique Order ID and line item breakdown.
- Customer Order History modal with live dispatch tracking status.

### 6. 🛡️ Admin Management Dashboard (`admin.jsp`)
- **KPI Metrics Cards**: Total Fruits, Total Stock (kg), Total Sales Revenue (₹), Customer Orders count.
- **Low Stock Alert Banner**: Automatically flags any fruit with `< 15 kg` remaining with a 1-click **+ Restock** action.
- **Fruit Inventory Management (CRUD)**:
  * **Add Fruit**: Add new fruit varieties with price/kg, stock (kg), image, origin, nutrition, and benefits.
  * **Edit Fruit**: Update price per kg, stock, or descriptions.
  * **Restock Fruit**: Add kilograms to existing stock.
  * **Delete Fruit**: Remove fruits from store catalog.
- **Order Dispatch Management**: View all customer orders and update status (*Order Placed → Confirmed → Packed → Out for Delivery → Delivered → Cancelled*).
- **Fruit Customer Purchases & Sales Analytics (New)**:
  * Clicking on any fruit row, title, or the **👥 Buyers** button displays an itemized breakdown of all customers who purchased that fruit.
  * Displays customer names, phone numbers, delivery addresses, purchase timestamps, quantities ordered in kilograms (`kg`), rates per kg, line total bills, and order fulfillment status.
  * Displays aggregated KPIs for that specific fruit: **Total Quantity Sold (kg)**, **Total Revenue (₹)**, **Total Orders count**, and **Unique Buyers count**.
  * Stock decrements automatically upon order placement and increments upon admin restock. All statistics update in real-time.

### 7. 🔒 Customer Self-Service Password Recovery ("Forgot Password")
- **Dual Accessibility**: Available both on the dedicated Unified Sign In page (`login.jsp`) and within the storefront customer sign-in modal (`index.jsp`).
- **Interactive Account Verification**: Real-time AJAX verification validates the customer username or registered email on blur and dynamically displays the verified customer name.
- **Identity Security**: Supports optional verification matching the registered phone number or email address on file.
- **Role Isolation**: Password resets are strictly scoped to Customer accounts; administrative accounts cannot be altered from customer recovery.
- **Auto-Fill & Smooth Transition**: Upon successful reset, the system automatically transitions back to Customer Sign In with the updated credentials ready to submit.

### 8. 🛡️ Role-Based Access Control (RBAC): Admin vs. Store Staff Roles
The system provides strict **Role-Based Access Control (RBAC)** across the backend Java servlets and front-end interface, isolating administrative privileges from floor staff operations:

| Feature / Capability | Store Administrator (`ADMIN`) | Warehouse / Store Staff (`STAFF`) |
|---|:---:|:---:|
| **Login Context** | Administrator Portal | Staff Operations & Dispatch |
| **Sales Financials & Revenue KPIs** | ✅ Full Access (`₹6,206.00`) | 🔒 Masked (`Confidential - Admin Only`) |
| **Inspect Customer Buyers per Fruit** | ✅ Full Access with Billing Totals | ✅ Operational Access (Names, Phones, Weights in kg for packing) |
| **Restock Fruit Crates (`+ Restock`)** | ✅ Unlimited KG Restocking | ✅ Operational KG Restocking |
| **Dispatch Order Status Updates** | ✅ Full Tracking Control | ✅ Full Tracking Control (*Packed, Out for Delivery, Delivered*) |
| **Add New Fruit Varieties** | ✅ Full Form & Image Creation | 🔒 Restricted & Button Disabled |
| **Edit Fruit Details & Rates/KG** | ✅ Full Rate Modification | 🔒 Restricted & Button Disabled |
| **Delete Fruit Varieties from Catalog** | ✅ Permanent Deletion Allowed | 🔒 Restricted & Button Disabled |

---

## 🏛️ MVC Architecture & Tech Stack

```
com.fruitshop
├── model/
│   ├── Fruit.java          (Fruit entity with kg pricing and nutrition)
│   ├── User.java           (Customer, Staff & Admin user model with canManageCatalog, canViewFinancials)
│   ├── CartItem.java       (Line item with weight in kg)
│   ├── Cart.java           (Session cart with bill calculations)
│   ├── Order.java          (Order entity with tracking status)
│   └── OrderItem.java     (Order line items with kg weight)
├── dao/
│   ├── DBConnection.java   (Oracle 21c XE JDBC connection & schema auto-initializer)
│   ├── FruitDAO.java       (Fruit CRUD, search, and stock operations)
│   ├── UserDAO.java        (Authentication, Registration & Password Recovery)
│   └── OrderDAO.java       (Order creation, stock reduction, status updates)
└── servlet/
    ├── FruitServlet.java   (Handles /fruits, /api/fruits with RBAC guards)
    ├── CartServlet.java    (Handles /cart, /api/cart)
    ├── OrderServlet.java   (Handles /order, /api/order)
    ├── AuthServlet.java    (Handles /auth, login, register, password reset)
    └── AdminServlet.java   (Handles /admin-stats with role metadata & revenue masking)
```

### Database Schema & Configuration (MySQL / Oracle)
The application connects to **MySQL** by default via `db.properties` and auto-creates `fruitshop_db` and all tables:
- `FS_USERS`: Customer, Staff, and Admin accounts with `ROLE` column (`CUSTOMER`, `STAFF`, `ADMIN`).
- `FS_FRUITS`: 18+ pre-seeded fruits with exact names, price per kg, stock in kg, images, origins, nutrition facts, and health benefits.
- `FS_ORDERS`: Customer orders with address, phone, payment method, total, and status.
- `FS_ORDER_ITEMS`: Itemized breakdown of fruits with weight in kg and price per kg.

#### Database Settings (`src/db.properties`):
```properties
db.type=mysql
db.mysql.url=jdbc:mysql://localhost:3306/fruitshop_db?createDatabaseIfNotExist=true&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8
db.mysql.user=root
db.mysql.password=root
```
*Note: A standalone [fruitshop_mysql.sql](file:///c:/Users/Maha/OneDrive/Desktop/FSD%20Project/fruitshop_mysql.sql) file is also provided in the project root for 1-click import into MySQL Workbench or phpMyAdmin.*

---

## 🚀 How to Run the Application

### Option A: Using the Provided Batch Scripts (Quickest)
1. Double-click or run:
   ```cmd
   run_server.bat
   ```
   *This compiles all servlets, deploys to Apache Tomcat 9, launches the server, and opens your browser to `http://localhost:8081/OnlineFruitShop/` automatically!*

2. To stop the server at any time:
   ```cmd
   stop_server.bat
   ```

### Option B: Running in Eclipse IDE (For College / Lab Evaluation)
1. Open Eclipse IDE for Enterprise Java and Web Developers.
2. Go to **File -> Open Projects from File System...**
3. Click **Directory...** and select `C:\Users\Maha\OneDrive\Desktop\FSD Project`.
4. Click **Finish**.
5. Right-click on the project in Project Explorer -> **Run As -> Run on Server**.
6. Select your configured **Apache Tomcat v9.0 Server** and click **Finish**.

---

## 🔑 Default Login Credentials

| Role | Username | Password | Assigned Permissions & Duties |
|---|---|---|---|
| **Store Administrator** | `admin` | `admin123` | **Full Authority**: Add/Edit/Delete fruits, adjust pricing, view financial sales revenue, restock inventory, and dispatch orders. |
| **Warehouse / Store Staff** | `staff` | `staff123` | **Operations & Logistics**: Restock fruit shipments in kg, inspect buyer lists for packing, update order fulfillment statuses. *Confidential financials & catalog editing locked.* |
| **Customer** | `customer` | `customer123` | Pre-configured customer with saved Bengaluru delivery address. |
| **New Customer** | *Self-Register* | *Custom* | Use the "Register" tab on `login.jsp` or the storefront sign-in modal. |

*Tip: `login.jsp` features a single unified login form for all three roles (Admin, Staff, and Customer). Simply enter your credentials into the same form and the system automatically detects your role and redirects you to your appropriate dashboard! 1-Click quick demo auto-fill buttons are provided on the page for rapid testing.*

