<template>
  <div class="products-page">
    <div class="page-header" style="display:flex;justify-content:space-between;align-items:center;">
      <div>
        <h1 class="page-title">Products</h1>
        <p class="page-subtitle">Manage your digital product catalog.</p>
      </div>
      <button class="btn btn-primary">
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5">
          <path d="M12 5v14M5 12h14" />
        </svg>
        Add Product
      </button>
    </div>

    <!-- Products Table -->
    <div class="card fade-in">
      <div class="card-body table-body">
        <template v-if="store.loadingProducts">
          <div class="skeleton-rows">
            <div v-for="i in 5" :key="i" class="skeleton-row">
              <div class="skeleton skeleton-text medium"></div>
              <div class="skeleton skeleton-text short"></div>
            </div>
          </div>
        </template>
        <template v-else-if="store.products.length === 0">
          <div class="empty-state">
            <svg width="48" height="48" viewBox="0 0 24 24" fill="none" stroke="var(--color-text-muted)" stroke-width="1.2">
              <path d="M20 12V5.5A2.5 2.5 0 0017.5 3h-11A2.5 2.5 0 004 5.5V18a2 2 0 002 2h6" />
              <path d="M14 2v4a2 2 0 002 2h4" />
              <circle cx="16" cy="18" r="2" />
              <path d="M18 18h4" />
            </svg>
            <h3>No Products Yet</h3>
            <p>Start by adding your first digital product.</p>
          </div>
        </template>
        <template v-else>
          <table class="data-table">
            <thead>
              <tr>
                <th>Title</th>
                <th>Type</th>
                <th style="text-align:right">Price</th>
                <th style="text-align:center">Status</th>
                <th style="text-align:center">Actions</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="product in store.products" :key="product.id">
                <td>
                  <span class="product-title">{{ product.title }}</span>
                </td>
                <td>
                  <span class="badge" :class="typeBadgeClass(product.product_type)">
                    {{ product.product_type }}
                  </span>
                </td>
                <td style="text-align:right; font-weight: 600;">
                  {{ store.formatCurrency(product.price_idr) }}
                </td>
                <td style="text-align:center">
                  <span class="badge" :class="product.is_active ? 'badge-success' : 'badge-danger'">
                    {{ product.is_active ? 'Active' : 'Inactive' }}
                  </span>
                </td>
                <td style="text-align:center">
                  <div class="action-buttons">
                    <button class="btn btn-ghost btn-sm">Edit</button>
                  </div>
                </td>
              </tr>
            </tbody>
          </table>
        </template>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted } from 'vue'
import { useDashboardStore } from '../stores/dashboard'

const store = useDashboardStore()

onMounted(() => {
  store.fetchProducts()
})

function typeBadgeClass(type: string): string {
  const map: Record<string, string> = {
    ebook: 'badge-info',
    course: 'badge-accent',
    template: 'badge-warning',
    software: 'badge-success'
  }
  return map[type] || 'badge-info'
}
</script>

<style scoped>
.products-page {
  max-width: 1280px;
  margin: 0 auto;
}

.table-body {
  padding: 0 !important;
}

.product-title {
  font-weight: 600;
  color: var(--color-text-primary);
}

.action-buttons {
  display: flex;
  gap: 0.5rem;
  justify-content: center;
}

.empty-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 4rem 2rem;
  text-align: center;
}

.empty-state h3 {
  font-size: 1.125rem;
  font-weight: 700;
  color: var(--color-text-primary);
  margin-top: 1rem;
}

.empty-state p {
  font-size: 0.875rem;
  color: var(--color-text-muted);
  margin-top: 0.25rem;
}

.skeleton-rows {
  padding: 1.5rem;
}

.skeleton-row {
  display: flex;
  gap: 1rem;
  padding: 1rem 0;
  border-bottom: 1px solid var(--color-border-light);
}

.skeleton-row:last-child {
  border-bottom: none;
}
</style>
