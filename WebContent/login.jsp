<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Unified Sign In | Online Fruit Shop Management System</title>
    <link rel="stylesheet" href="css/style.css">
    <link rel="icon" href="data:image/svg+xml,<svg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%220 0 100 100%22><text y=%22.9em%22 font-size=%2290%22>🍎</text></svg>">
    <style>
        :root {
            --primary-emerald: #16a34a;
            --primary-admin: #0f172a;
            --primary-staff: #7c3aed;
            --primary-blue: #2563eb;
        }

        body {
            background: radial-gradient(circle at 15% 15%, rgba(34, 197, 94, 0.08) 0%, transparent 40%),
                        radial-gradient(circle at 85% 85%, rgba(59, 130, 246, 0.08) 0%, transparent 40%),
                        linear-gradient(135deg, #f8fafc 0%, #e2e8f0 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            padding: 1.5rem;
            margin: 0;
            color: #0f172a;
            box-sizing: border-box;
        }

        .auth-page-wrapper {
            width: 100%;
            max-width: 620px;
            animation: fadeIn 0.4s ease-out;
        }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(12px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .auth-brand {
            text-align: center;
            margin-bottom: 1.5rem;
        }

        .auth-brand-logo {
            font-size: 3.25rem;
            display: inline-block;
            margin-bottom: 0.25rem;
            filter: drop-shadow(0 6px 14px rgba(34, 197, 94, 0.3));
            transition: transform 0.3s cubic-bezier(0.34, 1.56, 0.64, 1);
        }

        .auth-brand:hover .auth-brand-logo {
            transform: scale(1.08) rotate(-4deg);
        }

        .auth-brand h1 {
            font-family: 'Outfit', sans-serif;
            font-size: 1.85rem;
            font-weight: 800;
            color: #0f172a;
            margin: 0;
            letter-spacing: -0.5px;
        }

        .auth-brand h1 span {
            color: #16a34a;
        }

        .auth-brand p {
            font-size: 0.9rem;
            color: #64748b;
            margin: 0.35rem 0 0;
            font-weight: 500;
        }

        .auth-card {
            background: #ffffff;
            border-radius: 24px;
            box-shadow: 0 20px 40px rgba(15, 23, 42, 0.08), 0 1px 3px rgba(15, 23, 42, 0.05);
            border: 1px solid rgba(226, 232, 240, 0.8);
            padding: 2.25rem 2.25rem 2rem;
            position: relative;
            overflow: hidden;
        }

        .auth-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 5px;
            background: linear-gradient(90deg, #16a34a, #0ea5e9, #8b5cf6, #16a34a);
            background-size: 300% 100%;
            animation: gradientShift 6s ease infinite;
        }

        @keyframes gradientShift {
            0% { background-position: 0% 50%; }
            50% { background-position: 100% 50%; }
            100% { background-position: 0% 50%; }
        }

        /* DEMO CREDENTIALS SHOWCASE CARDS */
        .demo-credentials-showcase {
            background: #f8fafc;
            border: 1.5px solid #e2e8f0;
            border-radius: 16px;
            padding: 1rem 1.15rem;
            margin-bottom: 1.5rem;
        }

        .demo-showcase-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 0.75rem;
            padding-bottom: 0.5rem;
            border-bottom: 1px solid #e2e8f0;
        }

        .demo-showcase-title {
            font-size: 0.78rem;
            font-weight: 800;
            color: #334155;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            display: flex;
            align-items: center;
            gap: 0.4rem;
        }

        .demo-showcase-hint {
            font-size: 0.72rem;
            color: #64748b;
            font-weight: 600;
        }

        .role-cards-grid {
            display: flex;
            flex-direction: column;
            gap: 0.55rem;
        }

        .demo-role-card {
            background: #ffffff;
            border: 1.5px solid #e2e8f0;
            border-radius: 12px;
            padding: 0.75rem 0.9rem;
            cursor: pointer;
            transition: all 0.2s cubic-bezier(0.4, 0, 0.2, 1);
            position: relative;
        }

        .demo-role-card:hover {
            transform: translateY(-1px);
            box-shadow: 0 4px 12px rgba(15, 23, 42, 0.06);
        }

        .demo-role-card.active-role {
            border-width: 2px;
        }

        .demo-role-card.role-admin:hover,
        .demo-role-card.role-admin.active-role {
            border-color: #0f172a;
            background: #f8fafc;
        }

        .demo-role-card.role-staff:hover,
        .demo-role-card.role-staff.active-role {
            border-color: #7c3aed;
            background: #faf5ff;
        }

        .demo-role-card.role-customer:hover,
        .demo-role-card.role-customer.active-role {
            border-color: #16a34a;
            background: #f0fdf4;
        }

        .role-card-top {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 0.5rem;
            flex-wrap: wrap;
        }

        .role-card-identity {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            flex-wrap: wrap;
        }

        .role-badge-tag {
            font-size: 0.74rem;
            font-weight: 800;
            padding: 0.18rem 0.55rem;
            border-radius: 6px;
            letter-spacing: 0.3px;
        }

        .badge-tag-admin {
            background: #0f172a;
            color: #f8fafc;
        }

        .badge-tag-staff {
            background: #7c3aed;
            color: #ffffff;
        }

        .badge-tag-cust {
            background: #16a34a;
            color: #ffffff;
        }

        .role-creds-text {
            font-size: 0.76rem;
            color: #475569;
        }

        .cred-code {
            background: #f1f5f9;
            border: 1px solid #cbd5e1;
            padding: 0.1rem 0.35rem;
            border-radius: 4px;
            font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
            font-weight: 700;
            color: #0f172a;
            font-size: 0.75rem;
        }

        .btn-card-fill {
            background: #f1f5f9;
            border: 1px solid #cbd5e1;
            font-size: 0.72rem;
            font-weight: 700;
            padding: 0.25rem 0.6rem;
            border-radius: 6px;
            color: #334155;
            cursor: pointer;
            transition: all 0.15s;
        }

        .btn-card-fill:hover {
            background: #0f172a;
            color: #ffffff;
            border-color: #0f172a;
        }

        .btn-card-fill.fill-staff:hover {
            background: #7c3aed;
            color: #ffffff;
            border-color: #7c3aed;
        }

        .btn-card-fill.fill-customer:hover {
            background: #16a34a;
            color: #ffffff;
            border-color: #16a34a;
        }

        .role-card-desc {
            font-size: 0.75rem;
            color: #64748b;
            margin-top: 0.35rem;
            line-height: 1.35;
        }

        /* 4-TAB ROLE SWITCHER ON SAME PAGE */
        .tab-switcher {
            display: grid;
            grid-template-columns: 1fr 1fr 1fr 1fr;
            gap: 0.35rem;
            background: #f1f5f9;
            padding: 0.35rem;
            border-radius: 14px;
            margin-bottom: 1.5rem;
        }

        .tab-btn {
            border: none;
            background: transparent;
            padding: 0.65rem 0.4rem;
            border-radius: 10px;
            font-size: 0.8rem;
            font-weight: 700;
            color: #64748b;
            cursor: pointer;
            transition: all 0.2s cubic-bezier(0.4, 0, 0.2, 1);
            text-align: center;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            gap: 0.2rem;
        }

        .tab-btn .tab-icon {
            font-size: 1.1rem;
        }

        .tab-btn .tab-label {
            font-size: 0.74rem;
            line-height: 1;
        }

        .tab-btn.active {
            background: #ffffff;
            color: #0f172a;
            box-shadow: 0 3px 8px rgba(15, 23, 42, 0.08);
        }

        .tab-btn.active.tab-login {
            color: #16a34a;
            border-bottom: 2px solid #16a34a;
        }

        .tab-btn.active.tab-cust {
            color: #16a34a;
            border-bottom: 2px solid #16a34a;
        }

        .tab-btn.active.tab-adm {
            color: #0f172a;
            border-bottom: 2px solid #0f172a;
        }

        .tab-btn.active.tab-stf {
            color: #7c3aed;
            border-bottom: 2px solid #7c3aed;
        }

        .tab-btn.active.tab-reg {
            color: #2563eb;
            border-bottom: 2px solid #2563eb;
        }

        .tab-btn.active.tab-forgot {
            color: #d97706;
            border-bottom: 2px solid #d97706;
        }

        .tab-btn:hover:not(.active) {
            color: #1e293b;
            background: rgba(255, 255, 255, 0.6);
        }

        /* HEADER INFO IN ACTIVE TAB */
        .tab-header-info {
            margin-bottom: 1.25rem;
            padding-bottom: 0.85rem;
            border-bottom: 1px solid #f1f5f9;
        }

        .tab-header-title {
            font-family: 'Outfit', sans-serif;
            font-size: 1.25rem;
            font-weight: 800;
            color: #0f172a;
            margin: 0 0 0.25rem 0;
            display: flex;
            align-items: center;
            gap: 0.45rem;
        }

        .tab-header-desc {
            font-size: 0.84rem;
            color: #64748b;
            margin: 0;
            line-height: 1.45;
        }

        /* GLOBAL ALERT BOX */
        .alert-box {
            padding: 0.8rem 1.1rem;
            border-radius: 12px;
            font-size: 0.86rem;
            margin-bottom: 1.35rem;
            display: none;
            line-height: 1.45;
            font-weight: 500;
            animation: fadeIn 0.25s ease-out;
        }

        .alert-box.error {
            background: #fef2f2;
            border: 1.5px solid #fecaca;
            color: #991b1b;
        }

        .alert-box.success {
            background: #f0fdf4;
            border: 1.5px solid #bbf7d0;
            color: #166534;
        }

        /* FORMS */
        .auth-form-group {
            margin-bottom: 1.15rem;
        }

        .auth-form-label {
            display: block;
            font-size: 0.8rem;
            font-weight: 700;
            color: #334155;
            margin-bottom: 0.4rem;
            letter-spacing: 0.3px;
        }

        .auth-input-wrapper {
            position: relative;
            display: flex;
            align-items: center;
        }

        .auth-form-input {
            width: 100%;
            padding: 0.8rem 1rem;
            border: 1.5px solid #cbd5e1;
            border-radius: 12px;
            font-size: 0.95rem;
            box-sizing: border-box;
            transition: all 0.2s;
            font-family: inherit;
            background: #fdfdfd;
            color: #0f172a;
        }

        .auth-form-input:focus {
            outline: none;
            border-color: #16a34a;
            background: #ffffff;
            box-shadow: 0 0 0 4px rgba(22, 163, 74, 0.12);
        }

        .input-icon-btn {
            position: absolute;
            right: 0.85rem;
            background: none;
            border: none;
            color: #94a3b8;
            cursor: pointer;
            font-size: 1rem;
            padding: 0.2rem;
            display: flex;
            align-items: center;
        }

        .input-icon-btn:hover {
            color: #475569;
        }

        /* SUBMIT BUTTONS */
        .btn-auth-submit {
            width: 100%;
            padding: 0.9rem;
            border: none;
            border-radius: 12px;
            font-size: 0.98rem;
            font-weight: 800;
            cursor: pointer;
            transition: all 0.2s cubic-bezier(0.4, 0, 0.2, 1);
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 0.5rem;
            margin-top: 0.8rem;
        }

        .btn-universal-submit {
            background: linear-gradient(135deg, #16a34a 0%, #15803d 100%);
            color: white;
            box-shadow: 0 4px 14px rgba(22, 163, 74, 0.28);
        }

        .btn-universal-submit:hover:not(:disabled) {
            background: linear-gradient(135deg, #22c55e 0%, #16a34a 100%);
            transform: translateY(-2px);
            box-shadow: 0 6px 18px rgba(34, 197, 94, 0.35);
        }

        .btn-customer-submit {
            background: linear-gradient(135deg, #16a34a 0%, #15803d 100%);
            color: white;
            box-shadow: 0 4px 14px rgba(22, 163, 74, 0.28);
        }

        .btn-customer-submit:hover:not(:disabled) {
            background: linear-gradient(135deg, #22c55e 0%, #16a34a 100%);
            transform: translateY(-2px);
            box-shadow: 0 6px 18px rgba(34, 197, 94, 0.35);
        }

        .btn-admin-submit {
            background: linear-gradient(135deg, #0f172a 0%, #1e293b 100%);
            color: white;
            box-shadow: 0 4px 14px rgba(15, 23, 42, 0.25);
        }

        .btn-admin-submit:hover:not(:disabled) {
            background: linear-gradient(135deg, #1e293b 0%, #334155 100%);
            transform: translateY(-2px);
            box-shadow: 0 6px 18px rgba(15, 23, 42, 0.35);
        }

        .btn-staff-submit {
            background: linear-gradient(135deg, #7c3aed 0%, #6d28d9 100%);
            color: white;
            box-shadow: 0 4px 14px rgba(124, 58, 237, 0.25);
        }

        .btn-staff-submit:hover:not(:disabled) {
            background: linear-gradient(135deg, #8b5cf6 0%, #7c3aed 100%);
            transform: translateY(-2px);
            box-shadow: 0 6px 18px rgba(124, 58, 237, 0.35);
        }

        .btn-register-submit {
            background: linear-gradient(135deg, #2563eb 0%, #1d4ed8 100%);
            color: white;
            box-shadow: 0 4px 14px rgba(37, 99, 235, 0.28);
        }

        .btn-register-submit:hover:not(:disabled) {
            background: linear-gradient(135deg, #3b82f6 0%, #2563eb 100%);
            transform: translateY(-2px);
            box-shadow: 0 6px 18px rgba(59, 130, 246, 0.35);
        }

        .btn-forgot-submit {
            background: linear-gradient(135deg, #d97706 0%, #b45309 100%);
            color: white;
            box-shadow: 0 4px 14px rgba(217, 119, 6, 0.28);
        }

        .btn-forgot-submit:hover:not(:disabled) {
            background: linear-gradient(135deg, #f59e0b 0%, #d97706 100%);
            transform: translateY(-2px);
            box-shadow: 0 6px 18px rgba(217, 119, 6, 0.38);
        }

        .btn-auth-submit:disabled {
            opacity: 0.65;
            cursor: not-allowed;
            transform: none !important;
        }

        /* BACK NAVIGATION FOOTER */
        .back-nav-row {
            text-align: center;
            margin-top: 1.5rem;
            font-size: 0.86rem;
            color: #64748b;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 1.25rem;
        }

        .back-nav-row a {
            color: #475569;
            text-decoration: none;
            font-weight: 700;
            display: inline-flex;
            align-items: center;
            gap: 0.35rem;
            transition: color 0.2s;
        }

        .back-nav-row a:hover {
            color: #16a34a;
        }

        .role-hint-pill {
            display: inline-block;
            font-size: 0.72rem;
            padding: 0.2rem 0.5rem;
            border-radius: 6px;
            font-weight: 700;
            margin-left: 0.35rem;
        }
        .role-hint-cust { background: #dcfce7; color: #15803d; }
        .role-hint-adm { background: #e2e8f0; color: #0f172a; }
        .role-hint-stf { background: #ede9fe; color: #6d28d9; }
    </style>
</head>
<body>

    <div class="auth-page-wrapper">
        <!-- BRAND HEADER -->
        <div class="auth-brand">
            <a href="index.jsp" style="text-decoration: none; color: inherit;">
                <div class="auth-brand-logo">🍓</div>
                <h1>FreshHarvest <span>Portal</span></h1>
                <p>Online Fruit Shop Management System &bull; Unified Sign In</p>
            </a>
        </div>

        <!-- AUTH CARD CONTAINER -->
        <div class="auth-card">

            <!-- DEMO ROLES & TEST CREDENTIALS SHOWCASE -->
            <div class="demo-credentials-showcase">
                <div class="demo-showcase-header">
                    <div class="demo-showcase-title">
                        <span>🔑 System Roles &amp; Quick Credentials</span>
                    </div>
                    <span class="demo-showcase-hint">Click any role card below to 1-Click auto-fill</span>
                </div>

                <div class="role-cards-grid">
                    <!-- ROLE 1: STORE ADMINISTRATOR -->
                    <div class="demo-role-card role-admin" id="demoCardAdmin" onclick="fillAndSelectRole('admin')" title="Click to auto-fill Store Administrator credentials">
                        <div class="role-card-top">
                            <div class="role-card-identity">
                                <span class="role-badge-tag badge-tag-admin">🛡️ Store Administrator</span>
                                <span class="role-creds-text">
                                    Username: <code class="cred-code">admin</code> &bull; Password: <code class="cred-code">admin123</code>
                                </span>
                            </div>
                            <button type="button" class="btn-card-fill" onclick="event.stopPropagation(); fillAndSelectRole('admin');">
                                Auto-Fill Admin ↵
                            </button>
                        </div>
                        <div class="role-card-desc">
                            Full administrative control, catalog CRUD, and revenue KPIs
                        </div>
                    </div>

                    <!-- ROLE 2: STORE STAFF -->
                    <div class="demo-role-card role-staff" id="demoCardStaff" onclick="fillAndSelectRole('staff')" title="Click to auto-fill Store Staff credentials">
                        <div class="role-card-top">
                            <div class="role-card-identity">
                                <span class="role-badge-tag badge-tag-staff">🏪 Store Staff</span>
                                <span class="role-creds-text">
                                    Username: <code class="cred-code">staff</code> &bull; Password: <code class="cred-code">staff123</code>
                                </span>
                            </div>
                            <button type="button" class="btn-card-fill fill-staff" onclick="event.stopPropagation(); fillAndSelectRole('staff');">
                                Auto-Fill Staff ↵
                            </button>
                        </div>
                        <div class="role-card-desc">
                            Operational floor access: Restock crates in kg, inspect buyer lists, and dispatch orders
                        </div>
                    </div>

                    <!-- ROLE 3: CUSTOMER -->
                    <div class="demo-role-card role-customer active-role" id="demoCardCustomer" onclick="fillAndSelectRole('customer')" title="Click to auto-fill Customer credentials">
                        <div class="role-card-top">
                            <div class="role-card-identity">
                                <span class="role-badge-tag badge-tag-cust">👤 Customer</span>
                                <span class="role-creds-text">
                                    Username: <code class="cred-code">customer</code> &bull; Password: <code class="cred-code">customer123</code>
                                </span>
                            </div>
                            <button type="button" class="btn-card-fill fill-customer" onclick="event.stopPropagation(); fillAndSelectRole('customer');">
                                Auto-Fill Customer ↵
                            </button>
                        </div>
                        <div class="role-card-desc">
                            Full shopping storefront with kg cart, coupon codes, and Forgot Password recovery
                        </div>
                    </div>
                </div>
            </div>

            <!-- 2 TABS: UNIFIED SIGN IN VS REGISTER -->
            <div class="tab-switcher" style="grid-template-columns: 1fr 1fr;">
                <button type="button" class="tab-btn active tab-login" id="tabBtnLogin" onclick="selectTab('login')">
                    <span class="tab-icon">🔑</span>
                    <span class="tab-label">Universal Sign In (All Roles)</span>
                </button>
                <button type="button" class="tab-btn tab-reg" id="tabBtnRegister" onclick="selectTab('register')">
                    <span class="tab-icon">✍️</span>
                    <span class="tab-label">New Customer Register</span>
                </button>
            </div>

            <!-- GLOBAL ALERT BOX -->
            <div class="alert-box" id="authAlertBox"></div>

            <!-- ==========================================
                 UNIFIED SINGLE LOGIN FORM FOR ALL ROLES
                 ========================================== -->
            <div id="sectionLogin">
                <div class="tab-header-info">
                    <h2 class="tab-header-title">
                        🔑 Unified Portal Sign In
                        <span class="role-hint-pill" style="background: #eff6ff; color: #1d4ed8;">Admin • Staff • Customer</span>
                    </h2>
                    <p class="tab-header-desc">
                        Sign in through this single form. The system will automatically detect your role (Administrator, Store Staff, or Customer) and redirect you to the appropriate dashboard with your designated permissions.
                    </p>
                </div>

                <form onsubmit="handleUniversalLogin(event)">
                    <div class="auth-form-group">
                        <label class="auth-form-label" for="loginUsername">Username or Registered Email</label>
                        <div class="auth-input-wrapper">
                            <input type="text" id="loginUsername" class="auth-form-input" placeholder="e.g. admin, staff, or customer" value="customer" required autocomplete="username">
                        </div>
                    </div>

                    <div class="auth-form-group">
                        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 0.35rem;">
                            <label class="auth-form-label" for="loginPassword" style="margin-bottom: 0;">Password</label>
                            <a href="javascript:void(0)" onclick="selectTab('forgot')" style="font-size: 0.78rem; color: #16a34a; font-weight: 700; text-decoration: underline; cursor: pointer;">
                                Forgot Password?
                            </a>
                        </div>
                        <div class="auth-input-wrapper">
                            <input type="password" id="loginPassword" class="auth-form-input" placeholder="••••••••" value="customer123" required autocomplete="current-password">
                            <button type="button" class="input-icon-btn" onclick="togglePasswordVisibility('loginPassword', this)" title="Show/Hide Password">👁️</button>
                        </div>
                    </div>

                    <button type="submit" class="btn-auth-submit btn-universal-submit" id="loginSubmitBtn">
                        Sign In to Your Dashboard →
                    </button>
                </form>

                <div style="margin-top: 1rem; padding: 0.75rem 1rem; background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 10px; font-size: 0.78rem; color: #64748b; line-height: 1.5;">
                    <strong style="color: #334155;">Automatic Role Detection &amp; Redirection:</strong><br>
                    • <strong>Admin</strong> (<code>admin</code>) → Opens Full Administrator Portal (Catalog CRUD &amp; Revenue KPIs)<br>
                    • <strong>Staff</strong> (<code>staff</code>) → Opens Store Staff Operations (Restocking &amp; Order Fulfillment)<br>
                    • <strong>Customer</strong> (<code>customer</code>) → Opens Fresh Fruit Storefront &amp; Cart
                </div>
            </div>

            <!-- ==========================================
                 TAB 4: NEW CUSTOMER REGISTRATION
                 ========================================== -->
            <div id="sectionRegister" style="display: none;">
                <div class="tab-header-info">
                    <h2 class="tab-header-title">
                        ✍️ New Customer Registration
                        <span class="role-hint-pill role-hint-cust">Create Account</span>
                    </h2>
                    <p class="tab-header-desc">
                        Register for a fresh fruit shopper account with doorstep delivery and order history tracking.
                    </p>
                </div>

                <form onsubmit="handleRegisterSubmit(event)">
                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 0.75rem;">
                        <div class="auth-form-group">
                            <label class="auth-form-label" for="regFullName">Full Name *</label>
                            <input type="text" id="regFullName" class="auth-form-input" placeholder="e.g. Rahul Verma" required>
                        </div>
                        <div class="auth-form-group">
                            <label class="auth-form-label" for="regUsername">Username *</label>
                            <input type="text" id="regUsername" class="auth-form-input" placeholder="Choose username" required autocomplete="username">
                        </div>
                    </div>

                    <div class="auth-form-group">
                        <label class="auth-form-label" for="regPassword">Password *</label>
                        <div class="auth-input-wrapper">
                            <input type="password" id="regPassword" class="auth-form-input" placeholder="Create a secure password" required autocomplete="new-password">
                            <button type="button" class="input-icon-btn" onclick="togglePasswordVisibility('regPassword', this)" title="Show/Hide Password">👁️</button>
                        </div>
                    </div>

                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 0.75rem;">
                        <div class="auth-form-group">
                            <label class="auth-form-label" for="regEmail">Email Address</label>
                            <input type="email" id="regEmail" class="auth-form-input" placeholder="rahul@example.com">
                        </div>
                        <div class="auth-form-group">
                            <label class="auth-form-label" for="regPhone">Phone Number</label>
                            <input type="tel" id="regPhone" class="auth-form-input" placeholder="+91 98765 00000">
                        </div>
                    </div>

                    <div class="auth-form-group">
                        <label class="auth-form-label" for="regAddress">Delivery Address</label>
                        <input type="text" id="regAddress" class="auth-form-input" placeholder="Flat, Apartment, Street & City">
                    </div>

                    <button type="submit" class="btn-auth-submit btn-register-submit" id="regSubmitBtn">
                        Create Account &amp; Start Shopping →
                    </button>

                    <div style="text-align: center; margin-top: 1rem;">
                        <a href="javascript:void(0)" onclick="selectTab('login')" style="font-size: 0.84rem; color: #64748b; text-decoration: underline; cursor: pointer;">
                            ← Already have an account? Sign In
                        </a>
                    </div>
                </form>
            </div>

            <!-- ==========================================
                 CUSTOMER FORGOT PASSWORD
                 ========================================== -->
            <div id="sectionForgot" style="display: none;">
                <div class="tab-header-info">
                    <h2 class="tab-header-title">
                        🔒 Customer Password Recovery
                        <span class="role-hint-pill" style="background: #fef3c7; color: #b45309;">Self-Service</span>
                    </h2>
                    <p class="tab-header-desc">
                        Forgot your customer account password? Enter your username or registered email address to verify your account and set a fresh password.
                    </p>
                </div>

                <!-- 1-Click quick helper for testing -->
                <div style="background: #fefce8; border: 1px dashed #fef08a; border-radius: 10px; padding: 0.65rem 0.85rem; margin-bottom: 1rem; display: flex; align-items: center; justify-content: space-between;">
                    <div style="font-size: 0.8rem; color: #854d0e;">
                        ⚡ <strong>Demo Helper:</strong> Test with customer account
                    </div>
                    <button type="button" class="demo-pill-btn" onclick="fillForgotDemo()" style="padding: 0.3rem 0.6rem; font-size: 0.76rem;">
                        👤 Autofill 'customer'
                    </button>
                </div>

                <form onsubmit="handleForgotPasswordSubmit(event)">
                    <div class="auth-form-group">
                        <label class="auth-form-label" for="forgotIdentifier">Username or Registered Email *</label>
                        <div class="auth-input-wrapper">
                            <input type="text" id="forgotIdentifier" class="auth-form-input" placeholder="e.g. customer or priya.sharma@example.com" required onblur="verifyForgotAccount(this.value)">
                        </div>
                        <div id="forgotAccountInfo" style="font-size: 0.78rem; margin-top: 0.35rem; display: none;"></div>
                    </div>

                    <div class="auth-form-group">
                        <label class="auth-form-label" for="forgotSecurity">Registered Phone or Email (Optional Verification)</label>
                        <div class="auth-input-wrapper">
                            <input type="text" id="forgotSecurity" class="auth-form-input" placeholder="e.g. +91 98765 43210 or priya.sharma@example.com">
                        </div>
                        <span style="font-size: 0.72rem; color: #94a3b8; display: block; margin-top: 0.2rem;">Matches either your registered phone number or email on file</span>
                    </div>

                    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 0.75rem;">
                        <div class="auth-form-group">
                            <label class="auth-form-label" for="forgotNewPass">New Password *</label>
                            <div class="auth-input-wrapper">
                                <input type="password" id="forgotNewPass" class="auth-form-input" placeholder="Min. 4 chars" required minlength="4">
                                <button type="button" class="input-icon-btn" onclick="togglePasswordVisibility('forgotNewPass', this)" title="Show/Hide Password">👁️</button>
                            </div>
                        </div>
                        <div class="auth-form-group">
                            <label class="auth-form-label" for="forgotConfirmPass">Confirm Password *</label>
                            <div class="auth-input-wrapper">
                                <input type="password" id="forgotConfirmPass" class="auth-form-input" placeholder="Re-enter password" required minlength="4">
                                <button type="button" class="input-icon-btn" onclick="togglePasswordVisibility('forgotConfirmPass', this)" title="Show/Hide Password">👁️</button>
                            </div>
                        </div>
                    </div>

                    <button type="submit" class="btn-auth-submit btn-forgot-submit" id="forgotSubmitBtn">
                        🔑 Update &amp; Reset Password →
                    </button>

                    <div style="text-align: center; margin-top: 1rem;">
                        <a href="javascript:void(0)" onclick="selectTab('login')" style="font-size: 0.84rem; color: #64748b; text-decoration: underline; cursor: pointer;">
                            ← Return to Universal Sign In
                        </a>
                    </div>
                </form>
            </div>

        </div>

        <!-- FOOTER NAVIGATION -->
        <div class="back-nav-row">
            <a href="index.jsp">
                ← Customer Storefront
            </a>
            <span>&bull;</span>
            <a href="admin.jsp">
                Admin Dashboard →
            </a>
        </div>
    </div>

    <script>
        document.addEventListener('DOMContentLoaded', () => {
            const urlParams = new URLSearchParams(window.location.search);
            const role = urlParams.get('role');
            if (role === 'register') {
                selectTab('register');
            } else if (role === 'forgot') {
                selectTab('forgot');
            } else {
                selectTab('login');
                if (role === 'admin') {
                    fillAndSelectRole('admin');
                } else if (role === 'staff') {
                    fillAndSelectRole('staff');
                }
            }
        });

        function selectTab(tab) {
            hideAlert();

            const isRegister = (tab === 'register');
            const isForgot = (tab === 'forgot');
            const isLogin = (!isRegister && !isForgot);

            const loginBtn = document.getElementById('tabBtnLogin');
            const regBtn = document.getElementById('tabBtnRegister');
            const loginSection = document.getElementById('sectionLogin');
            const regSection = document.getElementById('sectionRegister');
            const forgotSection = document.getElementById('sectionForgot');

            if (loginBtn) loginBtn.classList.toggle('active', isLogin);
            if (regBtn) regBtn.classList.toggle('active', isRegister);

            if (loginSection) loginSection.style.display = isLogin ? 'block' : 'none';
            if (regSection) regSection.style.display = isRegister ? 'block' : 'none';
            if (forgotSection) forgotSection.style.display = isForgot ? 'block' : 'none';

            if (isLogin) {
                const u = (document.getElementById('loginUsername')?.value || '').toLowerCase();
                let activeR = 'Customer';
                if (u.includes('admin')) activeR = 'Admin';
                else if (u.includes('staff')) activeR = 'Staff';

                ['Customer', 'Admin', 'Staff'].forEach(r => {
                    const card = document.getElementById('demoCard' + r);
                    if (card) card.classList.toggle('active-role', r.toLowerCase() === activeR.toLowerCase());
                });
            }
        }

        function showAlert(msg, isSuccess = false) {
            const alertBox = document.getElementById('authAlertBox');
            if (!alertBox) return;
            alertBox.className = 'alert-box ' + (isSuccess ? 'success' : 'error');
            alertBox.innerText = msg;
            alertBox.style.display = 'block';
            alertBox.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
        }

        function hideAlert() {
            const alertBox = document.getElementById('authAlertBox');
            if (alertBox) alertBox.style.display = 'none';
        }

        function fillAndSelectRole(role) {
            selectTab('login');
            const uInput = document.getElementById('loginUsername');
            const pInput = document.getElementById('loginPassword');

            if (role === 'admin') {
                uInput.value = 'admin';
                pInput.value = 'admin123';
                showAlert('Auto-filled Store Administrator credentials: admin / admin123. Click Sign In to test automatic routing!', true);
            } else if (role === 'staff') {
                uInput.value = 'staff';
                pInput.value = 'staff123';
                showAlert('Auto-filled Store Staff credentials: staff / staff123. Click Sign In to test automatic routing!', true);
            } else {
                uInput.value = 'customer';
                pInput.value = 'customer123';
                showAlert('Auto-filled Customer credentials: customer / customer123. Click Sign In to test automatic routing!', true);
            }

            ['Customer', 'Admin', 'Staff'].forEach(r => {
                const card = document.getElementById('demoCard' + r);
                if (card) {
                    card.classList.toggle('active-role', role.toLowerCase() === r.toLowerCase());
                }
            });

            pInput.focus();
        }

        function togglePasswordVisibility(inputId, btn) {
            const input = document.getElementById(inputId);
            if (!input) return;
            if (input.type === 'password') {
                input.type = 'text';
                btn.innerText = '🔒';
            } else {
                input.type = 'password';
                btn.innerText = '👁️';
            }
        }

        /* UNIFIED SINGLE LOGIN HANDLER FOR ADMIN, STAFF, AND CUSTOMER */
        async function handleUniversalLogin(e) {
            e.preventDefault();
            hideAlert();

            const username = document.getElementById('loginUsername').value.trim();
            const password = document.getElementById('loginPassword').value.trim();
            const btn = document.getElementById('loginSubmitBtn');

            if (!username || !password) {
                showAlert('Please enter both username and password.');
                return;
            }

            const originalBtnText = btn.innerText;
            btn.disabled = true;
            btn.innerText = 'Authenticating & Verifying Role...';

            try {
                const params = new URLSearchParams();
                params.append('action', 'login');
                params.append('username', username);
                params.append('password', password);

                const res = await fetch('auth', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                    body: params.toString()
                });
                const data = await res.json();

                if (data.success && data.user) {
                    const role = (data.user.role || '').toUpperCase();
                    let roleTitle = 'Customer';
                    let destTitle = 'Fresh Fruit Storefront';

                    if (role === 'ADMIN') {
                        roleTitle = 'Store Administrator';
                        destTitle = 'Administrator Management Portal';
                    } else if (role === 'STAFF') {
                        roleTitle = 'Store Staff';
                        destTitle = 'Staff Operations & Order Fulfillment';
                    }

                    showAlert(`✓ Welcome back, ${data.user.fullName}! Authenticated as ${roleTitle}. Redirecting to ${destTitle}...`, true);

                    setTimeout(() => {
                        if (role === 'ADMIN' || role === 'STAFF') {
                            window.location.href = 'admin.jsp';
                        } else {
                            window.location.href = 'index.jsp';
                        }
                    }, 500);
                } else {
                    showAlert(data.message || 'Invalid username or password. Please check credentials.');
                    btn.disabled = false;
                    btn.innerText = originalBtnText;
                }
            } catch (err) {
                console.error(err);
                showAlert('Server connection error. Please verify the application is running.');
                btn.disabled = false;
                btn.innerText = originalBtnText;
            }
        }

        /* HANDLER: NEW CUSTOMER REGISTRATION */
        async function handleRegisterSubmit(e) {
            e.preventDefault();
            hideAlert();

            const fullName = document.getElementById('regFullName').value.trim();
            const username = document.getElementById('regUsername').value.trim();
            const password = document.getElementById('regPassword').value.trim();
            const email = document.getElementById('regEmail').value.trim();
            const phone = document.getElementById('regPhone').value.trim();
            const address = document.getElementById('regAddress').value.trim();
            const btn = document.getElementById('regSubmitBtn');

            if (!fullName || !username || !password) {
                showAlert('Full Name, Username, and Password are required.');
                return;
            }

            btn.disabled = true;
            btn.innerText = 'Creating account...';

            try {
                const params = new URLSearchParams();
                params.append('action', 'register');
                params.append('fullName', fullName);
                params.append('username', username);
                params.append('password', password);
                params.append('email', email);
                params.append('phone', phone);
                params.append('address', address);

                const res = await fetch('auth', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                    body: params.toString()
                });
                const data = await res.json();

                if (data.success) {
                    showAlert(data.message || 'Registration successful! Opening store...', true);
                    setTimeout(() => {
                        window.location.href = 'index.jsp';
                    }, 700);
                } else {
                    showAlert(data.message || 'Registration failed.');
                    btn.disabled = false;
                    btn.innerText = 'Create Account & Start Shopping →';
                }
            } catch (err) {
                console.error(err);
                showAlert('Server connection error. Please try again.');
                btn.disabled = false;
                btn.innerText = 'Create Account & Start Shopping →';
            }
        }

        /* HANDLER: FORGOT PASSWORD DEMO FILLER */
        function fillForgotDemo() {
            const idInput = document.getElementById('forgotIdentifier');
            const secInput = document.getElementById('forgotSecurity');
            const newPass = document.getElementById('forgotNewPass');
            const confPass = document.getElementById('forgotConfirmPass');
            if (idInput) idInput.value = 'customer';
            if (secInput) secInput.value = 'priya.sharma@example.com';
            if (newPass) newPass.value = 'customer123';
            if (confPass) confPass.value = 'customer123';
            verifyForgotAccount('customer');
        }

        /* REAL-TIME AJAX VERIFICATION OF CUSTOMER ACCOUNT */
        async function verifyForgotAccount(identifier) {
            const infoBox = document.getElementById('forgotAccountInfo');
            if (!infoBox) return;
            const val = (identifier || '').trim();
            if (!val) {
                infoBox.style.display = 'none';
                return;
            }

            try {
                const res = await fetch('auth?action=verifyUser&identifier=' + encodeURIComponent(val));
                const data = await res.json();
                if (data.success && data.found) {
                    infoBox.style.display = 'block';
                    infoBox.style.color = '#15803d';
                    infoBox.innerHTML = '✓ Account verified: <strong>' + data.fullName + '</strong> (Username: ' + data.username + ')';
                } else {
                    infoBox.style.display = 'block';
                    infoBox.style.color = '#dc2626';
                    infoBox.innerHTML = '⚠️ ' + (data.message || 'No registered customer account found.');
                }
            } catch (err) {
                // Ignore network check errors
            }
        }

        /* HANDLER: FORGOT PASSWORD FORM SUBMISSION */
        async function handleForgotPasswordSubmit(e) {
            e.preventDefault();
            hideAlert();

            const identifier = document.getElementById('forgotIdentifier').value.trim();
            const security = document.getElementById('forgotSecurity').value.trim();
            const newPass = document.getElementById('forgotNewPass').value.trim();
            const confPass = document.getElementById('forgotConfirmPass').value.trim();
            const btn = document.getElementById('forgotSubmitBtn');

            if (!identifier) {
                showAlert('Please enter your username or registered email.');
                return;
            }
            if (!newPass || newPass.length < 4) {
                showAlert('New password must be at least 4 characters long.');
                return;
            }
            if (newPass !== confPass) {
                showAlert('New password and confirmation password do not match.');
                return;
            }

            const originalText = btn.innerText;
            btn.disabled = true;
            btn.innerText = 'Resetting Password...';

            try {
                const params = new URLSearchParams();
                params.append('action', 'resetPassword');
                params.append('identifier', identifier);
                params.append('securityAnswer', security);
                params.append('newPassword', newPass);
                params.append('confirmPassword', confPass);

                const res = await fetch('auth', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                    body: params.toString()
                });
                const data = await res.json();

                if (data.success) {
                    showAlert(data.message || 'Password reset successfully! Returning to Customer Sign In...', true);
                    // Pre-fill the login form with username & new password
                    if (data.username) {
                        const loginUser = document.getElementById('loginUsername');
                        const loginPass = document.getElementById('loginPassword');
                        if (loginUser) loginUser.value = data.username;
                        if (loginPass) loginPass.value = newPass;
                    }
                    setTimeout(() => {
                        selectTab('login');
                        showAlert('Your password has been updated! Click "Sign In to Your Dashboard" below to continue.', true);
                    }, 1500);
                } else {
                    showAlert(data.message || 'Password reset failed. Please check your details.');
                    btn.disabled = false;
                    btn.innerText = originalText;
                }
            } catch (err) {
                console.error(err);
                showAlert('Server connection error. Please try again.');
                btn.disabled = false;
                btn.innerText = originalText;
            }
        }
    </script>
</body>
</html>
