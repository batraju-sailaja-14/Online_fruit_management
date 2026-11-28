<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>FreshHarvest | Online Fruit Shop Management System</title>
    <meta name="description" content="Browse and buy farm-fresh organic fruits online. Exact fruit varieties, transparent pricing strictly in kilograms (per kg), live inventory, and fast doorstep delivery.">
    
    <!-- Design System & Styles -->
    <link rel="stylesheet" href="css/style.css">
    <link rel="icon" href="data:image/svg+xml,<svg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%220 0 100 100%22><text y=%22.9em%22 font-size=%2290%22>🍎</text></svg>">
</head>
<body>

    <!-- ==========================================
         TOP NAVIGATION BAR
         ========================================== -->
    <header class="navbar">
        <div class="nav-brand" onclick="resetSearchAndFilter()">
            <div class="brand-icon">🍓</div>
            <div class="brand-text">
                <h1>FreshHarvest</h1>
                <div class="brand-tagline">Online Fruit Shop System</div>
            </div>
        </div>

        <div class="nav-actions">
            <!-- Customer Orders Link -->
            <button class="nav-btn nav-btn-secondary" onclick="openOrdersHistoryModal()" id="navOrdersBtn">
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M6 2L3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4z"/><line x1="3" y1="6" x2="21" y2="6"/><path d="M16 10a4 4 0 0 1-8 0"/></svg>
                My Orders
            </button>

            <!-- Admin Portal Link (Separate Interface) -->
            <a href="admin.jsp" class="nav-btn nav-btn-secondary" id="navAdminLink" style="background: #fef3c7; color: #92400e; border-color: #fde68a; font-weight: 700;">
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M12 20h9"/><path d="M16.5 3.5a2.121 2.121 0 0 1 3 3L7 19l-4 1 1-4L16.5 3.5z"/></svg>
                Admin Dashboard
            </a>

            <!-- Auth Sign In / User -->
            <button class="nav-btn nav-btn-secondary" id="navUserBtn" onclick="openAuthModal()">
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4"/><polyline points="10 17 15 12 10 7"/><line x1="15" y1="12" x2="3" y2="12"/></svg>
                Sign In
            </button>

            <!-- Floating Cart Button -->
            <button class="nav-cart-btn" onclick="openCartModal()" id="navCartBtn" aria-label="Open Shopping Cart">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><circle cx="9" cy="21" r="1"/><circle cx="20" cy="21" r="1"/><path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"/></svg>
                <span>Cart</span>
                <span class="cart-badge" id="navCartBadge">0</span>
            </button>
        </div>
    </header>

    <!-- ==========================================
         HERO SECTION
         ========================================== -->
    <section class="hero-section">
        <div class="hero-container">
            <div>
                <div class="hero-badge">
                    <span>🌱 100% Farm Fresh & Organic Harvest</span>
                </div>
                <h1 class="hero-title">Nature's Purest Fruits, <br><span>Priced Strictly in KGs</span></h1>
                <p class="hero-subtitle">
                    Discover exact farm varieties like Ratnagiri Alphonso Mangoes, Himachal Royal Gala Apples, and Kashmir Red Cherries. Every single fruit is inspected, transparently priced per kilogram, and delivered fresh to your doorstep.
                </p>
                <div class="hero-highlights">
                    <div class="hero-highlight-item">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3"><polyline points="20 6 9 17 4 12"/></svg>
                        Exact Fruit Varieties & GI Tags
                    </div>
                    <div class="hero-highlight-item">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3"><polyline points="20 6 9 17 4 12"/></svg>
                        Kilogram (kg) Weight Flexibility
                    </div>
                    <div class="hero-highlight-item">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3"><polyline points="20 6 9 17 4 12"/></svg>
                        Full Nutrition & Benefits Access
                    </div>
                </div>
            </div>

            <div class="hero-card">
                <h3>⚡ Today's Special Offers</h3>
                <ul class="hero-features-list">
                    <li>
                        <span>🥭</span>
                        <div><strong>Free Delivery</strong> on all fruit orders above ₹499</div>
                    </li>
                    <li>
                        <span>🏷️</span>
                        <div>Use coupon <strong>FRUITFRESH</strong> for 10% instant discount</div>
                    </li>
                    <li>
                        <span>⚖️</span>
                        <div>Custom Weight Selection: Choose from 0.5 kg to bulk crates</div>
                    </li>
                    <li>
                        <span>🛡️</span>
                        <div>Farm Quality Guarantee with zero preservatives or wax coating</div>
                    </li>
                </ul>
            </div>
        </div>
    </section>

    <!-- ==========================================
         MAIN CATALOG SECTION
         ========================================== -->
    <main class="main-container">
        <!-- Search, Filter & Controls Card -->
        <div class="catalog-header-card">
            <div class="controls-row">
                <!-- Search Bar -->
                <div class="search-wrapper">
                    <span class="search-icon">🔍</span>
                    <input type="text" id="fruitSearchInput" class="search-input" placeholder="Search exact fruit name, origin, or variety (e.g. Alphonso, Kiwi, Apple)..." autocomplete="off">
                    <button id="searchClearBtn" class="search-clear-btn" title="Clear Search">✕</button>
                </div>

                <!-- Sort Filter -->
                <div class="sort-wrapper">
                    <label for="fruitSortSelect" style="font-size: 0.84rem; font-weight: 700; color: #64748b;">Sort By:</label>
                    <select id="fruitSortSelect" class="sort-select">
                        <option value="default">Default Catalog</option>
                        <option value="price_asc">Price: Low to High</option>
                        <option value="price_desc">Price: High to Low</option>
                        <option value="name_asc">Name: A to Z</option>
                        <option value="stock_desc">Highest Stock Available</option>
                    </select>
                </div>
            </div>

            <!-- Category Pills -->
            <div class="category-pills">
                <button class="category-pill active" data-category="ALL">🍇 All Fruits</button>
                <button class="category-pill" data-category="Tropical">🥭 Tropical</button>
                <button class="category-pill" data-category="Citrus">🍊 Citrus</button>
                <button class="category-pill" data-category="Berries">🍓 Berries</button>
                <button class="category-pill" data-category="Tree Fruits">🍎 Tree Fruits</button>
                <button class="category-pill" data-category="Melons">🍉 Melons</button>
                <button class="category-pill" data-category="Exotic">🥝 Exotic Superfoods</button>
            </div>
        </div>

        <!-- Catalog Status Bar -->
        <div class="catalog-info-bar">
            <div class="catalog-count" id="catalogCountDisplay">
                Showing <span>...</span> farm-fresh fruits
            </div>
            <div style="font-size: 0.82rem; font-weight: 700; color: #15803d; display: flex; align-items: center; gap: 0.35rem;">
                <span style="display: inline-block; width: 8px; height: 8px; background: #22c55e; border-radius: 50%;"></span>
                Live Inventory Connected (Oracle DB)
            </div>
        </div>

        <!-- Fruits Grid -->
        <div class="fruits-grid" id="fruitsGrid">
            <!-- Rendered dynamically by app.js -->
        </div>
    </main>

    <!-- ==========================================
         MODAL 1: FULL FRUIT ACCESS & SPECS MODAL ("EXACCES")
         ========================================== -->
    <div class="modal-overlay" id="fruitDetailModal">
        <div class="modal-card">
            <div class="modal-header">
                <h2 id="modalFruitName">Fruit Specifications</h2>
                <button class="modal-close-btn" onclick="closeModal('fruitDetailModal')">✕</button>
            </div>
            <div class="modal-body">
                <div class="fruit-detail-hero">
                    <img src="" alt="Fruit Image" id="modalFruitImg" class="fruit-detail-img">
                    <div class="fruit-detail-info">
                        <span class="badge-category" id="modalFruitCategory">Category</span>
                        <div style="font-size: 0.84rem; color: #15803d; font-weight: 700; margin-top: 0.5rem;" id="modalFruitOrigin">Origin</div>
                        <div style="font-size: 1.6rem; font-weight: 800; color: #14532d; font-family: 'Outfit', sans-serif; margin-top: 0.25rem;" id="modalFruitPrice">₹0.00 / kg</div>
                        <div style="font-size: 0.85rem; font-weight: 700; color: #0284c7; margin-top: 0.25rem;" id="modalFruitStock">Stock: 0 kg</div>
                    </div>
                </div>

                <div class="form-group">
                    <label class="form-label">Botanical & Farm Overview</label>
                    <p style="font-size: 0.92rem; color: #334155; line-height: 1.6;" id="modalFruitDesc">Description</p>
                </div>

                <!-- Nutrition Box -->
                <div class="nutrition-card">
                    <h4>🧪 Nutritional Facts (Per 100g)</h4>
                    <div class="nutrition-text" id="modalFruitNutrition">Nutrition details</div>
                </div>

                <!-- Benefits Box -->
                <div class="benefits-card">
                    <h4>🌿 Health & Wellness Benefits</h4>
                    <div class="benefits-text" id="modalFruitBenefits">Health benefits</div>
                </div>

                <!-- Quick Weight Presets -->
                <div class="quick-weight-selector">
                    <div class="quick-weight-label">Select Quantity by Weight (KG):</div>
                    <div class="weight-presets-row">
                        <button class="preset-chip" data-weight="0.5" onclick="selectModalPresetWeight(0.5)">0.5 kg</button>
                        <button class="preset-chip active" data-weight="1.0" onclick="selectModalPresetWeight(1.0)">1.0 kg</button>
                        <button class="preset-chip" data-weight="2.0" onclick="selectModalPresetWeight(2.0)">2.0 kg</button>
                        <button class="preset-chip" data-weight="3.0" onclick="selectModalPresetWeight(3.0)">3.0 kg</button>
                        <button class="preset-chip" data-weight="5.0" onclick="selectModalPresetWeight(5.0)">5.0 kg (Family Crate)</button>
                    </div>
                </div>

                <button id="modalAddToCartBtn" class="btn-add-cart" style="width: 100%; padding: 0.85rem; font-size: 1rem; margin-top: 1rem;" onclick="addModalFruitToCart()">
                    Add to Cart
                </button>
            </div>
        </div>
    </div>

    <!-- ==========================================
         MODAL 2: SHOPPING CART DRAWER
         ========================================== -->
    <div class="modal-overlay" id="cartModal">
        <div class="modal-card">
            <div class="modal-header">
                <h2>🛒 Your Fresh Fruit Basket</h2>
                <button class="modal-close-btn" onclick="closeModal('cartModal')">✕</button>
            </div>
            <div class="modal-body">
                <div class="cart-items-list" id="cartItemsContainer">
                    <!-- Rendered dynamically -->
                </div>

                <div class="cart-bill-box" id="cartBillContainer" style="display: none;">
                    <!-- Coupon Input -->
                    <div class="coupon-section">
                        <input type="text" id="cartCouponInput" class="coupon-input" placeholder="Coupon (e.g. FRUITFRESH)">
                        <button class="coupon-btn" onclick="applyCartCoupon()">Apply</button>
                    </div>

                    <div class="bill-row">
                        <span>Total Fruit Weight:</span>
                        <strong id="billTotalWeight">0.0 kg</strong>
                    </div>
                    <div class="bill-row">
                        <span>Fruits Subtotal:</span>
                        <span id="billSubtotal">₹0.00</span>
                    </div>
                    <div class="bill-row" id="billDiscountRow" style="display: none; color: #15803d;">
                        <span>Coupon Discount:</span>
                        <span id="billDiscountAmount">-₹0.00</span>
                    </div>
                    <div class="bill-row">
                        <span>Doorstep Delivery Fee:</span>
                        <span id="billDeliveryFee">₹40.00</span>
                    </div>
                    <div class="bill-row grand-total">
                        <span>Grand Total Payable:</span>
                        <span id="billGrandTotal" style="color: #15803d;">₹0.00</span>
                    </div>
                </div>

                <button id="cartProceedCheckoutBtn" class="nav-btn nav-btn-primary" style="width: 100%; justify-content: center; padding: 0.9rem; font-size: 1.05rem; display: none;" onclick="proceedToCheckout()">
                    Proceed to Checkout →
                </button>
            </div>
        </div>
    </div>

    <!-- ==========================================
         MODAL 3: CHECKOUT & ADDRESS MODAL
         ========================================== -->
    <div class="modal-overlay" id="checkoutModal">
        <div class="modal-card">
            <div class="modal-header">
                <h2>📦 Delivery & Payment Details</h2>
                <button class="modal-close-btn" onclick="closeModal('checkoutModal')">✕</button>
            </div>
            <div class="modal-body">
                <div style="background: #f0fdf4; border: 1px solid #bbf7d0; border-radius: 12px; padding: 0.9rem 1.25rem; margin-bottom: 1.25rem; display: flex; justify-content: space-between; align-items: center;">
                    <div>
                        <div style="font-size: 0.78rem; font-weight: 700; color: #166534; text-transform: uppercase;">Total Order Weight</div>
                        <div style="font-size: 1.1rem; font-weight: 800; color: #14532d;" id="checkoutWeightDisplay">0.0 kg</div>
                    </div>
                    <div style="text-align: right;">
                        <div style="font-size: 0.78rem; font-weight: 700; color: #166534; text-transform: uppercase;">Final Payable Amount</div>
                        <div style="font-size: 1.35rem; font-weight: 800; color: #15803d;" id="checkoutFinalTotalDisplay">₹0.00</div>
                    </div>
                </div>

                <div class="form-group">
                    <label class="form-label" for="orderCustName">Full Name *</label>
                    <input type="text" id="orderCustName" class="form-control" placeholder="e.g. Priya Sharma" required>
                </div>

                <div class="form-group">
                    <label class="form-label" for="orderCustPhone">Contact Phone Number *</label>
                    <input type="tel" id="orderCustPhone" class="form-control" placeholder="e.g. +91 98765 43210" required>
                </div>

                <div class="form-group">
                    <label class="form-label" for="orderDeliveryAddr">Complete Delivery Address *</label>
                    <textarea id="orderDeliveryAddr" class="form-control" rows="3" placeholder="House / Flat No, Street, Landmark, City & Pincode" required></textarea>
                </div>

                <div class="form-group">
                    <label class="form-label">Choose Payment Method</label>
                    <div class="payment-options-grid">
                        <div class="payment-card active" data-payment="Cash on Delivery">
                            <span style="font-size: 1.3rem;">💵</span>
                            <div>
                                <div style="font-weight: 700; font-size: 0.88rem;">Cash on Delivery</div>
                                <div style="font-size: 0.75rem; color: #64748b;">Pay upon inspection</div>
                            </div>
                        </div>

                        <div class="payment-card" data-payment="UPI (Instant)">
                            <span style="font-size: 1.3rem;">📱</span>
                            <div>
                                <div style="font-weight: 700; font-size: 0.88rem;">UPI Payment</div>
                                <div style="font-size: 0.75rem; color: #64748b;">GPay, PhonePe, Paytm</div>
                            </div>
                        </div>

                        <div class="payment-card" data-payment="Debit / Credit Card">
                            <span style="font-size: 1.3rem;">💳</span>
                            <div>
                                <div style="font-weight: 700; font-size: 0.88rem;">Cards</div>
                                <div style="font-size: 0.75rem; color: #64748b;">Visa, Mastercard, Rupay</div>
                            </div>
                        </div>

                        <div class="payment-card" data-payment="Net Banking">
                            <span style="font-size: 1.3rem;">🏦</span>
                            <div>
                                <div style="font-weight: 700; font-size: 0.88rem;">Net Banking</div>
                                <div style="font-size: 0.75rem; color: #64748b;">All Indian Banks</div>
                            </div>
                        </div>
                    </div>
                </div>

                <button class="nav-btn nav-btn-primary" style="width: 100%; justify-content: center; padding: 0.95rem; font-size: 1.1rem; margin-top: 1rem;" onclick="submitOrder()">
                    Confirm & Place Fruit Order
                </button>
            </div>
        </div>
    </div>

    <!-- ==========================================
         MODAL 4: ORDER SUCCESS RECEIPT MODAL
         ========================================== -->
    <div class="modal-overlay" id="orderSuccessModal">
        <div class="modal-card">
            <div class="modal-body">
                <div class="order-success-banner">
                    <div class="success-check-icon">✓</div>
                    <h2 style="font-family: 'Outfit', sans-serif; font-size: 1.7rem; color: #14532d; margin-bottom: 0.35rem;">Order Placed Successfully!</h2>
                    <p style="color: #64748b; font-size: 0.92rem;">Thank you! Your farm-fresh fruit crate is being packed and scheduled for delivery.</p>
                </div>

                <div style="background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 14px; padding: 1.25rem; margin-bottom: 1.5rem;">
                    <div style="display: flex; justify-content: space-between; border-bottom: 1px solid #e2e8f0; padding-bottom: 0.6rem; margin-bottom: 0.75rem;">
                        <span style="color: #64748b; font-size: 0.84rem;">Order Tracking ID:</span>
                        <strong style="color: #15803d; font-size: 1.05rem;" id="confOrderId">#1</strong>
                    </div>
                    <div style="font-size: 0.86rem; color: #334155; line-height: 1.6;">
                        <div><strong>Recipient:</strong> <span id="confCustName"></span> (<span id="confPhone"></span>)</div>
                        <div><strong>Delivery To:</strong> <span id="confAddress"></span></div>
                        <div><strong>Payment:</strong> <span id="confPayment"></span></div>
                    </div>

                    <table style="width: 100%; margin-top: 1rem; border-top: 1px solid #e2e8f0; font-size: 0.86rem;">
                        <thead>
                            <tr style="color: #64748b; text-align: left;">
                                <th style="padding: 0.5rem 0;">Fruit Item</th>
                                <th style="text-align: center;">Weight</th>
                                <th style="text-align: right;">Rate/kg</th>
                                <th style="text-align: right;">Total</th>
                            </tr>
                        </thead>
                        <tbody id="confItemsList">
                            <!-- Items inserted dynamically -->
                        </tbody>
                        <tfoot>
                            <tr style="border-top: 2px dashed #cbd5e1; font-weight: 800; font-size: 1.1rem; color: #0f172a;">
                                <td colspan="3" style="padding-top: 0.75rem;">Grand Total Paid:</td>
                                <td style="text-align: right; padding-top: 0.75rem; color: #15803d;" id="confTotal">₹0.00</td>
                            </tr>
                        </tfoot>
                    </table>
                </div>

                <div style="display: flex; gap: 0.75rem;">
                    <button class="nav-btn nav-btn-secondary" style="flex: 1; justify-content: center;" onclick="window.print()">
                        🖨️ Print Receipt
                    </button>
                    <button class="nav-btn nav-btn-primary" style="flex: 1; justify-content: center;" onclick="closeModal('orderSuccessModal')">
                        Continue Shopping
                    </button>
                </div>
            </div>
        </div>
    </div>

    <!-- ==========================================
         MODAL 5: CUSTOMER ORDERS HISTORY MODAL
         ========================================== -->
    <div class="modal-overlay" id="ordersModal">
        <div class="modal-card">
            <div class="modal-header">
                <h2>📋 My Placed Fruit Orders</h2>
                <button class="modal-close-btn" onclick="closeModal('ordersModal')">✕</button>
            </div>
            <div class="modal-body" id="ordersHistoryContainer">
                <!-- Rendered dynamically -->
            </div>
        </div>
    </div>

    <!-- ==========================================
         MODAL 6: AUTHENTICATION (LOGIN / REGISTER / QUICK DEMO)
         ========================================== -->
    <div class="modal-overlay" id="authModal">
        <div class="modal-card" style="max-width: 480px;">
            <div class="modal-header">
                <div style="display: flex; gap: 0.4rem; flex-wrap: wrap;">
                    <button class="category-pill active" id="tabBtnLogin" onclick="switchAuthTab('login')">🔑 Sign In (All Roles)</button>
                    <button class="category-pill" id="tabBtnRegister" onclick="switchAuthTab('register')">✍️ Register</button>
                    <button class="category-pill" id="tabBtnForgot" onclick="switchAuthTab('forgot')">🔒 Forgot Password</button>
                </div>
                <button class="modal-close-btn" onclick="closeModal('authModal')">✕</button>
            </div>
            <div class="modal-body">
                <!-- 1-Click Quick Demo for All Three -->
                <div style="background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 12px; padding: 0.85rem; margin-bottom: 1.25rem;">
                    <div style="font-size: 0.74rem; font-weight: 800; color: #64748b; text-transform: uppercase; margin-bottom: 0.5rem; letter-spacing: 0.5px;">
                        ⚡ 1-Click Instant Demo Login (All 3 Users)
                    </div>
                    <div style="display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 0.4rem;">
                        <button class="nav-btn nav-btn-primary" style="justify-content: center; font-size: 0.78rem; padding: 0.5rem 0.2rem;" onclick="quickLogin('customer')">
                            👤 Customer
                        </button>
                        <button class="nav-btn" style="justify-content: center; font-size: 0.78rem; padding: 0.5rem 0.2rem; background: #0f172a; color: white;" onclick="quickLogin('admin')">
                            🛡️ Admin
                        </button>
                        <button class="nav-btn" style="justify-content: center; font-size: 0.78rem; padding: 0.5rem 0.2rem; background: #7c3aed; color: white;" onclick="quickLogin('staff')">
                            🏪 Staff
                        </button>
                    </div>
                    <div style="text-align: center; margin-top: 0.65rem;">
                        <a href="login.jsp" style="color: #16a34a; font-weight: 700; font-size: 0.82rem; text-decoration: underline; display: inline-flex; align-items: center; gap: 0.25rem;">
                            🌟 Open Full Unified Sign In Page →
                        </a>
                    </div>
                </div>

                <!-- Sign In Form -->
                <div id="loginFormContainer">
                    <form onsubmit="handleLoginSubmit(event)">
                        <div class="form-group">
                            <label class="form-label">Username</label>
                            <input type="text" id="loginUsername" class="form-control" placeholder="Enter username (e.g. customer or admin)" required>
                        </div>
                        <div class="form-group">
                            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 0.35rem;">
                                <label class="form-label" style="margin-bottom: 0;">Password</label>
                                <a href="javascript:void(0)" onclick="switchAuthTab('forgot')" style="font-size: 0.8rem; color: #16a34a; font-weight: 700; text-decoration: underline; cursor: pointer;">
                                    Forgot Password?
                                </a>
                            </div>
                            <input type="password" id="loginPassword" class="form-control" placeholder="Enter password (customer123 or admin123)" required>
                        </div>
                        <button type="submit" class="nav-btn nav-btn-primary" style="width: 100%; justify-content: center; padding: 0.8rem; font-size: 1rem; margin-top: 0.5rem;">
                            Sign In to Account
                        </button>
                    </form>
                </div>

                <!-- Forgot Password Form -->
                <div id="forgotPasswordContainer" style="display: none;">
                    <div style="background: #fefce8; border: 1px solid #fef08a; border-radius: 12px; padding: 0.85rem; margin-bottom: 1rem; font-size: 0.84rem; color: #854d0e; line-height: 1.45;">
                        <strong>🔒 Customer Password Reset:</strong> Enter your registered username or email to verify your customer account and choose a new password.
                    </div>
                    <form onsubmit="handleModalForgotPasswordSubmit(event)">
                        <div class="form-group">
                            <label class="form-label">Username or Registered Email *</label>
                            <input type="text" id="modalForgotIdentifier" class="form-control" placeholder="e.g. customer or priya.sharma@example.com" required onblur="checkModalAccount(this.value)">
                            <div id="modalForgotAccountInfo" style="font-size: 0.78rem; margin-top: 0.3rem; display: none;"></div>
                        </div>
                        <div class="form-group">
                            <label class="form-label">Optional Verification (Phone or Email)</label>
                            <input type="text" id="modalForgotSecurity" class="form-control" placeholder="e.g. +91 98765 43210 or priya.sharma@example.com">
                        </div>
                        <div class="form-group">
                            <label class="form-label">New Password *</label>
                            <input type="password" id="modalForgotNewPass" class="form-control" placeholder="Min. 4 characters" required minlength="4">
                        </div>
                        <div class="form-group">
                            <label class="form-label">Confirm New Password *</label>
                            <input type="password" id="modalForgotConfirmPass" class="form-control" placeholder="Re-enter new password" required minlength="4">
                        </div>
                        <button type="submit" class="nav-btn" style="width: 100%; justify-content: center; padding: 0.8rem; font-size: 1rem; margin-top: 0.5rem; background: #d97706; color: white;" id="modalForgotSubmitBtn">
                            Reset &amp; Update Password
                        </button>
                        <div style="text-align: center; margin-top: 0.75rem;">
                            <a href="javascript:void(0)" onclick="switchAuthTab('login')" style="color: #64748b; font-size: 0.84rem; text-decoration: underline; cursor: pointer;">
                                ← Back to Sign In
                            </a>
                        </div>
                    </form>
                </div>

                <!-- Register Form -->
                <div id="registerFormContainer" style="display: none;">
                    <form onsubmit="handleRegisterSubmit(event)">
                        <div class="form-group">
                            <label class="form-label">Full Name *</label>
                            <input type="text" id="regFullName" class="form-control" placeholder="e.g. Rahul Verma" required>
                        </div>
                        <div class="form-group">
                            <label class="form-label">Username *</label>
                            <input type="text" id="regUsername" class="form-control" placeholder="Choose a unique username" required>
                        </div>
                        <div class="form-group">
                            <label class="form-label">Password *</label>
                            <input type="password" id="regPassword" class="form-control" placeholder="Create a password" required>
                        </div>
                        <div class="form-group">
                            <label class="form-label">Email Address</label>
                            <input type="email" id="regEmail" class="form-control" placeholder="rahul@example.com">
                        </div>
                        <div class="form-group">
                            <label class="form-label">Phone Number</label>
                            <input type="tel" id="regPhone" class="form-control" placeholder="+91 98765 00000">
                        </div>
                        <div class="form-group">
                            <label class="form-label">Delivery Address</label>
                            <input type="text" id="regAddress" class="form-control" placeholder="City & Area">
                        </div>
                        <button type="submit" class="nav-btn nav-btn-primary" style="width: 100%; justify-content: center; padding: 0.8rem; font-size: 1rem; margin-top: 0.5rem;">
                            Create Customer Account
                        </button>
                    </form>
                </div>
            </div>
        </div>
    </div>

    <!-- Toast Notification Container -->
    <div class="toast-container" id="toastContainer"></div>

    <!-- ==========================================
         FOOTER
         ========================================== -->
    <footer class="footer">
        <div class="footer-container">
            <div class="footer-col">
                <h4>🍓 FreshHarvest Online Fruit Shop</h4>
                <p>Enterprise Java Servlet & JSP Web Application connected to Oracle Database 21c XE. Delivering fresh fruits with authentic varieties, per-kilogram transparent pricing, and instant checkout.</p>
            </div>
            <div class="footer-col">
                <h4>🌿 Farm Fresh Commitment</h4>
                <p>All fruits are sourced directly from registered orchards across India and overseas. Zero synthetic waxing, 100% naturally ripened, hygienic cold-chain transport.</p>
            </div>
            <div class="footer-col">
                <h4>🔒 Enterprise Servlet Stack</h4>
                <p>Built with Java Servlets (MVC architecture), Oracle Database XE (JDBC), Session Carts, Dynamic Web Project, and Vanilla CSS3 Glassmorphism.</p>
            </div>
        </div>
        <div class="footer-bottom">
            &copy; 2026 FreshHarvest Online Fruit Shop Management System. All rights reserved. &bull; <a href="admin.jsp" style="color: #94a3b8; text-decoration: underline;">🛡️ Administrator Portal</a>
        </div>
    </footer>

    <!-- Client Script -->
    <script src="js/app.js"></script>
</body>
</html>
