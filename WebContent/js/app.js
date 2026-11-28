/**
 * Online Fruit Shop Management System - Client Application Logic
 */

let allFruits = [];
let currentCategory = 'ALL';
let currentSort = 'default';
let activeUser = null;
let cartState = { itemCount: 0, items: [], subtotal: 0, discountAmount: 0, deliveryFee: 0, finalTotal: 0, totalWeightKg: 0 };
let cardWeights = {}; // fruitId -> weight in kg

document.addEventListener('DOMContentLoaded', () => {
    initApp();
});

async function initApp() {
    setupEventListeners();
    await checkCurrentUser();
    await loadFruits();
    await refreshCart();

    // Auto-polling for real-time stock sync with Oracle Database
    setInterval(() => {
        if (document.visibilityState === 'visible') {
            loadFruits(true);
        }
    }, 7000);

    window.addEventListener('focus', () => {
        loadFruits(true);
    });
}

/* ==========================================================================
   EVENT LISTENERS
   ========================================================================== */
function setupEventListeners() {
    // Search input
    const searchInput = document.getElementById('fruitSearchInput');
    const clearBtn = document.getElementById('searchClearBtn');
    if (searchInput) {
        searchInput.addEventListener('input', (e) => {
            const val = e.target.value.trim();
            if (clearBtn) clearBtn.style.display = val ? 'flex' : 'none';
            filterAndRenderFruits();
        });
    }

    if (clearBtn) {
        clearBtn.addEventListener('click', () => {
            searchInput.value = '';
            clearBtn.style.display = 'none';
            searchInput.focus();
            filterAndRenderFruits();
        });
    }

    // Sort select
    const sortSelect = document.getElementById('fruitSortSelect');
    if (sortSelect) {
        sortSelect.addEventListener('change', (e) => {
            currentSort = e.target.value;
            filterAndRenderFruits();
        });
    }

    // Category pills
    document.querySelectorAll('.category-pill').forEach(pill => {
        pill.addEventListener('click', (e) => {
            document.querySelectorAll('.category-pill').forEach(p => p.classList.remove('active'));
            e.currentTarget.classList.add('active');
            currentCategory = e.currentTarget.getAttribute('data-category');
            filterAndRenderFruits();
        });
    });

    // Payment cards selection
    document.querySelectorAll('.payment-card').forEach(card => {
        card.addEventListener('click', () => {
            document.querySelectorAll('.payment-card').forEach(c => c.classList.remove('active'));
            card.classList.add('active');
        });
    });
}

/* ==========================================================================
   FRUITS CATALOG & ACCESS
   ========================================================================== */
async function loadFruits(silent = false) {
    try {
        const res = await fetch('fruits?action=list');
        const data = await res.json();
        if (data && data.fruits) {
            allFruits = data.fruits;
            allFruits.forEach(f => {
                if (!cardWeights[f.id]) cardWeights[f.id] = 1.0;
            });
            filterAndRenderFruits();
        }
    } catch (err) {
        if (!silent) {
            console.error('Error fetching fruits:', err);
            showToast('Unable to load fruits from server. Retrying...', 'error');
        }
    }
}

function filterAndRenderFruits() {
    const searchInput = document.getElementById('fruitSearchInput');
    const query = searchInput ? searchInput.value.toLowerCase().trim() : '';

    let filtered = allFruits.filter(fruit => {
        const matchesCategory = (currentCategory === 'ALL' || fruit.category.toLowerCase() === currentCategory.toLowerCase());
        const matchesQuery = !query ||
            fruit.name.toLowerCase().includes(query) ||
            fruit.category.toLowerCase().includes(query) ||
            (fruit.origin && fruit.origin.toLowerCase().includes(query)) ||
            (fruit.description && fruit.description.toLowerCase().includes(query));
        return matchesCategory && matchesQuery;
    });

    // Sorting
    if (currentSort === 'price_asc') {
        filtered.sort((a, b) => a.pricePerKg - b.pricePerKg);
    } else if (currentSort === 'price_desc') {
        filtered.sort((a, b) => b.pricePerKg - a.pricePerKg);
    } else if (currentSort === 'name_asc') {
        filtered.sort((a, b) => a.name.localeCompare(b.name));
    } else if (currentSort === 'stock_desc') {
        filtered.sort((a, b) => b.stockKg - a.stockKg);
    }

    // Render count
    const countEl = document.getElementById('catalogCountDisplay');
    if (countEl) {
        countEl.innerHTML = `Showing <span>${filtered.length}</span> fresh fruits ${query ? `matching "${query}"` : ''}`;
    }

    renderFruitGrid(filtered);
}

function renderFruitGrid(fruits) {
    const grid = document.getElementById('fruitsGrid');
    if (!grid) return;

    if (fruits.length === 0) {
        grid.innerHTML = `
            <div style="grid-column: 1 / -1; text-align: center; padding: 4rem 1rem; background: white; border-radius: 20px; border: 1px solid #e2e8f0;">
                <div style="font-size: 3rem; margin-bottom: 1rem;">🍎🔍</div>
                <h3 style="font-family: 'Outfit', sans-serif; font-size: 1.5rem; margin-bottom: 0.5rem;">No fruits match your search</h3>
                <p style="color: #64748b; margin-bottom: 1.5rem;">Try adjusting your keyword or selecting a different category filter.</p>
                <button onclick="resetSearchAndFilter()" class="nav-btn nav-btn-primary" style="display: inline-flex;">View All Fruits</button>
            </div>
        `;
        return;
    }

    grid.innerHTML = fruits.map(f => {
        const weight = cardWeights[f.id] || 1.0;
        const isOutOfStock = f.stockKg <= 0;
        const isLowStock = f.stockKg > 0 && f.stockKg < 15;

        let stockClass = 'stock-in';
        let stockLabel = `🌿 In Stock: ${f.stockKg.toFixed(1)} kg`;
        if (isOutOfStock) {
            stockClass = 'stock-out';
            stockLabel = '🚫 Out of Stock';
        } else if (isLowStock) {
            stockClass = 'stock-low';
            stockLabel = `⚠️ Low Stock: ${f.stockKg.toFixed(1)} kg`;
        }

        const outOfStockOverlay = isOutOfStock
            ? `<div style="position: absolute; inset: 0; background: rgba(15, 23, 42, 0.55); backdrop-filter: blur(2px); display: flex; align-items: center; justify-content: center; z-index: 2;">
                 <span style="background: #dc2626; color: white; padding: 6px 14px; border-radius: 8px; font-weight: 800; font-size: 0.85rem; letter-spacing: 0.5px; box-shadow: 0 4px 12px rgba(0,0,0,0.35);">
                     OUT OF STOCK
                 </span>
               </div>`
            : '';

        const actionControls = isOutOfStock
            ? `<div class="fruit-card-actions">
                   <div class="weight-selector-inline" style="opacity: 0.45;">
                       <button class="weight-btn" disabled style="cursor: not-allowed;">−</button>
                       <span class="weight-display" style="color: #94a3b8;">0.0 kg</span>
                       <button class="weight-btn" disabled style="cursor: not-allowed;">+</button>
                   </div>
                   <button class="btn-add-cart" disabled style="background: #e2e8f0; color: #94a3b8; cursor: not-allowed; border: none; font-weight: 700;">
                       Out of Stock
                   </button>
               </div>`
            : `<div class="fruit-card-actions">
                   <div class="weight-selector-inline">
                       <button class="weight-btn" onclick="adjustCardWeight(${f.id}, -0.5, ${f.stockKg})">−</button>
                       <span class="weight-display" id="weight-disp-${f.id}">${weight.toFixed(1)} kg</span>
                       <button class="weight-btn" onclick="adjustCardWeight(${f.id}, 0.5, ${f.stockKg})">+</button>
                   </div>
                   <button class="btn-add-cart" onclick="addCardToCart(${f.id})">
                       <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><circle cx="9" cy="21" r="1"/><circle cx="20" cy="21" r="1"/><path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"/></svg>
                       Add
                   </button>
               </div>`;

        return `
            <div class="fruit-card ${isOutOfStock ? 'card-out-of-stock' : ''}" id="fruit-card-${f.id}">
                <div class="fruit-img-container" style="position: relative;">
                    ${outOfStockOverlay}
                    <img src="${escapeHtml(f.imageUrl)}" alt="${escapeHtml(f.name)}" class="fruit-img" loading="lazy" onerror="this.src='https://images.unsplash.com/photo-1619566636858-adf3ef46400b?auto=format&fit=crop&w=600&q=80'" style="${isOutOfStock ? 'filter: grayscale(40%);' : ''}">
                    <div class="fruit-badges-top" style="z-index: 3;">
                        <span class="badge-category">${escapeHtml(f.category)}</span>
                        <span class="badge-stock ${stockClass}">${stockLabel}</span>
                    </div>
                </div>

                <div class="fruit-card-body">
                    <div class="fruit-origin">
                        <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"/><circle cx="12" cy="10" r="3"/></svg>
                        ${escapeHtml(f.origin || 'Farm Fresh')}
                    </div>

                    <h3 class="fruit-name" title="${escapeHtml(f.name)}">${escapeHtml(f.name)}</h3>
                    <p class="fruit-desc-brief">${escapeHtml(f.description || 'Delicious, premium grade natural fruit harvested at peak maturity.')}</p>

                    <div class="fruit-price-row">
                        <span class="price-currency">₹</span>
                        <span class="price-amount">${f.pricePerKg.toFixed(2)}</span>
                        <span class="price-unit">per kg</span>
                    </div>

                    ${actionControls}

                    <button class="btn-view-access" onclick="openFruitDetailModal(${f.id})">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><path d="M12 16v-4"/><path d="M12 8h.01"/></svg>
                        Inspect Fruit Access & Specs
                    </button>
                </div>
            </div>
        `;
    }).join('');
}

function resetSearchAndFilter() {
    const searchInput = document.getElementById('fruitSearchInput');
    if (searchInput) searchInput.value = '';
    const clearBtn = document.getElementById('searchClearBtn');
    if (clearBtn) clearBtn.style.display = 'none';

    document.querySelectorAll('.category-pill').forEach(p => p.classList.remove('active'));
    const allPill = document.querySelector('.category-pill[data-category="ALL"]');
    if (allPill) allPill.classList.add('active');
    currentCategory = 'ALL';

    filterAndRenderFruits();
}

function adjustCardWeight(fruitId, delta, maxStock) {
    let current = cardWeights[fruitId] || 1.0;
    let next = current + delta;
    if (next < 0.5) next = 0.5;
    if (next > maxStock) {
        next = maxStock;
        showToast(`Maximum stock limit reached (${maxStock} kg)`, 'error');
    }
    cardWeights[fruitId] = Math.round(next * 10) / 10;
    const disp = document.getElementById(`weight-disp-${fruitId}`);
    if (disp) disp.innerText = `${cardWeights[fruitId].toFixed(1)} kg`;
}

async function addCardToCart(fruitId) {
    const weight = cardWeights[fruitId] || 1.0;
    await addToCart(fruitId, weight);
}

/* ==========================================================================
   FRUIT DETAIL / ACCESS MODAL
   ========================================================================== */
let modalSelectedWeight = 1.0;
let modalFruit = null;

async function openFruitDetailModal(fruitId) {
    try {
        const res = await fetch(`fruits?action=detail&id=${fruitId}`);
        const data = await res.json();
        if (data.success && data.fruit) {
            modalFruit = data.fruit;
            modalSelectedWeight = 1.0;

            document.getElementById('modalFruitName').innerText = modalFruit.name;
            document.getElementById('modalFruitImg').src = modalFruit.imageUrl;
            document.getElementById('modalFruitCategory').innerText = modalFruit.category;
            document.getElementById('modalFruitOrigin').innerText = modalFruit.origin || 'Organic Certified Farms';
            document.getElementById('modalFruitPrice').innerText = `₹${modalFruit.pricePerKg.toFixed(2)} / kg`;
            document.getElementById('modalFruitStock').innerText = `${modalFruit.stockKg} kg Available`;
            document.getElementById('modalFruitDesc').innerText = modalFruit.description || 'Premium grade farm-fresh fruit.';
            document.getElementById('modalFruitNutrition').innerText = modalFruit.nutrition || 'Rich in natural vitamins, dietary fiber, and essential minerals.';
            document.getElementById('modalFruitBenefits').innerText = modalFruit.benefits || 'Promotes holistic wellness, digestion, and active immunity.';

            updateModalWeightChips();
            openModal('fruitDetailModal');
        } else {
            showToast('Fruit details unavailable.', 'error');
        }
    } catch (e) {
        console.error(e);
        showToast('Error fetching fruit specifications.', 'error');
    }
}

function selectModalPresetWeight(wt) {
    if (!modalFruit) return;
    if (wt > modalFruit.stockKg) {
        modalSelectedWeight = modalFruit.stockKg;
        showToast(`Stock capped at ${modalFruit.stockKg} kg`, 'error');
    } else {
        modalSelectedWeight = wt;
    }
    updateModalWeightChips();
}

function updateModalWeightChips() {
    document.querySelectorAll('.preset-chip').forEach(chip => {
        const wt = parseFloat(chip.getAttribute('data-weight'));
        if (wt === modalSelectedWeight) {
            chip.classList.add('active');
        } else {
            chip.classList.remove('active');
        }
    });

    const totalCalculated = modalFruit ? (modalSelectedWeight * modalFruit.pricePerKg).toFixed(2) : '0.00';
    const btn = document.getElementById('modalAddToCartBtn');
    if (btn) {
        btn.innerHTML = `Add ${modalSelectedWeight.toFixed(1)} kg to Cart (₹${totalCalculated})`;
        btn.disabled = modalFruit && modalFruit.stockKg <= 0;
    }
}

async function addModalFruitToCart() {
    if (!modalFruit) return;
    await addToCart(modalFruit.id, modalSelectedWeight);
    closeModal('fruitDetailModal');
}

/* ==========================================================================
   CART OPERATIONS
   ========================================================================== */
async function addToCart(fruitId, weightKg) {
    try {
        const params = new URLSearchParams();
        params.append('action', 'add');
        params.append('fruitId', fruitId);
        params.append('weightKg', weightKg);

        const res = await fetch('cart', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: params.toString()
        });
        const data = await res.json();
        if (data.success) {
            cartState = data.cart;
            updateCartBadge();
            showToast(data.message, 'success');
        } else {
            showToast(data.message, 'error');
        }
    } catch (e) {
        console.error(e);
        showToast('Failed to add fruit to cart.', 'error');
    }
}

async function refreshCart() {
    try {
        const res = await fetch('cart');
        const data = await res.json();
        if (data && data.success && data.cart) {
            cartState = data.cart;
            updateCartBadge();
        }
    } catch (e) {
        console.error('Error refreshing cart:', e);
    }
}

function updateCartBadge() {
    const badge = document.getElementById('navCartBadge');
    if (badge) {
        badge.innerText = cartState.itemCount;
    }
}

function openCartModal() {
    renderCartModal();
    openModal('cartModal');
}

function renderCartModal() {
    const container = document.getElementById('cartItemsContainer');
    const billContainer = document.getElementById('cartBillContainer');
    const checkoutBtn = document.getElementById('cartProceedCheckoutBtn');

    if (!container || !billContainer) return;

    if (!cartState.items || cartState.items.length === 0) {
        container.innerHTML = `
            <div style="text-align: center; padding: 2.5rem 1rem;">
                <div style="font-size: 3rem; margin-bottom: 0.5rem;">🧺</div>
                <h4 style="font-size: 1.25rem; font-family: 'Outfit', sans-serif;">Your fruit basket is empty</h4>
                <p style="color: #64748b; font-size: 0.88rem; margin-top: 0.35rem;">Browse our farm-fresh catalog and add crisp fruits priced in kgs!</p>
            </div>
        `;
        billContainer.style.display = 'none';
        if (checkoutBtn) checkoutBtn.style.display = 'none';
        return;
    }

    billContainer.style.display = 'block';
    if (checkoutBtn) checkoutBtn.style.display = 'flex';

    container.innerHTML = cartState.items.map(item => `
        <div class="cart-item-row">
            <img src="${escapeHtml(item.fruit.imageUrl)}" alt="${escapeHtml(item.fruit.name)}" class="cart-item-img" onerror="this.src='https://images.unsplash.com/photo-1619566636858-adf3ef46400b?auto=format&fit=crop&w=600&q=80'">
            <div class="cart-item-info">
                <h4>${escapeHtml(item.fruit.name)}</h4>
                <div class="cart-item-rate">₹${item.fruit.pricePerKg.toFixed(2)} / kg</div>
            </div>
            <div class="cart-item-stepper">
                <button onclick="updateCartItemWeight(${item.fruit.id}, ${Math.max(0, item.weightKg - 0.5)})">−</button>
                <span style="font-size: 0.84rem; font-weight: 700; min-width: 44px; text-align: center;">${item.weightKg.toFixed(1)} kg</span>
                <button onclick="updateCartItemWeight(${item.fruit.id}, ${item.weightKg + 0.5})">+</button>
            </div>
            <div style="text-align: right;">
                <div class="cart-item-total">₹${item.itemTotal.toFixed(2)}</div>
                <button onclick="removeCartItem(${item.fruit.id})" style="background: none; border: none; color: #ef4444; font-size: 0.76rem; font-weight: 700; cursor: pointer; margin-top: 0.2rem;">Remove</button>
            </div>
        </div>
    `).join('');

    // Update bill
    document.getElementById('billTotalWeight').innerText = `${cartState.totalWeightKg.toFixed(1)} kg`;
    document.getElementById('billSubtotal').innerText = `₹${cartState.subtotal.toFixed(2)}`;
    document.getElementById('billDeliveryFee').innerText = cartState.deliveryFee === 0 ? 'FREE' : `₹${cartState.deliveryFee.toFixed(2)}`;
    
    const discountRow = document.getElementById('billDiscountRow');
    if (cartState.discountAmount > 0) {
        discountRow.style.display = 'flex';
        document.getElementById('billDiscountAmount').innerText = `-₹${cartState.discountAmount.toFixed(2)} (${cartState.couponCode})`;
    } else {
        discountRow.style.display = 'none';
    }

    document.getElementById('billGrandTotal').innerText = `₹${cartState.finalTotal.toFixed(2)}`;
}

async function updateCartItemWeight(fruitId, newWeight) {
    try {
        const params = new URLSearchParams();
        params.append('action', 'update');
        params.append('fruitId', fruitId);
        params.append('weightKg', newWeight);

        const res = await fetch('cart', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: params.toString()
        });
        const data = await res.json();
        if (data.success) {
            cartState = data.cart;
            updateCartBadge();
            renderCartModal();
        }
    } catch (e) {
        console.error(e);
    }
}

async function removeCartItem(fruitId) {
    try {
        const params = new URLSearchParams();
        params.append('action', 'remove');
        params.append('fruitId', fruitId);

        const res = await fetch('cart', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: params.toString()
        });
        const data = await res.json();
        if (data.success) {
            cartState = data.cart;
            updateCartBadge();
            renderCartModal();
            showToast('Item removed from cart', 'success');
        }
    } catch (e) {
        console.error(e);
    }
}

async function applyCartCoupon() {
    const input = document.getElementById('cartCouponInput');
    const code = input ? input.value.trim() : '';
    if (!code) {
        showToast('Enter coupon code like FRUITFRESH or HEALTHY20', 'error');
        return;
    }

    try {
        const params = new URLSearchParams();
        params.append('action', 'coupon');
        params.append('code', code);

        const res = await fetch('cart', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: params.toString()
        });
        const data = await res.json();
        if (data.success) {
            cartState = data.cart;
            renderCartModal();
            showToast(data.message, 'success');
        } else {
            showToast(data.message, 'error');
        }
    } catch (e) {
        console.error(e);
    }
}

/* ==========================================================================
   CHECKOUT & PLACE ORDER
   ========================================================================== */
function proceedToCheckout() {
    closeModal('cartModal');

    // Prefill user details if available
    if (activeUser) {
        const nameInput = document.getElementById('orderCustName');
        const phoneInput = document.getElementById('orderCustPhone');
        const addrInput = document.getElementById('orderDeliveryAddr');
        if (nameInput) nameInput.value = activeUser.fullName || '';
        if (phoneInput) phoneInput.value = activeUser.phone || '';
        if (addrInput) addrInput.value = activeUser.address || '';
    }

    document.getElementById('checkoutFinalTotalDisplay').innerText = `₹${cartState.finalTotal.toFixed(2)}`;
    document.getElementById('checkoutWeightDisplay').innerText = `${cartState.totalWeightKg.toFixed(1)} kg`;
    openModal('checkoutModal');
}

async function submitOrder() {
    const name = document.getElementById('orderCustName').value.trim();
    const phone = document.getElementById('orderCustPhone').value.trim();
    const address = document.getElementById('orderDeliveryAddr').value.trim();
    const activePaymentCard = document.querySelector('.payment-card.active');
    const paymentMethod = activePaymentCard ? activePaymentCard.getAttribute('data-payment') : 'Cash on Delivery';

    if (!name || !phone || !address) {
        showToast('Please fill in recipient name, phone, and delivery address.', 'error');
        return;
    }

    try {
        const params = new URLSearchParams();
        params.append('action', 'checkout');
        params.append('customerName', name);
        params.append('customerPhone', phone);
        params.append('deliveryAddress', address);
        params.append('paymentMethod', paymentMethod);

        const res = await fetch('order', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: params.toString()
        });
        const data = await res.json();

        if (data.success && data.order) {
            closeModal('checkoutModal');
            cartState = { itemCount: 0, items: [], subtotal: 0, discountAmount: 0, deliveryFee: 0, finalTotal: 0, totalWeightKg: 0 };
            updateCartBadge();
            await loadFruits(); // Refresh live stock counts

            showOrderConfirmation(data.order);
        } else {
            showToast(data.message || 'Failed to place order.', 'error');
        }
    } catch (e) {
        console.error(e);
        showToast('Network error while placing order.', 'error');
    }
}

function showOrderConfirmation(order) {
    document.getElementById('confOrderId').innerText = `#${order.id}`;
    document.getElementById('confCustName').innerText = order.customerName;
    document.getElementById('confPhone').innerText = order.customerPhone;
    document.getElementById('confAddress').innerText = order.deliveryAddress;
    document.getElementById('confPayment').innerText = order.paymentMethod;
    document.getElementById('confTotal').innerText = `₹${order.totalAmount.toFixed(2)}`;

    const itemsTbody = document.getElementById('confItemsList');
    if (itemsTbody && order.items) {
        itemsTbody.innerHTML = order.items.map(it => `
            <tr>
                <td style="padding: 0.6rem 0; font-weight: 700;">${escapeHtml(it.fruitName)}</td>
                <td style="text-align: center; color: #475569;">${it.weightKg.toFixed(1)} kg</td>
                <td style="text-align: right; color: #475569;">₹${it.pricePerKg.toFixed(2)} / kg</td>
                <td style="text-align: right; font-weight: 800; color: #15803d;">₹${it.itemTotal.toFixed(2)}</td>
            </tr>
        `).join('');
    }

    openModal('orderSuccessModal');
}

/* ==========================================================================
   CUSTOMER ORDER HISTORY
   ========================================================================== */
async function openOrdersHistoryModal() {
    if (!activeUser) {
        openAuthModal();
        showToast('Please log in to view your orders.', 'error');
        return;
    }

    try {
        const res = await fetch('order?action=myOrders');
        const data = await res.json();
        const container = document.getElementById('ordersHistoryContainer');

        if (!data.orders || data.orders.length === 0) {
            container.innerHTML = `
                <div style="text-align: center; padding: 3rem 1rem;">
                    <div style="font-size: 2.5rem; margin-bottom: 0.5rem;">📦</div>
                    <h4 style="font-size: 1.2rem; font-family: 'Outfit', sans-serif;">No orders found yet</h4>
                    <p style="color: #64748b; font-size: 0.88rem;">Once you purchase fresh fruits, your order history will appear here.</p>
                </div>
            `;
        } else {
            container.innerHTML = data.orders.map(o => {
                let badgeClass = 'status-placed';
                if (o.status === 'Confirmed') badgeClass = 'status-confirmed';
                else if (o.status === 'Packed') badgeClass = 'status-packed';
                else if (o.status === 'Out for Delivery') badgeClass = 'status-out';
                else if (o.status === 'Delivered') badgeClass = 'status-delivered';
                else if (o.status === 'Cancelled') badgeClass = 'status-cancelled';

                const itemsSummary = o.items ? o.items.map(i => `${i.fruitName} (${i.weightKg} kg)`).join(', ') : '';

                return `
                    <div style="background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 12px; padding: 1.25rem; margin-bottom: 1rem;">
                        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 0.5rem;">
                            <div>
                                <span style="font-weight: 800; font-family: 'Outfit', sans-serif; font-size: 1.1rem;">Order #${o.id}</span>
                                <span style="font-size: 0.78rem; color: #64748b; margin-left: 0.5rem;">${o.orderDate}</span>
                            </div>
                            <span class="status-badge ${badgeClass}">${escapeHtml(o.status)}</span>
                        </div>
                        <div style="font-size: 0.84rem; color: #475569; margin-bottom: 0.5rem;">
                            <strong>Fruits:</strong> ${escapeHtml(itemsSummary)}
                        </div>
                        <div style="display: flex; justify-content: space-between; align-items: baseline; font-size: 0.88rem; border-top: 1px dashed #cbd5e1; padding-top: 0.5rem;">
                            <span style="color: #64748b;">Paid via <strong>${escapeHtml(o.paymentMethod)}</strong></span>
                            <span style="font-weight: 800; font-size: 1.1rem; color: #15803d;">₹${o.totalAmount.toFixed(2)}</span>
                        </div>
                    </div>
                `;
            }).join('');
        }

        openModal('ordersModal');
    } catch (e) {
        console.error(e);
        showToast('Failed to load orders.', 'error');
    }
}

/* ==========================================================================
   AUTHENTICATION
   ========================================================================== */
async function checkCurrentUser() {
    try {
        const res = await fetch('auth?action=check');
        const data = await res.json();
        if (data && data.loggedIn && data.user) {
            activeUser = data.user;
            updateUserUI();
        } else {
            activeUser = null;
            updateUserUI();
        }
    } catch (e) {
        console.error(e);
    }
}

function updateUserUI() {
    const userBtn = document.getElementById('navUserBtn');
    const adminLink = document.getElementById('navAdminLink');

    if (activeUser) {
        if (userBtn) {
            userBtn.innerHTML = `
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>
                ${escapeHtml(activeUser.fullName.split(' ')[0])} (${activeUser.role})
            `;
            userBtn.onclick = logoutUser;
            userBtn.title = 'Click to Logout';
        }
        if (adminLink) {
            adminLink.style.display = (activeUser.role === 'ADMIN' || activeUser.role === 'STAFF') ? 'inline-flex' : 'none';
            if (activeUser.role === 'STAFF') {
                adminLink.title = 'Open Staff Operations & Restocking Portal';
            }
        }
    } else {
        if (userBtn) {
            userBtn.innerHTML = `
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4"/><polyline points="10 17 15 12 10 7"/><line x1="15" y1="12" x2="3" y2="12"/></svg>
                Sign In
            `;
            userBtn.onclick = openAuthModal;
        }
        if (adminLink) {
            adminLink.style.display = 'inline-flex';
        }
    }
}

function openAuthModal() {
    switchAuthTab('login');
    openModal('authModal');
}

function switchAuthTab(tab) {
    const loginForm = document.getElementById('loginFormContainer');
    const registerForm = document.getElementById('registerFormContainer');
    const forgotForm = document.getElementById('forgotPasswordContainer');
    const loginTabBtn = document.getElementById('tabBtnLogin');
    const regTabBtn = document.getElementById('tabBtnRegister');
    const forgotTabBtn = document.getElementById('tabBtnForgot');

    if (loginForm) loginForm.style.display = tab === 'login' ? 'block' : 'none';
    if (registerForm) registerForm.style.display = tab === 'register' ? 'block' : 'none';
    if (forgotForm) forgotForm.style.display = tab === 'forgot' ? 'block' : 'none';

    if (loginTabBtn) loginTabBtn.classList.toggle('active', tab === 'login');
    if (regTabBtn) regTabBtn.classList.toggle('active', tab === 'register');
    if (forgotTabBtn) forgotTabBtn.classList.toggle('active', tab === 'forgot');
}

async function handleLoginSubmit(e) {
    e.preventDefault();
    const u = document.getElementById('loginUsername').value.trim();
    const p = document.getElementById('loginPassword').value.trim();

    try {
        const params = new URLSearchParams();
        params.append('action', 'login');
        params.append('username', u);
        params.append('password', p);

        const res = await fetch('auth', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: params.toString()
        });
        const data = await res.json();
        if (data.success && data.user) {
            activeUser = data.user;
            updateUserUI();
            closeModal('authModal');
            showToast(data.message, 'success');
            if (data.user.role === 'ADMIN' || data.user.role === 'STAFF') {
                setTimeout(() => {
                    window.location.href = 'admin.jsp';
                }, 800);
            }
        } else {
            showToast(data.message, 'error');
        }
    } catch (err) {
        console.error(err);
        showToast('Login request failed', 'error');
    }
}

async function handleRegisterSubmit(e) {
    e.preventDefault();
    const u = document.getElementById('regUsername').value.trim();
    const p = document.getElementById('regPassword').value.trim();
    const name = document.getElementById('regFullName').value.trim();
    const email = document.getElementById('regEmail').value.trim();
    const phone = document.getElementById('regPhone').value.trim();
    const addr = document.getElementById('regAddress').value.trim();

    try {
        const params = new URLSearchParams();
        params.append('action', 'register');
        params.append('username', u);
        params.append('password', p);
        params.append('fullName', name);
        params.append('email', email);
        params.append('phone', phone);
        params.append('address', addr);

        const res = await fetch('auth', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: params.toString()
        });
        const data = await res.json();
        if (data.success) {
            if (data.user) activeUser = data.user;
            updateUserUI();
            closeModal('authModal');
            showToast(data.message, 'success');
        } else {
            showToast(data.message, 'error');
        }
    } catch (err) {
        console.error(err);
        showToast('Registration failed', 'error');
    }
}

async function quickLogin(role) {
    try {
        const params = new URLSearchParams();
        params.append('action', 'quickLogin');
        params.append('role', role);

        const res = await fetch('auth', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: params.toString()
        });
        const data = await res.json();
        if (data.success && data.user) {
            activeUser = data.user;
            updateUserUI();
            closeModal('authModal');
            showToast(data.message, 'success');
            if (data.user.role === 'ADMIN' || data.user.role === 'STAFF') {
                setTimeout(() => {
                    window.location.href = 'admin.jsp';
                }, 800);
            }
        } else {
            showToast(data.message, 'error');
        }
    } catch (err) {
        console.error(err);
        showToast('Quick login failed', 'error');
    }
}

async function checkModalAccount(identifier) {
    const info = document.getElementById('modalForgotAccountInfo');
    if (!info) return;
    const val = (identifier || '').trim();
    if (!val) {
        info.style.display = 'none';
        return;
    }
    try {
        const res = await fetch('auth?action=verifyUser&identifier=' + encodeURIComponent(val));
        const data = await res.json();
        if (data.success && data.found) {
            info.style.display = 'block';
            info.style.color = '#15803d';
            info.innerHTML = '✓ Account verified: <strong>' + data.fullName + '</strong> (Username: ' + data.username + ')';
        } else {
            info.style.display = 'block';
            info.style.color = '#dc2626';
            info.innerHTML = '⚠️ ' + (data.message || 'No registered customer account found.');
        }
    } catch (e) {
        // Ignore check errors
    }
}

async function handleModalForgotPasswordSubmit(e) {
    e.preventDefault();
    const id = document.getElementById('modalForgotIdentifier').value.trim();
    const sec = document.getElementById('modalForgotSecurity').value.trim();
    const p1 = document.getElementById('modalForgotNewPass').value.trim();
    const p2 = document.getElementById('modalForgotConfirmPass').value.trim();
    const btn = document.getElementById('modalForgotSubmitBtn');

    if (!id) {
        showToast('Please enter your username or registered email', 'error');
        return;
    }
    if (!p1 || p1.length < 4) {
        showToast('Password must be at least 4 characters long', 'error');
        return;
    }
    if (p1 !== p2) {
        showToast('New password and confirmation password do not match', 'error');
        return;
    }

    const orig = btn.innerText;
    btn.disabled = true;
    btn.innerText = 'Updating Password...';

    try {
        const params = new URLSearchParams();
        params.append('action', 'resetPassword');
        params.append('identifier', id);
        params.append('securityAnswer', sec);
        params.append('newPassword', p1);
        params.append('confirmPassword', p2);

        const res = await fetch('auth', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: params.toString()
        });
        const data = await res.json();

        if (data.success) {
            showToast(data.message || 'Password reset successfully!', 'success');
            if (data.username) {
                const u = document.getElementById('loginUsername');
                const p = document.getElementById('loginPassword');
                if (u) u.value = data.username;
                if (p) p.value = p1;
            }
            switchAuthTab('login');
        } else {
            showToast(data.message || 'Password reset failed', 'error');
        }
    } catch (err) {
        console.error(err);
        showToast('Request failed. Please try again.', 'error');
    } finally {
        btn.disabled = false;
        btn.innerText = orig;
    }
}

async function logoutUser() {
    if (!confirm('Are you sure you want to log out?')) return;
    try {
        await fetch('auth?action=logout');
        activeUser = null;
        updateUserUI();
        showToast('Logged out successfully', 'success');
    } catch (e) {
        console.error(e);
    }
}

/* ==========================================================================
   MODAL UTILITIES & TOASTS
   ========================================================================== */
function openModal(modalId) {
    const el = document.getElementById(modalId);
    if (el) el.classList.add('active');
}

function closeModal(modalId) {
    const el = document.getElementById(modalId);
    if (el) el.classList.remove('active');
}

function showToast(message, type = 'success') {
    const container = document.getElementById('toastContainer');
    if (!container) return;

    const toast = document.createElement('div');
    toast.className = `toast toast-${type}`;
    toast.innerHTML = `
        <span style="font-size: 1.1rem;">${type === 'success' ? '✓' : '⚠️'}</span>
        <span>${escapeHtml(message)}</span>
    `;
    container.appendChild(toast);

    setTimeout(() => {
        toast.style.opacity = '0';
        toast.style.transform = 'translateY(10px)';
        toast.style.transition = 'all 0.3s ease';
        setTimeout(() => toast.remove(), 300);
    }, 3500);
}

function escapeHtml(text) {
    if (!text) return '';
    const map = { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#039;' };
    return text.toString().replace(/[&<>"']/g, m => map[m]);
}
