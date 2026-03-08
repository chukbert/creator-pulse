<template>
  <div class="product-page">
    <div class="product-inner">
      <NuxtLink :to="`/store/${product?.creator_id}`" class="back-link">
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M19 12H5M12 19l-7-7 7-7"/></svg>
        Back to Store
      </NuxtLink>

      <div v-if="pending" class="loading-state">
        <div class="skeleton" style="height: 250px; border-radius: 12px; max-width: 480px;"></div>
        <div class="skeleton" style="height: 2em; width: 60%; margin-top: 1.5rem;"></div>
        <div class="skeleton" style="height: 1em; width: 40%; margin-top: 0.75rem;"></div>
      </div>

      <div v-else-if="!product" class="not-found">
        <h2>Product Not Found</h2>
        <p>This product may have been removed or doesn't exist.</p>
        <NuxtLink to="/" class="sf-btn-secondary">← Back to Home</NuxtLink>
      </div>

      <div v-else class="product-layout">
        <!-- Product Info -->
        <div class="product-info">
          <div class="product-image" :class="`placeholder-${product.product_type}`">
            <svg v-if="product.product_type === 'ebook'" width="56" height="56" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.2">
              <path d="M4 19.5A2.5 2.5 0 016.5 17H20"/><path d="M6.5 2H20v20H6.5A2.5 2.5 0 014 19.5v-15A2.5 2.5 0 016.5 2z"/>
            </svg>
            <svg v-else-if="product.product_type === 'course'" width="56" height="56" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.2">
              <polygon points="5 3 19 12 5 21 5 3"/>
            </svg>
            <svg v-else-if="product.product_type === 'template'" width="56" height="56" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.2">
              <rect x="3" y="3" width="18" height="18" rx="2" ry="2"/><line x1="3" y1="9" x2="21" y2="9"/><line x1="9" y1="21" x2="9" y2="9"/>
            </svg>
            <svg v-else width="56" height="56" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.2">
              <rect x="2" y="3" width="20" height="14" rx="2"/><line x1="8" y1="21" x2="16" y2="21"/><line x1="12" y1="17" x2="12" y2="21"/>
            </svg>
          </div>

          <span class="product-badge" :class="`type-${product.product_type}`">{{ product.product_type }}</span>
          <h1 class="product-title">{{ product.title }}</h1>
          <p class="product-creator" v-if="creator">by {{ creator.name }}</p>

          <div class="product-description">
            <h3>About this product</h3>
            <p>
              This premium {{ product.product_type }} is designed to help you level up your skills and achieve your goals.
              Created by {{ creator?.name || 'a talented creator' }}, this resource provides actionable insights
              and practical knowledge that you can apply immediately.
            </p>
            <ul class="product-features">
              <li>✓ Instant digital delivery</li>
              <li>✓ Lifetime access</li>
              <li>✓ Creator support included</li>
              <li v-if="product.product_type === 'course'">✓ Video lessons included</li>
              <li v-if="product.product_type === 'template'">✓ Fully customizable</li>
              <li v-if="product.product_type === 'software'">✓ Regular updates</li>
            </ul>
          </div>
        </div>

        <!-- Checkout Sidebar -->
        <div class="checkout-sidebar">
          <div class="checkout-card">
            <div class="checkout-price-row">
              <span class="checkout-label">Price</span>
              <span class="checkout-price">Rp {{ formatPrice(product.price_idr) }}</span>
            </div>

            <div class="checkout-divider"></div>

            <form @submit.prevent="handleCheckout" class="checkout-form">
              <div class="form-group">
                <label for="buyer-email">Email Address</label>
                <input
                  id="buyer-email"
                  v-model="buyerEmail"
                  type="email"
                  placeholder="your@email.com"
                  required
                  class="sf-input"
                />
              </div>

              <div class="order-summary">
                <div class="summary-row">
                  <span>{{ product.title }}</span>
                  <span>Rp {{ formatPrice(product.price_idr) }}</span>
                </div>
                <div class="summary-divider"></div>
                <div class="summary-row summary-total">
                  <span>Total</span>
                  <span>Rp {{ formatPrice(product.price_idr) }}</span>
                </div>
              </div>

              <button
                type="submit"
                class="checkout-btn"
                :disabled="checkoutLoading || !buyerEmail"
              >
                <template v-if="checkoutLoading">
                  <span class="spinner"></span> Processing...
                </template>
                <template v-else>
                  Buy Now — Rp {{ formatPrice(product.price_idr) }}
                </template>
              </button>

              <p class="checkout-note">
                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>
                Secure checkout. Instant delivery.
              </p>
            </form>

            <!-- Success Message -->
            <div v-if="checkoutSuccess" class="checkout-success">
              <svg width="40" height="40" viewBox="0 0 24 24" fill="none" stroke="#10b981" stroke-width="2"><path d="M22 11.08V12a10 10 0 11-5.93-9.14"/><polyline points="22 4 12 14.01 9 11.01"/></svg>
              <h3>Purchase Successful!</h3>
              <p>Check your email at <strong>{{ buyerEmail }}</strong> for the download link.</p>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
const route = useRoute()
const config = useRuntimeConfig()

const productId = route.params.id as string
const buyerEmail = ref('')
const checkoutLoading = ref(false)
const checkoutSuccess = ref(false)

const { data: productData, pending } = await useFetch(`${config.public.apiBase}/products/${productId}`)
const product = computed(() => (productData.value as any)?.data)

const { data: creatorData } = await useFetch(
  () => `${config.public.apiBase}/creators/${product.value?.creator_id}`,
  { watch: [product] }
)
const creator = computed(() => (creatorData.value as any)?.data)

useSeoMeta({
  title: computed(() => `${product.value?.title || 'Product'} — CreatorPulse`),
  description: computed(() => `Buy ${product.value?.title} for Rp ${formatPrice(product.value?.price_idr || 0)} on CreatorPulse.`),
  ogTitle: computed(() => product.value?.title || 'Product'),
})

function formatPrice(price: number) {
  if (!price) return '0'
  return price.toLocaleString('id-ID')
}

async function handleCheckout() {
  if (!buyerEmail.value || checkoutLoading.value) return
  checkoutLoading.value = true

  try {
    await $fetch(`${config.public.apiBase}/checkout`, {
      method: 'POST',
      body: {
        product_id: productId,
        buyer_email: buyerEmail.value
      }
    })
    
    checkoutSuccess.value = true
  } catch (error) {
    console.error('Checkout failed:', error)
    alert('Something went wrong. Please try again.')
  } finally {
    checkoutLoading.value = false
  }
}
</script>

<style scoped>
.product-page {
  padding: 2rem 0 4rem;
}

.product-inner {
  max-width: 1200px;
  margin: 0 auto;
  padding: 0 1.5rem;
}

.back-link {
  display: inline-flex;
  align-items: center;
  gap: 0.375rem;
  font-size: 0.8125rem;
  font-weight: 500;
  color: var(--sf-text-secondary);
  margin-bottom: 2rem;
  transition: color 0.15s;
}

.back-link:hover { color: var(--sf-accent); }

.product-layout {
  display: grid;
  grid-template-columns: 1fr 400px;
  gap: 2.5rem;
  align-items: start;
}

/* Product Info */
.product-image {
  width: 100%;
  height: 260px;
  border-radius: 16px;
  display: flex;
  align-items: center;
  justify-content: center;
  margin-bottom: 1.5rem;
}

.placeholder-ebook { background: linear-gradient(135deg, #ede9fe, #ddd6fe); color: #7c3aed; }
.placeholder-course { background: linear-gradient(135deg, #dbeafe, #bfdbfe); color: #2563eb; }
.placeholder-template { background: linear-gradient(135deg, #fef3c7, #fde68a); color: #d97706; }
.placeholder-software { background: linear-gradient(135deg, #d1fae5, #a7f3d0); color: #059669; }

.product-badge {
  display: inline-block;
  padding: 0.25rem 0.625rem;
  font-size: 0.6875rem;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.04em;
  border-radius: 4px;
  margin-bottom: 0.75rem;
}

.type-ebook { background: #ede9fe; color: #7c3aed; }
.type-course { background: #dbeafe; color: #2563eb; }
.type-template { background: #fef3c7; color: #d97706; }
.type-software { background: #d1fae5; color: #059669; }

.product-title {
  font-size: 2rem;
  font-weight: 800;
  letter-spacing: -0.025em;
  line-height: 1.2;
  color: var(--sf-dark);
}

.product-creator {
  font-size: 0.9375rem;
  color: var(--sf-text-secondary);
  margin-top: 0.5rem;
}

.product-description {
  margin-top: 2rem;
  padding-top: 2rem;
  border-top: 1px solid var(--sf-border);
}

.product-description h3 {
  font-size: 1.0625rem;
  font-weight: 700;
  color: var(--sf-dark);
  margin-bottom: 0.75rem;
}

.product-description p {
  font-size: 0.9375rem;
  color: var(--sf-text-secondary);
  line-height: 1.7;
}

.product-features {
  list-style: none;
  margin-top: 1.25rem;
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

.product-features li {
  font-size: 0.875rem;
  color: var(--sf-text);
  font-weight: 500;
}

/* Checkout Sidebar */
.checkout-sidebar {
  position: sticky;
  top: 80px;
}

.checkout-card {
  background: var(--sf-card);
  border-radius: 16px;
  border: 1px solid var(--sf-border);
  box-shadow: var(--sf-shadow-lg);
  padding: 1.5rem;
}

.checkout-price-row {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.checkout-label {
  font-size: 0.875rem;
  color: var(--sf-text-secondary);
  font-weight: 500;
}

.checkout-price {
  font-size: 1.75rem;
  font-weight: 800;
  color: var(--sf-dark);
}

.checkout-divider, .summary-divider {
  height: 1px;
  background: var(--sf-border);
  margin: 1.25rem 0;
}

.form-group {
  margin-bottom: 1rem;
}

.form-group label {
  display: block;
  font-size: 0.8125rem;
  font-weight: 600;
  color: var(--sf-text);
  margin-bottom: 0.375rem;
}

.sf-input {
  width: 100%;
  padding: 0.625rem 0.875rem;
  font-size: 0.875rem;
  font-family: inherit;
  border: 1.5px solid var(--sf-border);
  border-radius: 8px;
  outline: none;
  transition: border-color 0.15s, box-shadow 0.15s;
  background: white;
}

.sf-input:focus {
  border-color: var(--sf-accent);
  box-shadow: 0 0 0 3px rgba(99, 102, 241, 0.1);
}

.order-summary {
  background: #f8fafc;
  border-radius: 8px;
  padding: 1rem;
  margin-bottom: 1.25rem;
}

.summary-row {
  display: flex;
  justify-content: space-between;
  font-size: 0.8125rem;
  color: var(--sf-text-secondary);
}

.summary-total {
  font-weight: 700;
  color: var(--sf-dark);
  font-size: 0.9375rem;
}

.summary-divider {
  margin: 0.75rem 0;
}

.checkout-btn {
  width: 100%;
  padding: 0.875rem;
  font-size: 0.9375rem;
  font-weight: 700;
  font-family: inherit;
  color: white;
  background: linear-gradient(135deg, #6366f1, #8b5cf6);
  border: none;
  border-radius: 10px;
  cursor: pointer;
  transition: all 0.2s;
  box-shadow: 0 4px 14px rgba(99, 102, 241, 0.3);
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 0.5rem;
}

.checkout-btn:hover:not(:disabled) {
  box-shadow: 0 6px 20px rgba(99, 102, 241, 0.45);
  transform: translateY(-1px);
}

.checkout-btn:disabled {
  opacity: 0.6;
  cursor: not-allowed;
}

.spinner {
  width: 16px;
  height: 16px;
  border: 2px solid rgba(255,255,255,0.3);
  border-top-color: white;
  border-radius: 50%;
  animation: spin 0.6s linear infinite;
}

@keyframes spin {
  to { transform: rotate(360deg); }
}

.checkout-note {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 0.375rem;
  margin-top: 1rem;
  font-size: 0.75rem;
  color: var(--sf-text-muted);
}

.checkout-success {
  text-align: center;
  padding: 1.5rem 0 0.5rem;
}

.checkout-success h3 {
  font-size: 1.0625rem;
  font-weight: 700;
  color: var(--sf-dark);
  margin-top: 0.75rem;
}

.checkout-success p {
  font-size: 0.8125rem;
  color: var(--sf-text-secondary);
  margin-top: 0.375rem;
}

.loading-state, .not-found {
  text-align: center;
  padding: 3rem 0;
}

.not-found h2 { font-size: 1.5rem; font-weight: 700; }
.not-found p { color: var(--sf-text-muted); margin: 0.5rem 0 1.5rem; }

.sf-btn-secondary {
  display: inline-block;
  padding: 0.6rem 1.25rem;
  font-weight: 600;
  font-size: 0.875rem;
  border: 1px solid var(--sf-border);
  border-radius: 8px;
  transition: all 0.15s;
}

.sf-btn-secondary:hover {
  border-color: var(--sf-accent);
  color: var(--sf-accent);
}

.skeleton {
  background: linear-gradient(90deg, #f1f5f9 25%, #e2e8f0 50%, #f1f5f9 75%);
  background-size: 200% 100%;
  animation: shimmer 1.5s ease-in-out infinite;
}

@keyframes shimmer {
  0% { background-position: 200% 0; }
  100% { background-position: -200% 0; }
}

@media (max-width: 768px) {
  .product-layout {
    grid-template-columns: 1fr;
  }

  .checkout-sidebar {
    position: static;
  }

  .product-title {
    font-size: 1.5rem;
  }
}
</style>
