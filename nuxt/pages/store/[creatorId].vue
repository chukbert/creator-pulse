<template>
  <div class="store-page">
    <!-- Store Header -->
    <section class="store-hero">
      <div class="store-hero-inner">
        <NuxtLink to="/" class="back-link">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M19 12H5M12 19l-7-7 7-7"/></svg>
          All Creators
        </NuxtLink>
        <div class="store-profile" v-if="creator">
          <div class="store-avatar">{{ creator.name?.charAt(0) || 'C' }}</div>
          <div>
            <h1 class="store-name">{{ creator.name }}</h1>
            <p class="store-email">{{ creator.email }}</p>
            <span class="store-count">{{ products.length }} products available</span>
          </div>
        </div>
      </div>
    </section>

    <!-- Filters -->
    <section class="store-content">
      <div class="store-inner">
        <div class="filter-bar">
          <button
            v-for="f in filters"
            :key="f.value"
            @click="activeFilter = f.value"
            class="filter-chip"
            :class="{ active: activeFilter === f.value }"
          >
            {{ f.label }}
          </button>
        </div>

        <!-- Products Grid -->
        <div v-if="pending" class="products-grid">
          <div v-for="i in 4" :key="i" class="skeleton-product">
            <div class="skeleton" style="height: 140px; border-radius: 8px;"></div>
            <div class="skeleton" style="height: 1em; width: 70%; margin-top: 1rem;"></div>
            <div class="skeleton" style="height: 1.5em; width: 40%; margin-top: 0.75rem;"></div>
          </div>
        </div>

        <div v-else-if="filteredProducts.length === 0" class="empty-store">
          <svg width="48" height="48" viewBox="0 0 24 24" fill="none" stroke="#94a3b8" stroke-width="1.5">
            <circle cx="11" cy="11" r="8"/><path d="M21 21l-4.35-4.35"/>
          </svg>
          <h3>No products found</h3>
          <p>Try a different filter or check back later.</p>
        </div>

        <div v-else class="products-grid">
          <ProductCard
            v-for="product in filteredProducts"
            :key="product.id"
            :product="product"
          />
        </div>
      </div>
    </section>
  </div>
</template>

<script setup lang="ts">
const route = useRoute()
const config = useRuntimeConfig()

const creatorId = route.params.creatorId as string
const activeFilter = ref('all')

const filters = [
  { label: 'All', value: 'all' },
  { label: 'E-Books', value: 'ebook' },
  { label: 'Courses', value: 'course' },
  { label: 'Templates', value: 'template' },
  { label: 'Software', value: 'software' },
]

const { data: creatorData, pending } = await useFetch(`${config.public.apiBase}/creators/${creatorId}?t=${Date.now()}`)
const creator = computed(() => (creatorData.value as any)?.data)
const products = computed(() => (creatorData.value as any)?.data?.products || [])

const filteredProducts = computed(() => {
  if (activeFilter.value === 'all') return products.value
  return products.value.filter((p: any) => p.product_type === activeFilter.value)
})

useSeoMeta({
  title: computed(() => `${creator.value?.name || 'Store'} — CreatorPulse`),
  description: computed(() => `Browse digital products from ${creator.value?.name || 'this creator'} on CreatorPulse.`),
})
</script>

<style scoped>
.store-hero {
  background: linear-gradient(135deg, #0f172a, #1e1b4b);
  color: white;
  padding: 2rem 0 3rem;
}

.store-hero-inner {
  max-width: 1200px;
  margin: 0 auto;
  padding: 0 1.5rem;
}

.back-link {
  display: inline-flex;
  align-items: center;
  gap: 0.375rem;
  font-size: 0.8125rem;
  color: #94a3b8;
  margin-bottom: 1.5rem;
  transition: color 0.15s;
}

.back-link:hover { color: white; }

.store-profile {
  display: flex;
  align-items: center;
  gap: 1.25rem;
}

.store-avatar {
  width: 64px;
  height: 64px;
  border-radius: 16px;
  background: linear-gradient(135deg, #6366f1, #8b5cf6);
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 1.5rem;
  font-weight: 800;
  color: white;
  flex-shrink: 0;
}

.store-name {
  font-size: 1.75rem;
  font-weight: 800;
  letter-spacing: -0.025em;
}

.store-email {
  font-size: 0.875rem;
  color: #94a3b8;
  margin-top: 0.125rem;
}

.store-count {
  display: inline-block;
  margin-top: 0.375rem;
  font-size: 0.75rem;
  font-weight: 600;
  color: #a5b4fc;
  background: rgba(99, 102, 241, 0.2);
  padding: 0.25rem 0.625rem;
  border-radius: 20px;
}

.store-content {
  padding: 2rem 0 4rem;
}

.store-inner {
  max-width: 1200px;
  margin: 0 auto;
  padding: 0 1.5rem;
}

.filter-bar {
  display: flex;
  gap: 0.5rem;
  margin-bottom: 2rem;
  flex-wrap: wrap;
}

.filter-chip {
  padding: 0.5rem 1rem;
  font-size: 0.8125rem;
  font-weight: 600;
  border: 1px solid var(--sf-border);
  border-radius: 20px;
  background: white;
  color: var(--sf-text-secondary);
  cursor: pointer;
  transition: all 0.15s;
  font-family: inherit;
}

.filter-chip:hover {
  border-color: var(--sf-accent);
  color: var(--sf-accent);
}

.filter-chip.active {
  background: var(--sf-accent);
  color: white;
  border-color: var(--sf-accent);
}

.products-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
  gap: 1.25rem;
}

.skeleton-product {
  padding: 1.25rem;
  background: white;
  border-radius: var(--sf-radius);
  border: 1px solid var(--sf-border);
}

.skeleton {
  background: linear-gradient(90deg, #f1f5f9 25%, #e2e8f0 50%, #f1f5f9 75%);
  background-size: 200% 100%;
  animation: shimmer 1.5s ease-in-out infinite;
  border-radius: 6px;
}

@keyframes shimmer {
  0% { background-position: 200% 0; }
  100% { background-position: -200% 0; }
}

.empty-store {
  text-align: center;
  padding: 4rem 2rem;
}

.empty-store h3 {
  font-size: 1.125rem;
  font-weight: 700;
  color: var(--sf-text);
  margin-top: 1rem;
}

.empty-store p {
  font-size: 0.875rem;
  color: var(--sf-text-muted);
}

@media (max-width: 640px) {
  .store-profile { flex-direction: column; text-align: center; }
  .products-grid { grid-template-columns: 1fr; }
}
</style>
