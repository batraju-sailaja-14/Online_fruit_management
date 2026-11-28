/**
 * Online Fruit Shop Management System - Admin Dashboard Logic
 * Handles fruit catalog CRUD, pricing management, real-time stock monitoring,
 * customer order dispatching, and itemized customer purchase analytics per fruit.
 */

let adminFruits = [];
let adminOrders = [];
let adminFruitSales = {};
let currentModalPurchases = [];
let currentModalFruit = null;
let currentAdminUser = null;
let currentAdminPermissions = {
    canManageCatalog: true,
    canViewFinancials: true,
    canRestock: true,
    canDispatchOrders: true
};

document.addEventListener('DOMContentLoaded', () => {
    initAdmin();
});

async function initAdmin() {
    const isAuthed = await checkAdminAuth();
    if (isAuthed) {
        await loadAdminDashboard();
        setupAdminSearch();

        // Background real-time synchronization every 7 seconds
        setInterval(() => {
            if (document.visibilityState === 'visible') {
                loadStats();
                loadInventoryTable();
                loadOrdersTable();
            }
        }, 7000);

        window.addEventListener('focus', () => {
            loadStats();
            loadInventoryTable();
            loadOrdersTable();
        });
    }
}

async function checkAdminAuth() {
    try {
        const res = await fetch('auth?action=check');
        const data = await res.json();
        if (!data.loggedIn || !data.user || (data.user.role !== 'ADMIN' && data.user.role !== 'STAFF')) {
            window.location.href = 'login.jsp';
            return false;
        } else {
            closeModal('adminAuthModal');
            currentAdminUser = data.user;
            const isStaff = data.user.role === 'STAFF';
            currentAdminPermissions = {
                canManageCatalog: !isStaff,
                canViewFinancials: !isStaff,
                canRestock: true,
                canDispatchOrders: true
            };
            updateRoleUI(data.user);
            return true;
        }
    } catch (e) {
        console.error('Error checking admin auth:', e);
        window.location.href = 'login.jsp';
        return false;
    }
}

function updateRoleUI(user) {
    if (!user) return;
    const isStaff = user.role === 'STAFF';

    const adminName = document.getElementById('adminNameDisplay');
    if (adminName) {
        adminName.innerText = user.fullName;
    }

    const roleBadge = document.getElementById('adminRoleBadge');
    if (roleBadge) {
        roleBadge.innerText = isStaff ? 'STAFF' : 'ADMIN';
        roleBadge.style.background = isStaff ? '#e0e7ff' : '#dcfce7';
        roleBadge.style.color = isStaff ? '#3730a3' : '#15803d';
    }

    const banner = document.getElementById('rolePermissionBanner');
    const roleIcon = document.getElementById('roleBadgeIcon');
    const roleTitle = document.getElementById('roleTitle');
    const rolePill = document.getElementById('rolePill');
    const roleDesc = document.getElementById('roleDesc');
    const pills = document.getElementById('roleCapabilitiesPills');
    const addFruitBtn = document.getElementById('adminAddFruitBtn');

    // Header elements
    const portalIcon = document.getElementById('adminPortalIcon');
    const portalTitle = document.getElementById('adminPortalTitle');
    const portalSubtitle = document.getElementById('adminPortalSubtitle');

    // Matrix modal status
    const matrixRoleText = document.getElementById('matrixCurrentRoleText');
    const matrixUserName = document.getElementById('matrixCurrentUserName');
    const matrixBadge = document.getElementById('matrixCurrentRoleBadge');
    if (matrixUserName) matrixUserName.innerText = user.username || user.fullName;

    if (isStaff) {
        if (portalIcon) portalIcon.innerText = '📦';
        if (portalTitle) portalTitle.innerText = 'Fruit Shop Staff Operations & Dispatch Portal';
        if (portalSubtitle) portalSubtitle.innerText = 'Warehouse Inventory Restocking, Crate Packing & Order Fulfillment';

        if (matrixRoleText) matrixRoleText.innerHTML = '<span style="color: #6d28d9; font-weight: 800;">STORE STAFF</span>';
        if (matrixBadge) {
            matrixBadge.innerText = 'STAFF ROLE ACTIVE';
            matrixBadge.style.background = '#ede9fe';
            matrixBadge.style.color = '#5b21b6';
        }

        if (banner) {
            banner.style.background = '#faf5ff';
            banner.style.borderColor = '#ddd6fe';
        }
        if (roleIcon) roleIcon.innerText = '📦';
        if (roleTitle) roleTitle.innerText = 'Store Floor Staff Operations & Dispatch';
        if (rolePill) {
            rolePill.innerText = 'STORE STAFF';
            rolePill.style.background = '#ede9fe';
            rolePill.style.color = '#6d28d9';
        }
        if (roleDesc) {
            roleDesc.innerHTML = '<strong>Operational warehouse mode active:</strong> Authorized to restock incoming fruit crates in kg, inspect buyer customer lists &amp; dispatch orders. <span style="color: #b91c1c;">Gross revenue figures and fruit catalog CRUD (add/edit/delete) are restricted to Administrators.</span>';
        }
        if (pills) {
            pills.innerHTML = `
                <span style="background: #ecfdf5; color: #065f46; font-size: 0.73rem; padding: 3px 8px; border-radius: 6px; font-weight: 700;">✓ Restock Fruit Crates</span>
                <span style="background: #eff6ff; color: #1e40af; font-size: 0.73rem; padding: 3px 8px; border-radius: 6px; font-weight: 700;">✓ Dispatch Orders</span>
                <span style="background: #faf5ff; color: #6b21a8; font-size: 0.73rem; padding: 3px 8px; border-radius: 6px; font-weight: 700;">✓ Inspect Packing Lists</span>
                <span style="background: #fef2f2; color: #991b1b; font-size: 0.73rem; padding: 3px 8px; border-radius: 6px; font-weight: 700;">🔒 Revenue Confidential</span>
                <span style="background: #fef2f2; color: #991b1b; font-size: 0.73rem; padding: 3px 8px; border-radius: 6px; font-weight: 700;">🔒 Catalog Locked</span>
            `;
        }
        if (addFruitBtn) {
            addFruitBtn.style.opacity = '0.7';
            addFruitBtn.style.background = '#94a3b8';
            addFruitBtn.style.cursor = 'not-allowed';
            addFruitBtn.innerText = '🔒 Add Fruit (Admin Only)';
            addFruitBtn.title = 'Access Restricted: Only Store Administrators can add new fruit varieties.';
        }
    } else {
        if (portalIcon) portalIcon.innerText = '👑';
        if (portalTitle) portalTitle.innerText = 'Fruit Shop Administrator Master Portal';
        if (portalSubtitle) portalSubtitle.innerText = 'Full Catalog CRUD, Pricing, Order Dispatch & Revenue KPIs';

        if (matrixRoleText) matrixRoleText.innerHTML = '<span style="color: #15803d; font-weight: 800;">STORE ADMINISTRATOR</span>';
        if (matrixBadge) {
            matrixBadge.innerText = 'MASTER ADMIN ACTIVE';
            matrixBadge.style.background = '#dcfce7';
            matrixBadge.style.color = '#15803d';
        }

        if (banner) {
            banner.style.background = '#ffffff';
            banner.style.borderColor = '#e2e8f0';
        }
        if (roleIcon) roleIcon.innerText = '🛡️';
        if (roleTitle) roleTitle.innerText = 'Administrator Master Portal';
        if (rolePill) {
            rolePill.innerText = 'MASTER ADMIN';
            rolePill.style.background = '#dcfce7';
            rolePill.style.color = '#15803d';
        }
        if (roleDesc) {
            roleDesc.innerHTML = '<strong>Executive privileges active:</strong> Full fruit catalog CRUD, pricing per kg configuration, real-time revenue analytics, crate restocking &amp; customer order dispatch.';
        }
        if (pills) {
            pills.innerHTML = `
                <span style="background: #ecfdf5; color: #065f46; font-size: 0.73rem; padding: 3px 8px; border-radius: 6px; font-weight: 700;">✓ Full Catalog CRUD</span>
                <span style="background: #fef3c7; color: #92400e; font-size: 0.73rem; padding: 3px 8px; border-radius: 6px; font-weight: 700;">✓ Sales Revenue KPIs</span>
                <span style="background: #eff6ff; color: #1e40af; font-size: 0.73rem; padding: 3px 8px; border-radius: 6px; font-weight: 700;">✓ Order Dispatch</span>
                <span style="background: #ecfdf5; color: #065f46; font-size: 0.73rem; padding: 3px 8px; border-radius: 6px; font-weight: 700;">✓ Inventory Restock</span>
            `;
        }
        if (addFruitBtn) {
            addFruitBtn.style.opacity = '1';
            addFruitBtn.style.background = '';
            addFruitBtn.style.cursor = 'pointer';
            addFruitBtn.innerText = '+ Add New Fruit';
            addFruitBtn.title = 'Add a new fruit variety to catalog';
        }
    }
}

function fillAdminDemoCreds() {
    document.getElementById('adminLoginUsername').value = 'admin';
    document.getElementById('adminLoginPassword').value = 'admin123';
}

async function handleAdminLoginSubmit(e) {
    e.preventDefault();
    const alertBox = document.getElementById('adminLoginAlert');
    alertBox.style.display = 'none';

    const username = document.getElementById('adminLoginUsername').value.trim();
    const password = document.getElementById('adminLoginPassword').value.trim();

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

        if (data.success && data.user && (data.user.role === 'ADMIN' || data.user.role === 'STAFF')) {
            closeModal('adminAuthModal');
            currentAdminUser = data.user;
            const isStaff = data.user.role === 'STAFF';
            currentAdminPermissions = {
                canManageCatalog: !isStaff,
                canViewFinancials: !isStaff,
                canRestock: true,
                canDispatchOrders: true
            };
            updateRoleUI(data.user);
            await loadAdminDashboard();
            setupAdminSearch();
        } else if (data.success && data.user) {
            alertBox.innerText = 'Account logged in as Customer. Administrative or Staff privileges required.';
            alertBox.style.display = 'block';
        } else {
            alertBox.innerText = data.message || 'Invalid username or password.';
            alertBox.style.display = 'block';
        }
    } catch (err) {
        console.error(err);
        alertBox.innerText = 'Error connecting to authentication server.';
        alertBox.style.display = 'block';
    }
}

async function logoutUser() {
    try {
        await fetch('auth?action=logout');
        window.location.href = 'login.jsp';
    } catch (e) {
        console.error(e);
        window.location.href = 'login.jsp';
    }
}

/* ==========================================================================
   DASHBOARD DATA LOADER
   ========================================================================== */
async function loadAdminDashboard() {
    await Promise.all([
        loadStats(),
        loadInventoryTable(),
        loadOrdersTable()
    ]);
}

async function loadStats() {
    try {
        const res = await fetch('admin-stats');
        const data = await res.json();
        if (data.success) {
            if (data.canManageCatalog !== undefined) {
                currentAdminPermissions.canManageCatalog = data.canManageCatalog;
            }
            if (data.canViewFinancials !== undefined) {
                currentAdminPermissions.canViewFinancials = data.canViewFinancials;
            }

            document.getElementById('kpiFruitsCount').innerText = data.totalFruits;
            document.getElementById('kpiStockKg').innerText = `${data.totalStockKg} kg`;

            const revTitle = document.getElementById('revenueKpiTitle');
            const revKpi = document.getElementById('kpiRevenue');
            if (currentAdminPermissions.canViewFinancials && data.totalRevenue >= 0) {
                if (revTitle) revTitle.innerText = 'Total Sales Revenue';
                if (revKpi) revKpi.innerText = `₹${data.totalRevenue.toFixed(2)}`;
            } else {
                if (revTitle) revTitle.innerText = 'Sales Revenue (Confidential)';
                if (revKpi) revKpi.innerHTML = '<span style="font-size: 0.92rem; color: #64748b; font-weight: 700;">🔒 Staff Restricted</span>';
            }

            document.getElementById('kpiOrdersCount').innerText = data.totalOrders;

            // Map of fruitId -> totalKgSold
            adminFruitSales = data.fruitSales || {};

            // Render Low Stock Alert Banner (< 15 kg)
            const banner = document.getElementById('lowStockBanner');
            const chipsContainer = document.getElementById('lowStockChipsContainer');
            if (data.lowStockFruits && data.lowStockFruits.length > 0) {
                banner.style.display = 'flex';
                chipsContainer.innerHTML = data.lowStockFruits.map(f => `
                    <div class="low-stock-chip">
                        <span><strong>${escapeHtml(f.name)}</strong>: ${f.stockKg} kg left</span>
                        <button onclick="promptRestock(${f.id}, '${escapeHtml(f.name)}')" style="background: #ea580c; color: white; border: none; padding: 2px 8px; border-radius: 4px; font-size: 0.72rem; cursor: pointer; font-weight: 700;">+ Restock</button>
                    </div>
                `).join('');
            } else {
                banner.style.display = 'none';
            }
        }
    } catch (e) {
        console.error('Error loading admin stats:', e);
    }
}

/* ==========================================================================
   FRUIT INVENTORY MANAGEMENT
   ========================================================================== */
async function loadInventoryTable() {
    try {
        const res = await fetch('fruits?action=list');
        const data = await res.json();
        if (data.success && data.fruits) {
            adminFruits = data.fruits;
            renderInventoryTable(adminFruits);
        }
    } catch (e) {
        console.error(e);
    }
}

function renderInventoryTable(fruits) {
    const tbody = document.getElementById('adminInventoryTbody');
    if (!tbody) return;

    if (fruits.length === 0) {
        tbody.innerHTML = `<tr><td colspan="6" style="text-align: center; padding: 2.5rem; color: #64748b;">No fruit varieties matching the filter.</td></tr>`;
        return;
    }

    tbody.innerHTML = fruits.map(f => {
        let stockBadge = `<span class="badge-stock stock-in" style="font-size: 0.75rem;">${f.stockKg} kg</span>`;
        if (f.stockKg <= 0) {
            stockBadge = `<span class="badge-stock stock-out" style="font-size: 0.75rem;">0 kg (Out of Stock)</span>`;
        } else if (f.stockKg < 15) {
            stockBadge = `<span class="badge-stock stock-low" style="font-size: 0.75rem;">${f.stockKg} kg (Low)</span>`;
        }

        const soldKg = adminFruitSales[f.id] || 0.0;
        const soldBadge = `<span class="weight-sold-badge" onclick="openFruitPurchasesModal(${f.id})" style="cursor: pointer;" title="Click to view itemized customer purchases">${soldKg.toFixed(1)} kg sold</span>`;

        let editBtn = '';
        let deleteBtn = '';
        if (currentAdminPermissions.canManageCatalog) {
            editBtn = `<button class="btn-action-sm btn-action-edit" onclick="openEditFruitModal(${f.id})">Edit</button>`;
            deleteBtn = `<button class="btn-action-sm btn-action-delete" onclick="deleteFruit(${f.id}, '${escapeHtml(f.name)}')">Delete</button>`;
        } else {
            editBtn = `<button class="btn-action-sm" style="background: #f1f5f9; color: #94a3b8; cursor: not-allowed; border: 1px solid #e2e8f0;" disabled title="Staff cannot edit fruit pricing or specs (Admin only)">🔒 Edit</button>`;
            deleteBtn = `<button class="btn-action-sm" style="background: #f1f5f9; color: #94a3b8; cursor: not-allowed; border: 1px solid #e2e8f0;" disabled title="Staff cannot delete fruits from catalog (Admin only)">🔒 Delete</button>`;
        }

        return `
            <tr>
                <td class="clickable-fruit-cell" onclick="openFruitPurchasesModal(${f.id})" title="Click to inspect customer purchases for this fruit">
                    <div style="display: flex; align-items: center;">
                        <img src="${escapeHtml(f.imageUrl)}" alt="${escapeHtml(f.name)}" class="table-fruit-thumb" onerror="this.src='https://images.unsplash.com/photo-1619566636858-adf3ef46400b?auto=format&fit=crop&w=600&q=80'">
                        <div>
                            <div class="fruit-title-link" style="font-weight: 700;">${escapeHtml(f.name)}</div>
                            <div style="font-size: 0.76rem; color: #64748b;">ID: #${f.id} • ${escapeHtml(f.origin || 'Farm')}</div>
                        </div>
                    </div>
                </td>
                <td><span style="font-weight: 600; background: #f1f5f9; padding: 3px 8px; border-radius: 6px; font-size: 0.8rem;">${escapeHtml(f.category)}</span></td>
                <td><strong style="color: #15803d; font-size: 1rem;">₹${f.pricePerKg.toFixed(2)}</strong> <span style="font-size: 0.78rem; color: #64748b;">/ kg</span></td>
                <td>${stockBadge}</td>
                <td>${soldBadge}</td>
                <td>
                    <div class="action-btns-group">
                        <button class="btn-action-sm btn-action-buyers" onclick="openFruitPurchasesModal(${f.id})" title="View customers who bought this fruit">
                            👥 Buyers
                        </button>
                        ${editBtn}
                        <button class="btn-action-sm btn-action-restock" onclick="promptRestock(${f.id}, '${escapeHtml(f.name)}')">
                            + Restock
                        </button>
                        ${deleteBtn}
                    </div>
                </td>
            </tr>
        `;
    }).join('');
}

function setupAdminSearch() {
    const input = document.getElementById('adminInventorySearch');
    if (input) {
        input.addEventListener('input', (e) => {
            const term = e.target.value.toLowerCase().trim();
            const filtered = adminFruits.filter(f =>
                f.name.toLowerCase().includes(term) ||
                f.category.toLowerCase().includes(term) ||
                (f.origin && f.origin.toLowerCase().includes(term))
            );
            renderInventoryTable(filtered);
        });
    }

    const orderSearch = document.getElementById('adminOrderSearch');
    if (orderSearch) {
        orderSearch.addEventListener('input', (e) => {
            const term = e.target.value.toLowerCase().trim();
            const filtered = adminOrders.filter(o =>
                o.customerName.toLowerCase().includes(term) ||
                o.customerPhone.includes(term) ||
                o.id.toString().includes(term) ||
                o.status.toLowerCase().includes(term)
            );
            renderOrdersTable(filtered);
        });
    }
}

/* ==========================================================================
   CUSTOMER PURCHASES ANALYTICS PER FRUIT (NEW REQUIREMENT)
   ========================================================================== */
async function openFruitPurchasesModal(fruitId) {
    try {
        const res = await fetch(`admin-stats?action=fruitPurchases&fruitId=${fruitId}`);
        const data = await res.json();

        if (!data.success || !data.fruit) {
            alert(data.message || 'Unable to load fruit purchase records');
            return;
        }

        currentModalFruit = data.fruit;
        currentModalPurchases = data.purchases || [];

        // Fill Header
        document.getElementById('buyerModalFruitImg').src = data.fruit.imageUrl || 'https://images.unsplash.com/photo-1619566636858-adf3ef46400b?auto=format&fit=crop&w=600&q=80';
        document.getElementById('buyerModalFruitName').innerText = data.fruit.name;
        document.getElementById('buyerModalFruitCategory').innerText = data.fruit.category;
        document.getElementById('buyerModalFruitOrigin').innerText = `${data.fruit.origin || 'Farm Direct'} • GI Geographic Origin`;

        // Fill KPI Stats Strip
        document.getElementById('buyerModalTotalKg').innerText = `${data.totalKgSold.toFixed(1)} kg`;
        document.getElementById('buyerModalTotalRev').innerText = currentAdminPermissions.canViewFinancials ? `₹${data.totalRevenue.toFixed(2)}` : '🔒 Admin Only';
        document.getElementById('buyerModalOrdersCount').innerText = `${data.totalOrders} orders`;
        document.getElementById('buyerModalCustomersCount').innerText = `${data.uniqueCustomers} buyers`;
        document.getElementById('buyerModalPriceKg').innerText = `₹${data.fruit.pricePerKg.toFixed(2)}/kg`;
        document.getElementById('buyerModalStockKg').innerText = `${data.fruit.stockKg.toFixed(1)} kg`;

        // Reset search field
        const searchInput = document.getElementById('buyerModalSearch');
        if (searchInput) searchInput.value = '';

        // Render Table
        renderBuyerRecords(currentModalPurchases);

        // Open Modal
        openModal('fruitPurchasesModal');
    } catch (e) {
        console.error('Error opening fruit purchases modal:', e);
        alert('Failed to fetch fruit purchase records.');
    }
}

function renderBuyerRecords(purchases) {
    const tbody = document.getElementById('buyerModalTbody');
    if (!tbody) return;

    if (!purchases || purchases.length === 0) {
        tbody.innerHTML = `
            <tr>
                <td colspan="7" style="text-align: center; padding: 2.5rem 1rem; color: #64748b;">
                    <div style="font-size: 2rem; margin-bottom: 0.5rem;">🧺</div>
                    <div style="font-weight: 700; color: #334155; font-size: 1rem;">No Customer Purchases Recorded Yet</div>
                    <div style="font-size: 0.8rem; color: #94a3b8; margin-top: 0.25rem;">
                        Total sold for this fruit is currently 0.0 kg. As soon as customers checkout, their names, quantities, and order details will appear here automatically.
                    </div>
                </td>
            </tr>
        `;
        return;
    }

    tbody.innerHTML = purchases.map(p => {
        const initials = p.customerName ? p.customerName.split(' ').map(n => n[0]).join('').substring(0, 2).toUpperCase() : 'CU';

        let statusBadge = '<span style="background: #e0f2fe; color: #0369a1; padding: 3px 8px; border-radius: 6px; font-size: 0.75rem; font-weight: 700;">' + escapeHtml(p.orderStatus) + '</span>';
        if (p.orderStatus === 'Delivered') {
            statusBadge = '<span style="background: #dcfce7; color: #15803d; padding: 3px 8px; border-radius: 6px; font-size: 0.75rem; font-weight: 700;">Delivered</span>';
        } else if (p.orderStatus === 'Cancelled') {
            statusBadge = '<span style="background: #fee2e2; color: #b91c1c; padding: 3px 8px; border-radius: 6px; font-size: 0.75rem; font-weight: 700;">Cancelled</span>';
        }

        const priceDisplay = currentAdminPermissions.canViewFinancials ? `₹${p.pricePerKg.toFixed(2)}/kg` : '—';
        const totalDisplay = currentAdminPermissions.canViewFinancials ? `<strong style="color: #15803d; font-size: 0.95rem;">₹${p.itemTotal.toFixed(2)}</strong>` : '<span style="color: #94a3b8; font-size: 0.78rem; font-weight: 600;">🔒 Restricted</span>';

        return `
            <tr>
                <td>
                    <div style="display: flex; align-items: center;">
                        <div class="customer-avatar">${initials}</div>
                        <div>
                            <div style="font-weight: 700; color: #0f172a;">${escapeHtml(p.customerName)}</div>
                            <div style="font-size: 0.76rem; color: #64748b;">📞 ${escapeHtml(p.customerPhone)}</div>
                            <div style="font-size: 0.72rem; color: #94a3b8; max-width: 200px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis;" title="${escapeHtml(p.deliveryAddress)}">📍 ${escapeHtml(p.deliveryAddress)}</div>
                        </div>
                    </div>
                </td>
                <td>
                    <strong style="color: #2563eb;">#${p.orderId}</strong>
                    <div style="font-size: 0.72rem; color: #64748b;">${escapeHtml(p.paymentMethod)}</div>
                </td>
                <td>
                    <span class="weight-sold-badge">${p.weightKg.toFixed(1)} kg</span>
                </td>
                <td>
                    <span style="color: #475569; font-weight: 600;">${priceDisplay}</span>
                </td>
                <td>
                    ${totalDisplay}
                </td>
                <td>
                    <span style="font-size: 0.78rem; color: #475569;">${p.purchaseDate}</span>
                </td>
                <td>
                    ${statusBadge}
                </td>
            </tr>
        `;
    }).join('');
}

function filterBuyerRecords(query) {
    if (!currentModalPurchases) return;
    const q = query.toLowerCase().trim();
    if (!q) {
        renderBuyerRecords(currentModalPurchases);
        return;
    }
    const filtered = currentModalPurchases.filter(p =>
        (p.customerName && p.customerName.toLowerCase().includes(q)) ||
        (p.customerPhone && p.customerPhone.includes(q)) ||
        (p.orderId && p.orderId.toString().includes(q)) ||
        (p.deliveryAddress && p.deliveryAddress.toLowerCase().includes(q)) ||
        (p.orderStatus && p.orderStatus.toLowerCase().includes(q))
    );
    renderBuyerRecords(filtered);
}

/* ==========================================================================
   ORDERS MANAGEMENT
   ========================================================================== */
async function loadOrdersTable() {
    try {
        const res = await fetch('order?action=allOrders');
        const data = await res.json();
        if (data.success && data.orders) {
            adminOrders = data.orders;
            renderOrdersTable(adminOrders);
        }
    } catch (e) {
        console.error(e);
    }
}

function renderOrdersTable(orders) {
    const tbody = document.getElementById('adminOrdersTbody');
    if (!tbody) return;

    if (orders.length === 0) {
        tbody.innerHTML = `<tr><td colspan="7" style="text-align: center; padding: 2.5rem; color: #64748b;">No customer orders placed yet.</td></tr>`;
        return;
    }

    tbody.innerHTML = orders.map(o => {
        let itemsHtml = o.items ? o.items.map(i => `<span style="display: block; font-size: 0.8rem; margin-bottom: 2px;">• <strong>${escapeHtml(i.fruitName)}</strong>: ${i.weightKg} kg (₹${i.itemTotal.toFixed(2)})</span>`).join('') : '';

        return `
            <tr>
                <td><strong>#${o.id}</strong></td>
                <td>
                    <div style="font-weight: 700;">${escapeHtml(o.customerName)}</div>
                    <div style="font-size: 0.78rem; color: #64748b;">${escapeHtml(o.customerPhone)}</div>
                    <div style="font-size: 0.76rem; color: #94a3b8; max-width: 220px;">${escapeHtml(o.deliveryAddress)}</div>
                </td>
                <td>${itemsHtml}</td>
                <td><strong style="font-size: 1.05rem; color: #15803d;">₹${o.totalAmount.toFixed(2)}</strong><br><span style="font-size: 0.75rem; color: #64748b;">${escapeHtml(o.paymentMethod)}</span></td>
                <td><span style="font-size: 0.8rem; color: #475569;">${o.orderDate}</span></td>
                <td>
                    <select onchange="updateOrderStatus(${o.id}, this.value)" style="padding: 6px 10px; border-radius: 8px; border: 1.5px solid #cbd5e1; font-size: 0.82rem; font-weight: 700; background: white; cursor: pointer;">
                        <option value="Order Placed" ${o.status === 'Order Placed' ? 'selected' : ''}>Order Placed</option>
                        <option value="Confirmed" ${o.status === 'Confirmed' ? 'selected' : ''}>Confirmed</option>
                        <option value="Packed" ${o.status === 'Packed' ? 'selected' : ''}>Packed</option>
                        <option value="Out for Delivery" ${o.status === 'Out for Delivery' ? 'selected' : ''}>Out for Delivery</option>
                        <option value="Delivered" ${o.status === 'Delivered' ? 'selected' : ''}>Delivered</option>
                        <option value="Cancelled" ${o.status === 'Cancelled' ? 'selected' : ''}>Cancelled</option>
                    </select>
                </td>
            </tr>
        `;
    }).join('');
}

async function updateOrderStatus(orderId, newStatus) {
    try {
        const params = new URLSearchParams();
        params.append('action', 'updateStatus');
        params.append('orderId', orderId);
        params.append('status', newStatus);

        const res = await fetch('order', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: params.toString()
        });
        const data = await res.json();
        if (data.success) {
            alert(`Order #${orderId} status updated to: ${newStatus}`);
            await loadStats();
        } else {
            alert(data.message || 'Error updating order status');
        }
    } catch (e) {
        console.error(e);
    }
}

/* ==========================================================================
   FRUIT INVENTORY CRUD
   ========================================================================== */
function openAddFruitModal() {
    if (!currentAdminPermissions.canManageCatalog) {
        alert('Access Restricted: Only Administrators are permitted to add new fruit varieties to the catalog.');
        return;
    }
    document.getElementById('fruitModalTitle').innerText = 'Add New Fruit to Store';
    document.getElementById('fruitFormAction').value = 'add';
    document.getElementById('fruitFormId').value = '';

    document.getElementById('editFruitName').value = '';
    document.getElementById('editFruitCategory').value = 'Tropical';
    document.getElementById('editFruitPrice').value = '';
    document.getElementById('editFruitStock').value = '';
    document.getElementById('editFruitImg').value = '';
    document.getElementById('editFruitOrigin').value = '';
    document.getElementById('editFruitDesc').value = '';
    document.getElementById('editFruitNutrition').value = '';
    document.getElementById('editFruitBenefits').value = '';

    openModal('adminFruitModal');
}

function openEditFruitModal(fruitId) {
    if (!currentAdminPermissions.canManageCatalog) {
        alert('Access Restricted: Only Administrators are permitted to edit fruit pricing and catalog specifications.');
        return;
    }
    const f = adminFruits.find(item => item.id === fruitId);
    if (!f) return;

    document.getElementById('fruitModalTitle').innerText = `Edit Fruit: ${f.name}`;
    document.getElementById('fruitFormAction').value = 'update';
    document.getElementById('fruitFormId').value = f.id;

    document.getElementById('editFruitName').value = f.name;
    document.getElementById('editFruitCategory').value = f.category;
    document.getElementById('editFruitPrice').value = f.pricePerKg;
    document.getElementById('editFruitStock').value = f.stockKg;
    document.getElementById('editFruitImg').value = f.imageUrl;
    document.getElementById('editFruitOrigin').value = f.origin || '';
    document.getElementById('editFruitDesc').value = f.description || '';
    document.getElementById('editFruitNutrition').value = f.nutrition || '';
    document.getElementById('editFruitBenefits').value = f.benefits || '';

    openModal('adminFruitModal');
}

async function handleFruitFormSubmit(e) {
    e.preventDefault();
    if (!currentAdminPermissions.canManageCatalog) {
        alert('Access Denied: Catalog modifications are restricted to Administrators.');
        return;
    }
    const action = document.getElementById('fruitFormAction').value;
    const id = document.getElementById('fruitFormId').value;
    const name = document.getElementById('editFruitName').value.trim();
    const category = document.getElementById('editFruitCategory').value.trim();
    const pricePerKg = document.getElementById('editFruitPrice').value.trim();
    const stockKg = document.getElementById('editFruitStock').value.trim();
    const imageUrl = document.getElementById('editFruitImg').value.trim();
    const origin = document.getElementById('editFruitOrigin').value.trim();
    const description = document.getElementById('editFruitDesc').value.trim();
    const nutrition = document.getElementById('editFruitNutrition').value.trim();
    const benefits = document.getElementById('editFruitBenefits').value.trim();

    if (!name || !pricePerKg) {
        alert('Fruit name and price per kg are required.');
        return;
    }

    try {
        const params = new URLSearchParams();
        params.append('action', action);
        if (id) params.append('id', id);
        params.append('name', name);
        params.append('category', category);
        params.append('pricePerKg', pricePerKg);
        params.append('stockKg', stockKg || '0');
        params.append('imageUrl', imageUrl);
        params.append('origin', origin);
        params.append('description', description);
        params.append('nutrition', nutrition);
        params.append('benefits', benefits);

        const res = await fetch('fruits', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: params.toString()
        });
        const data = await res.json();
        if (data.success) {
            closeModal('adminFruitModal');
            alert(data.message);
            await loadAdminDashboard();
        } else {
            alert(data.message || 'Operation failed');
        }
    } catch (err) {
        console.error(err);
        alert('Server communication error');
    }
}

async function promptRestock(fruitId, fruitName) {
    const input = prompt(`Enter additional stock in KGs to restock "${fruitName}":`, "25.0");
    if (!input) return;
    const additionalKg = parseFloat(input);
    if (isNaN(additionalKg) || additionalKg <= 0) {
        alert('Please enter a valid positive number for kg.');
        return;
    }

    try {
        const params = new URLSearchParams();
        params.append('action', 'restock');
        params.append('id', fruitId);
        params.append('additionalKg', additionalKg);

        const res = await fetch('fruits', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: params.toString()
        });
        const data = await res.json();
        if (data.success) {
            alert(`Restocked ${additionalKg} kg of ${fruitName}!`);
            await loadAdminDashboard();
        } else {
            alert(data.message || 'Restock failed');
        }
    } catch (e) {
        console.error(e);
    }
}

async function deleteFruit(fruitId, fruitName) {
    if (!currentAdminPermissions.canManageCatalog) {
        alert('Access Restricted: Only Administrators are permitted to delete fruits from the catalog.');
        return;
    }
    if (!confirm(`Are you sure you want to permanently delete "${fruitName}" from the fruit catalog?`)) {
        return;
    }

    try {
        const params = new URLSearchParams();
        params.append('action', 'delete');
        params.append('id', fruitId);

        const res = await fetch('fruits', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: params.toString()
        });
        const data = await res.json();
        if (data.success) {
            alert(`Fruit "${fruitName}" deleted.`);
            await loadAdminDashboard();
        } else {
            alert(data.message || 'Failed to delete fruit');
        }
    } catch (e) {
        console.error(e);
    }
}

/* ==========================================================================
   MODAL HELPERS
   ========================================================================== */
function openModal(id) {
    const m = document.getElementById(id);
    if (m) m.classList.add('active');
}

function closeModal(id) {
    const m = document.getElementById(id);
    if (m) m.classList.remove('active');
}

function escapeHtml(text) {
    if (!text) return '';
    const map = { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#039;' };
    return text.toString().replace(/[&<>"']/g, m => map[m]);
}
