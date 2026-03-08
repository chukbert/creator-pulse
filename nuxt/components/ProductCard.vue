<template>
  <NuxtLink :to="`/product/${product.id}`" class="product-card">
    <div class="card-image">
      <div class="card-placeholder" :class="`placeholder-${product.product_type}`">
        <svg v-if="product.product_type === 'ebook'" width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
          <path d="M4 19.5A2.5 2.5 0 016.5 17H20"/><path d="M6.5 2H20v20H6.5A2.5 2.5 0 014 19.5v-15A2.5 2.5 0 016.5 2z"/>
        </svg>
        <svg v-else-if="product.product_type === 'course'" width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
          <polygon points="5 3 19 12 5 21 5 3"/>
        </svg>
        <svg v-else-if="product.product_type === 'template'" width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
          <rect x="3" y="3" width="18" height="18" rx="2" ry="2"/><line x1="3" y1="9" x2="21" y2="9"/><line x1="9" y1="21" x2="9" y2="9"/>
        </svg>
        <svg v-else width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
          <rect x="2" y="3" width="20" height="14" rx="2" ry="2"/><line x1="8" y1="21" x2="16" y2="21"/><line x1="12" y1="17" x2="12" y2="21"/>
        </svg>
      </div>
    </div>
    <div class="card-content">
      <span class="card-type" :class="`type-${product.product_type}`">{{ product.product_type }}</span>
      <h3 class="card-title">{{ product.title }}</h3>
      <div class="card-footer">
        <span class="card-price">Rp {{ formatPrice(product.price_idr) }}</span>
        <span class="card-cta">
          View
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M5 12h14M12 5l7 7-7 7"/></svg>
        </span>
      </div>
    </div>
  </NuxtLink>
</template>

<script setup lang="ts">
defineProps<{
  product: {
    id: string
    title: string
    product_type: string
    price_idr: number
    is_active: boolean
  }
}>()

function formatPrice(price: number) {
  return price.toLocaleString('id-ID')
}
</script>

<style scoped>
.product-card {
  display: flex;
  flex-direction: column;
  background: var(--sf-card);
  border-radius: var(--sf-radius);
  border: 1px solid var(--sf-border);
  overflow: hidden;
  transition: all 0.2s;
  text-decoration: none;
}

.product-card:hover {
  box-shadow: var(--sf-shadow-lg);
  transform: translateY(-3px);
  border-color: var(--sf-accent);
}

.card-image {
  height: 140px;
  overflow: hidden;
}

.card-placeholder {
  width: 100%;
  height: 100%;
  display: flex;
  align-items: center;
  justify-content: center;
}

.placeholder-ebook { background: linear-gradient(135deg, #ede9fe, #ddd6fe); color: #7c3aed; }
.placeholder-course { background: linear-gradient(135deg, #dbeafe, #bfdbfe); color: #2563eb; }
.placeholder-template { background: linear-gradient(135deg, #fef3c7, #fde68a); color: #d97706; }
.placeholder-software { background: linear-gradient(135deg, #d1fae5, #a7f3d0); color: #059669; }

.card-content {
  padding: 1.25rem;
  flex: 1;
  display: flex;
  flex-direction: column;
}

.card-type {
  display: inline-block;
  width: fit-content;
  padding: 0.2rem 0.5rem;
  font-size: 0.6875rem;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.04em;
  border-radius: 4px;
  margin-bottom: 0.625rem;
}

.type-ebook { background: #ede9fe; color: #7c3aed; }
.type-course { background: #dbeafe; color: #2563eb; }
.type-template { background: #fef3c7; color: #d97706; }
.type-software { background: #d1fae5; color: #059669; }

.card-title {
  font-size: 0.9375rem;
  font-weight: 700;
  color: var(--sf-dark);
  line-height: 1.4;
  flex: 1;
}

.card-footer {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-top: 1rem;
  padding-top: 0.875rem;
  border-top: 1px solid var(--sf-border);
}

.card-price {
  font-size: 1.0625rem;
  font-weight: 800;
  color: var(--sf-accent);
}

.card-cta {
  display: inline-flex;
  align-items: center;
  gap: 0.25rem;
  font-size: 0.75rem;
  font-weight: 600;
  color: var(--sf-text-muted);
  transition: color 0.15s;
}

.product-card:hover .card-cta {
  color: var(--sf-accent);
}
</style>
