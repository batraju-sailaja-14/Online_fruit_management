<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard | Online Fruit Shop Management System</title>
    <link rel="stylesheet" href="css/style.css">
    <link rel="stylesheet" href="css/admin.css">
    <link rel="icon" href="data:image/svg+xml,<svg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%220 0 100 100%22><text y=%22.9em%22 font-size=%2290%22>🛡️</text></svg>">
</head>
<body style="background: #f1f5f9;">

    <!-- ==========================================
         ADMIN HEADER
         ========================================== -->
    <header class="admin-header">
        <div style="display: flex; align-items: center; gap: 1rem;">
            <div id="adminPortalIcon" style="font-size: 1.8rem;">👑</div>
            <div>
                <h1 id="adminPortalTitle" style="font-family: 'Outfit', sans-serif; font-size: 1.25rem; font-weight: 800; line-height: 1.1;">Fruit Shop Administrator Master Portal</h1>
                <div id="adminPortalSubtitle" style="font-size: 0.76rem; color: #94a3b8;">Inventory, Order Dispatch &amp; Stock Management</div>
            </div>
        </div>

        <div class="admin-nav-links">
            <span style="font-size: 0.85rem; color: #cbd5e1;">Logged in as: <strong id="adminNameDisplay" style="color: #4ade80;">Administrator</strong> <span id="adminRoleBadge" style="margin-left: 0.35rem; font-size: 0.72rem; padding: 2px 7px; border-radius: 6px; font-weight: 700;"></span></span>
            <button onclick="openModal('roleMatrixModal')" class="nav-btn nav-btn-secondary" style="padding: 0.4rem 0.8rem; font-size: 0.78rem; font-weight: 700; background: #1e293b; color: #e2e8f0; border-color: #475569;">
                📋 Permissions Matrix
            </button>
            <a href="index.jsp" class="admin-nav-link" style="background: #334155; color: white;">
                🏪 Customer Storefront
            </a>
            <button onclick="logoutUser()" class="btn-action-sm btn-action-delete" style="padding: 0.5rem 1rem;">
                Sign Out
            </button>
        </div>
    </header>

    <!-- ==========================================
         MAIN ADMIN DASHBOARD
         ========================================== -->
    <main class="admin-container">

        <!-- RBAC Role & Permissions Notice Banner -->
        <div id="rolePermissionBanner" style="display: flex; align-items: center; justify-content: space-between; padding: 0.9rem 1.25rem; border-radius: 12px; margin-bottom: 1.5rem; background: #ffffff; border: 1.5px solid #e2e8f0; box-shadow: 0 2px 6px rgba(0,0,0,0.03); flex-wrap: wrap; gap: 0.75rem;">
            <div style="display: flex; align-items: center; gap: 0.85rem;">
                <span id="roleBadgeIcon" style="font-size: 1.8rem;">🛡️</span>
                <div>
                    <div style="font-size: 0.95rem; font-weight: 800; color: #0f172a; display: flex; align-items: center; gap: 0.5rem;">
                        <span id="roleTitle">Administrator Master Portal</span>
                        <span id="rolePill" style="background: #dcfce7; color: #15803d; font-size: 0.72rem; padding: 0.15rem 0.55rem; border-radius: 6px; font-weight: 800; letter-spacing: 0.5px;">ADMIN</span>
                    </div>
                    <div id="roleDesc" style="font-size: 0.8rem; color: #64748b; margin-top: 0.2rem; line-height: 1.4;">
                        Full privileges active: Fruit Catalog CRUD, pricing configuration, revenue metrics, inventory restocking &amp; order dispatch.
                    </div>
                </div>
            </div>
            <div style="display: flex; align-items: center; gap: 0.5rem; flex-wrap: wrap;">
                <div id="roleCapabilitiesPills" style="display: flex; gap: 0.4rem; flex-wrap: wrap;">
                    <!-- Injected via admin.js based on role -->
                </div>
                <button type="button" onclick="openModal('roleMatrixModal')" class="nav-btn nav-btn-secondary" style="font-size: 0.75rem; padding: 0.35rem 0.7rem; border-color: #cbd5e1; color: #334155; font-weight: 700;">
                    🔍 Compare Roles
                </button>
            </div>
        </div>

        <!-- KPI Summary Cards -->
        <div class="kpi-grid">
            <div class="kpi-card">
                <div class="kpi-icon kpi-green">🍎</div>
                <div class="kpi-info">
                    <h4>Fruits in Catalog</h4>
                    <div class="kpi-value" id="kpiFruitsCount">0</div>
                </div>
            </div>

            <div class="kpi-card">
                <div class="kpi-icon kpi-blue">⚖️</div>
                <div class="kpi-info">
                    <h4>Total Stock On Hand</h4>
                    <div class="kpi-value" id="kpiStockKg">0.0 kg</div>
                </div>
            </div>

            <div class="kpi-card">
                <div class="kpi-icon kpi-amber">💰</div>
                <div class="kpi-info">
                    <h4 id="revenueKpiTitle">Total Sales Revenue</h4>
                    <div class="kpi-value" id="kpiRevenue">₹0.00</div>
                </div>
            </div>

            <div class="kpi-card">
                <div class="kpi-icon kpi-purple">📦</div>
                <div class="kpi-info">
                    <h4>Customer Orders</h4>
                    <div class="kpi-value" id="kpiOrdersCount">0</div>
                </div>
            </div>
        </div>

        <!-- Low Stock Alert Banner -->
        <div class="low-stock-alert" id="lowStockBanner" style="display: none;">
            <div>
                <h3 style="font-size: 1.05rem; font-weight: 800; color: #9a3412; display: flex; align-items: center; gap: 0.5rem;">
                    ⚠️ Low Inventory Alert (&lt; 15 kg remaining)
                </h3>
                <div class="low-stock-items-row" id="lowStockChipsContainer">
                    <!-- Low stock items injected here -->
                </div>
            </div>
            <div style="font-size: 0.85rem; color: #9a3412; font-weight: 600;">
                Click <strong>+ Restock</strong> to add fruit kilograms immediately.
            </div>
        </div>

        <!-- ==========================================
             SECTION 1: FRUIT INVENTORY MANAGEMENT
             ========================================== -->
        <div class="admin-section-card">
            <div class="section-title-bar">
                <div>
                    <h2>Fruit Inventory & Per-KG Pricing</h2>
                    <p style="font-size: 0.84rem; color: #64748b; margin-top: 0.2rem;">Add, edit pricing per kg, update stock, or remove fruit varieties.</p>
                </div>
                <div style="display: flex; gap: 0.75rem;">
                    <input type="text" id="adminInventorySearch" placeholder="Filter fruits..." style="padding: 0.6rem 1rem; border: 1.5px solid #cbd5e1; border-radius: 8px; font-size: 0.86rem; width: 220px;">
                    <button class="nav-btn nav-btn-primary" onclick="openAddFruitModal()" id="adminAddFruitBtn">
                        + Add New Fruit
                    </button>
                </div>
            </div>

            <div style="background: #eff6ff; border: 1px solid #bfdbfe; border-radius: 8px; padding: 0.65rem 1rem; margin-bottom: 1rem; display: flex; align-items: center; gap: 0.5rem; font-size: 0.84rem; color: #1e40af;">
                <span>💡</span>
                <span><strong>Pro Tip:</strong> Click on any fruit row, title, or the <strong>👥 Buyers</strong> button to view the full list of customers who purchased that fruit, including purchase dates, quantities in kilograms, and order details!</span>
            </div>

            <div class="orders-table-wrapper">
                <table class="admin-table">
                    <thead>
                        <tr>
                            <th>Fruit Name &amp; Variety</th>
                            <th>Category</th>
                            <th>Price / KG</th>
                            <th>Current Stock</th>
                            <th>Total Sold</th>
                            <th>Actions &amp; Analytics</th>
                        </tr>
                    </thead>
                    <tbody id="adminInventoryTbody">
                        <!-- Loaded dynamically -->
                    </tbody>
                </table>
            </div>
        </div>

        <!-- ==========================================
             SECTION 2: CUSTOMER ORDERS MANAGEMENT
             ========================================== -->
        <div class="admin-section-card">
            <div class="section-title-bar">
                <div>
                    <h2>Customer Orders & Dispatch Status</h2>
                    <p style="font-size: 0.84rem; color: #64748b; margin-top: 0.2rem;">View incoming orders, check ordered kilogram weights, and update fulfillment status.</p>
                </div>
                <div>
                    <input type="text" id="adminOrderSearch" placeholder="Search customer or Order ID..." style="padding: 0.6rem 1rem; border: 1.5px solid #cbd5e1; border-radius: 8px; font-size: 0.86rem; width: 260px;">
                </div>
            </div>

            <div class="orders-table-wrapper">
                <table class="admin-table">
                    <thead>
                        <tr>
                            <th>Order ID</th>
                            <th>Customer & Address</th>
                            <th>Fruit Items (Weights in KG)</th>
                            <th>Total Amount & Payment</th>
                            <th>Date & Time</th>
                            <th>Fulfillment Status</th>
                        </tr>
                    </thead>
                    <tbody id="adminOrdersTbody">
                        <!-- Loaded dynamically -->
                    </tbody>
                </table>
            </div>
        </div>

    </main>

    <!-- ==========================================
         MODAL: ADD / EDIT FRUIT
         ========================================== -->
    <div class="modal-overlay" id="adminFruitModal">
        <div class="modal-card">
            <div class="modal-header">
                <h2 id="fruitModalTitle">Add New Fruit</h2>
                <button class="modal-close-btn" onclick="closeModal('adminFruitModal')">✕</button>
            </div>
            <div class="modal-body">
                <form onsubmit="handleFruitFormSubmit(event)">
                    <input type="hidden" id="fruitFormAction" value="add">
                    <input type="hidden" id="fruitFormId" value="">

                    <div style="display: grid; grid-template-columns: 1.2fr 0.8fr; gap: 1rem;">
                        <div class="form-group">
                            <label class="form-label" for="editFruitName">Exact Fruit Name *</label>
                            <input type="text" id="editFruitName" class="form-control" placeholder="e.g. Alphonso Mango (Ratnagiri)" required>
                        </div>

                        <div class="form-group">
                            <label class="form-label" for="editFruitCategory">Category *</label>
                            <select id="editFruitCategory" class="form-control" required>
                                <option value="Tropical">Tropical</option>
                                <option value="Citrus">Citrus</option>
                                <option value="Berries">Berries</option>
                                <option value="Tree Fruits">Tree Fruits</option>
                                <option value="Melons">Melons</option>
                                <option value="Exotic">Exotic</option>
                                <option value="Stone Fruits">Stone Fruits</option>
                            </select>
                        </div>
                    </div>

                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 1rem;">
                        <div class="form-group">
                            <label class="form-label" for="editFruitPrice">Price Per KG (₹) *</label>
                            <input type="number" step="0.5" id="editFruitPrice" class="form-control" placeholder="e.g. 180.00" required>
                        </div>

                        <div class="form-group">
                            <label class="form-label" for="editFruitStock">Stock in KG *</label>
                            <input type="number" step="0.5" id="editFruitStock" class="form-control" placeholder="e.g. 50.0" required>
                        </div>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="editFruitImg">Image URL</label>
                        <input type="url" id="editFruitImg" class="form-control" placeholder="https://images.unsplash.com/...">
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="editFruitOrigin">Farm Origin & GI Region</label>
                        <input type="text" id="editFruitOrigin" class="form-control" placeholder="e.g. Ratnagiri, Maharashtra">
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="editFruitDesc">Flavor Profile & Description</label>
                        <textarea id="editFruitDesc" class="form-control" rows="2" placeholder="Describe the sweetness, texture, and aroma"></textarea>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="editFruitNutrition">Nutrition Facts (Per 100g)</label>
                        <input type="text" id="editFruitNutrition" class="form-control" placeholder="e.g. Calories: 60 kcal | Vitamin C: 60% RDA | Potassium: 168 mg">
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="editFruitBenefits">Health & Wellness Benefits</label>
                        <input type="text" id="editFruitBenefits" class="form-control" placeholder="e.g. Powerful immunity booster, digestive enzymes, heart tonic">
                    </div>

                    <div style="display: flex; justify-content: flex-end; gap: 0.75rem; margin-top: 1.25rem;">
                        <button type="button" class="nav-btn nav-btn-secondary" onclick="closeModal('adminFruitModal')">Cancel</button>
                        <button type="submit" class="nav-btn nav-btn-primary">Save Fruit Details</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- ==========================================
         MODAL: FRUIT CUSTOMER PURCHASES & SALES ANALYTICS
         ========================================== -->
    <div class="modal-overlay" id="fruitPurchasesModal">
        <div class="modal-card modal-card-lg">
            <div class="modal-header">
                <div style="display: flex; align-items: center; gap: 0.85rem;">
                    <img id="buyerModalFruitImg" src="" alt="" style="width: 52px; height: 52px; border-radius: 10px; object-fit: cover; border: 1.5px solid #cbd5e1; box-shadow: 0 2px 4px rgba(0,0,0,0.06);">
                    <div>
                        <div style="display: flex; align-items: center; gap: 0.5rem; flex-wrap: wrap;">
                            <h2 id="buyerModalFruitName" style="margin: 0; font-size: 1.35rem; font-family: 'Outfit', sans-serif; font-weight: 800;">Fruit Name</h2>
                            <span id="buyerModalFruitCategory" class="badge-category" style="font-size: 0.75rem;">Category</span>
                        </div>
                        <div id="buyerModalFruitOrigin" style="font-size: 0.8rem; color: #64748b; margin-top: 2px;">GI Origin &amp; Harvest Region</div>
                    </div>
                </div>
                <button class="modal-close-btn" onclick="closeModal('fruitPurchasesModal')">✕</button>
            </div>

            <div class="modal-body">
                <!-- KPI Analytics Grid for this Fruit -->
                <div class="modal-analytics-grid">
                    <div class="modal-kpi-card">
                        <span class="modal-kpi-label">⚖️ Total Sold</span>
                        <span class="modal-kpi-val highlight-green" id="buyerModalTotalKg">0.0 kg</span>
                    </div>
                    <div class="modal-kpi-card">
                        <span class="modal-kpi-label">💰 Fruit Revenue</span>
                        <span class="modal-kpi-val highlight-blue" id="buyerModalTotalRev">₹0.00</span>
                    </div>
                    <div class="modal-kpi-card">
                        <span class="modal-kpi-label">📦 Customer Orders</span>
                        <span class="modal-kpi-val highlight-purple" id="buyerModalOrdersCount">0</span>
                    </div>
                    <div class="modal-kpi-card">
                        <span class="modal-kpi-label">👥 Unique Buyers</span>
                        <span class="modal-kpi-val highlight-orange" id="buyerModalCustomersCount">0</span>
                    </div>
                    <div class="modal-kpi-card">
                        <span class="modal-kpi-label">🏷️ Selling Rate</span>
                        <span class="modal-kpi-val" id="buyerModalPriceKg">₹0.00/kg</span>
                    </div>
                    <div class="modal-kpi-card">
                        <span class="modal-kpi-label">📊 Remaining Stock</span>
                        <span class="modal-kpi-val" id="buyerModalStockKg">0.0 kg</span>
                    </div>
                </div>

                <!-- Customer list title & filter bar -->
                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 0.85rem; flex-wrap: wrap; gap: 0.5rem;">
                    <div>
                        <h3 style="font-size: 1.05rem; font-weight: 800; color: #0f172a; margin: 0;">
                            Customer Purchase Breakdown
                        </h3>
                        <p style="font-size: 0.78rem; color: #64748b; margin: 2px 0 0;">Itemized list of customers who purchased this specific fruit.</p>
                    </div>
                    <input type="text" id="buyerModalSearch" placeholder="Search customer, phone or order #..." style="padding: 0.5rem 0.9rem; border: 1.5px solid #cbd5e1; border-radius: 8px; font-size: 0.84rem; width: 260px;" oninput="filterBuyerRecords(this.value)">
                </div>

                <!-- Purchases Table -->
                <div class="orders-table-wrapper" style="max-height: 380px; overflow-y: auto; border: 1px solid #e2e8f0; border-radius: 10px;">
                    <table class="purchases-table">
                        <thead>
                            <tr>
                                <th>Customer Details</th>
                                <th>Order ID</th>
                                <th>Quantity (KG)</th>
                                <th>Unit Price</th>
                                <th>Total Bill</th>
                                <th>Date &amp; Time</th>
                                <th>Fulfillment</th>
                            </tr>
                        </thead>
                        <tbody id="buyerModalTbody">
                            <!-- Injected dynamically -->
                        </tbody>
                    </table>
                </div>
            </div>

            <div style="padding: 1rem 1.75rem; background: #f8fafc; border-top: 1px solid #e2e8f0; display: flex; justify-content: space-between; align-items: center; border-radius: 0 0 16px 16px;">
                <span style="font-size: 0.8rem; color: #64748b;">
                    🔄 Quantities and totals update automatically with every confirmed checkout.
                </span>
                <button type="button" class="nav-btn nav-btn-secondary" onclick="closeModal('fruitPurchasesModal')">Close Window</button>
            </div>
        </div>
    </div>

    <!-- ==========================================
         MODAL: ROLE PERMISSIONS MATRIX (RBAC)
         ========================================== -->
    <div class="modal-overlay" id="roleMatrixModal">
        <div class="modal-card modal-card-lg" style="max-width: 860px;">
            <div class="modal-header" style="background: linear-gradient(135deg, #0f172a 0%, #1e293b 100%); color: white; padding: 1.25rem 1.75rem;">
                <div style="display: flex; align-items: center; gap: 0.85rem;">
                    <span style="font-size: 1.9rem;">⚖️</span>
                    <div>
                        <h2 style="font-size: 1.25rem; margin: 0; color: white; font-family: 'Outfit', sans-serif; font-weight: 800;">
                            Role Permissions &amp; Access Control Matrix
                        </h2>
                        <div style="font-size: 0.78rem; color: #94a3b8; margin-top: 3px;">
                            Strict security separation between Store Administrator, Floor Staff, and Customer storefront
                        </div>
                    </div>
                </div>
                <button class="modal-close-btn" onclick="closeModal('roleMatrixModal')" style="color: #94a3b8;">✕</button>
            </div>

            <div class="modal-body" style="padding: 1.5rem 1.75rem;">
                <!-- Current Session Role Alert -->
                <div id="roleMatrixCurrentAlert" style="background: #eff6ff; border: 1.5px solid #bfdbfe; border-radius: 10px; padding: 0.75rem 1.1rem; margin-bottom: 1.25rem; display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 0.5rem;">
                    <div style="display: flex; align-items: center; gap: 0.6rem;">
                        <span style="font-size: 1.2rem;">👤</span>
                        <span style="font-size: 0.86rem; color: #1e3a8a;">
                            Your current active session is: <strong id="matrixCurrentRoleText" style="color: #1d4ed8;">ADMIN</strong> (<span id="matrixCurrentUserName">admin</span>)
                        </span>
                    </div>
                    <span id="matrixCurrentRoleBadge" style="background: #dcfce7; color: #15803d; font-size: 0.74rem; font-weight: 800; padding: 3px 10px; border-radius: 999px;">
                        ACTIVE ROLE
                    </span>
                </div>

                <!-- Comparison Table -->
                <div style="overflow-x: auto; border: 1px solid #e2e8f0; border-radius: 12px;">
                    <table class="admin-table" style="margin: 0; font-size: 0.84rem;">
                        <thead>
                            <tr style="background: #f8fafc;">
                                <th style="width: 28%; font-weight: 800; color: #334155;">System Capability / Feature</th>
                                <th style="width: 24%; text-align: center; background: #f0fdf4; color: #166534; font-weight: 800;">
                                    👑 Store Administrator<br>
                                    <span style="font-size: 0.72rem; font-weight: 600; color: #15803d;">(admin / admin123)</span>
                                </th>
                                <th style="width: 24%; text-align: center; background: #f5f3ff; color: #5b21b6; font-weight: 800;">
                                    📦 Store Floor Staff<br>
                                    <span style="font-size: 0.72rem; font-weight: 600; color: #6d28d9;">(staff / staff123)</span>
                                </th>
                                <th style="width: 24%; text-align: center; background: #fefce8; color: #854d0e; font-weight: 800;">
                                    🛒 Retail Customer<br>
                                    <span style="font-size: 0.72rem; font-weight: 600; color: #a16207;">(customer / customer123)</span>
                                </th>
                            </tr>
                        </thead>
                        <tbody>
                            <tr>
                                <td><strong>Portal Interface</strong></td>
                                <td style="text-align: center; background: #f0fdf4; font-weight: 600; color: #15803d;">Administrator Master Portal</td>
                                <td style="text-align: center; background: #f5f3ff; font-weight: 600; color: #6d28d9;">Staff Operations &amp; Dispatch</td>
                                <td style="text-align: center; background: #fefce8; color: #854d0e;">Online Customer Storefront</td>
                            </tr>
                            <tr>
                                <td><strong>Fruit Catalog: Add New Fruit</strong></td>
                                <td style="text-align: center; background: #f0fdf4;"><span style="color: #16a34a; font-weight: 800;">✓ Allowed</span></td>
                                <td style="text-align: center; background: #f5f3ff;"><span style="color: #dc2626; font-weight: 700;">🔒 Denied (Admin Only)</span></td>
                                <td style="text-align: center; background: #fefce8;"><span style="color: #94a3b8;">✕ No Access</span></td>
                            </tr>
                            <tr>
                                <td><strong>Fruit Catalog: Edit Price &amp; Specs</strong></td>
                                <td style="text-align: center; background: #f0fdf4;"><span style="color: #16a34a; font-weight: 800;">✓ Allowed</span></td>
                                <td style="text-align: center; background: #f5f3ff;"><span style="color: #dc2626; font-weight: 700;">🔒 Denied (Admin Only)</span></td>
                                <td style="text-align: center; background: #fefce8;"><span style="color: #94a3b8;">✕ No Access</span></td>
                            </tr>
                            <tr>
                                <td><strong>Fruit Catalog: Delete Fruit</strong></td>
                                <td style="text-align: center; background: #f0fdf4;"><span style="color: #16a34a; font-weight: 800;">✓ Allowed</span></td>
                                <td style="text-align: center; background: #f5f3ff;"><span style="color: #dc2626; font-weight: 700;">🔒 Denied (Admin Only)</span></td>
                                <td style="text-align: center; background: #fefce8;"><span style="color: #94a3b8;">✕ No Access</span></td>
                            </tr>
                            <tr>
                                <td><strong>Gross Sales Revenue KPIs</strong></td>
                                <td style="text-align: center; background: #f0fdf4;"><span style="color: #16a34a; font-weight: 800;">✓ Visible (₹ Metrics)</span></td>
                                <td style="text-align: center; background: #f5f3ff;"><span style="color: #dc2626; font-weight: 700;">🔒 Masked (Confidential)</span></td>
                                <td style="text-align: center; background: #fefce8;"><span style="color: #94a3b8;">✕ No Access</span></td>
                            </tr>
                            <tr>
                                <td><strong>Restock Crates in KG</strong></td>
                                <td style="text-align: center; background: #f0fdf4;"><span style="color: #16a34a; font-weight: 800;">✓ Allowed</span></td>
                                <td style="text-align: center; background: #f5f3ff;"><span style="color: #16a34a; font-weight: 800;">✓ Allowed (Primary Duty)</span></td>
                                <td style="text-align: center; background: #fefce8;"><span style="color: #94a3b8;">✕ No Access</span></td>
                            </tr>
                            <tr>
                                <td><strong>Customer Orders: Dispatch Updates</strong></td>
                                <td style="text-align: center; background: #f0fdf4;"><span style="color: #16a34a; font-weight: 800;">✓ Allowed</span></td>
                                <td style="text-align: center; background: #f5f3ff;"><span style="color: #16a34a; font-weight: 800;">✓ Allowed (Primary Duty)</span></td>
                                <td style="text-align: center; background: #fefce8;"><span style="color: #2563eb; font-weight: 600;">Track Own Orders Only</span></td>
                            </tr>
                            <tr>
                                <td><strong>Buyer Packing Lists Inspection</strong></td>
                                <td style="text-align: center; background: #f0fdf4;"><span style="color: #16a34a; font-weight: 800;">✓ Full Details &amp; Revenue</span></td>
                                <td style="text-align: center; background: #f5f3ff;"><span style="color: #16a34a; font-weight: 800;">✓ Names, Weights &amp; Addresses</span></td>
                                <td style="text-align: center; background: #fefce8;"><span style="color: #94a3b8;">✕ No Access</span></td>
                            </tr>
                            <tr>
                                <td><strong>Shopping Cart &amp; Coupons</strong></td>
                                <td style="text-align: center; background: #f0fdf4;"><span style="color: #64748b;">(Via Storefront)</span></td>
                                <td style="text-align: center; background: #f5f3ff;"><span style="color: #64748b;">(Via Storefront)</span></td>
                                <td style="text-align: center; background: #fefce8;"><span style="color: #16a34a; font-weight: 800;">✓ Full Shopping Experience</span></td>
                            </tr>
                        </tbody>
                    </table>
                </div>

                <div style="margin-top: 1.25rem; background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 10px; padding: 0.9rem 1.1rem; font-size: 0.8rem; color: #475569; line-height: 1.5;">
                    <strong style="color: #0f172a;">🔐 Security Policy Summary:</strong>
                    All three roles authenticate through the <strong>single universal login page</strong> (`login.jsp`). The system automatically validates cryptographic credentials against Oracle DB `FS_USERS`, resolves role permissions via Java backend session policies, and restricts all API requests at the servlet layer.
                </div>
            </div>

            <div style="padding: 1rem 1.75rem; background: #f8fafc; border-top: 1px solid #e2e8f0; display: flex; justify-content: flex-end; border-radius: 0 0 16px 16px;">
                <button type="button" class="nav-btn nav-btn-primary" onclick="closeModal('roleMatrixModal')">Done</button>
            </div>
        </div>
    </div>

    <!-- ==========================================
         MODAL: ADMIN LOGIN GATE (If not authenticated)
         ========================================== -->
    <div class="modal-overlay" id="adminAuthModal">
        <div class="modal-card" style="max-width: 440px;">
            <div class="modal-header" style="background: #0f172a; color: white;">
                <div style="display: flex; align-items: center; gap: 0.6rem;">
                    <span style="font-size: 1.5rem;">🛡️</span>
                    <div>
                        <h2 style="font-size: 1.15rem; margin: 0; color: white;">Admin Portal Authentication</h2>
                        <div style="font-size: 0.74rem; color: #94a3b8;">Restricted Administrator Access</div>
                    </div>
                </div>
            </div>
            <div class="modal-body" style="padding: 1.5rem;">
                <div id="adminLoginAlert" style="display: none; background: #fee2e2; border: 1px solid #fca5a5; color: #b91c1c; padding: 0.65rem 0.9rem; border-radius: 8px; font-size: 0.84rem; margin-bottom: 1rem;"></div>

                <form onsubmit="handleAdminLoginSubmit(event)">
                    <div class="form-group">
                        <label class="form-label" for="adminLoginUsername">Admin Username</label>
                        <input type="text" id="adminLoginUsername" class="form-control" value="admin" required autofocus>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="adminLoginPassword">Admin Password</label>
                        <input type="password" id="adminLoginPassword" class="form-control" value="admin123" required>
                    </div>

                    <button type="submit" class="nav-btn nav-btn-primary" style="width: 100%; justify-content: center; padding: 0.75rem; font-size: 0.95rem; margin-top: 0.5rem;">
                        Sign In to Admin Dashboard
                    </button>
                </form>

                <div style="margin-top: 1.25rem; padding-top: 1rem; border-top: 1px solid #e2e8f0; display: flex; justify-content: space-between; align-items: center; gap: 0.5rem; flex-wrap: wrap;">
                    <button type="button" onclick="fillAdminDemoCreds()" style="background: none; border: none; color: #2563eb; font-size: 0.8rem; font-weight: 700; cursor: pointer; text-decoration: underline;">
                        ⚡ Fill Demo: admin / admin123
                    </button>
                    <a href="login.jsp" style="font-size: 0.8rem; color: #16a34a; text-decoration: underline; font-weight: 700;">
                        Unified Sign In Page →
                    </a>
                </div>
            </div>
        </div>
    </div>

    <!-- Scripts -->
    <script src="js/admin.js"></script>
</body>
</html>
