<template>
  <div>
    <!-- Hero Section -->
    <section class="hero">
      <div class="hero-inner">
        <div class="hero-content">
          <span class="hero-badge">AI-Powered Analytics</span>
          <h1 class="hero-title">
            Sell digital products.
            <span class="gradient-text">Understand your data.</span>
          </h1>
          <p class="hero-desc">
            CreatorPulse is the storefront and analytics platform for digital creators.
            Ask questions about your sales in plain English — our AI agent turns them into insights instantly.
          </p>
          <div class="hero-actions">
            <a href="http://localhost:3000/" class="hero-btn-primary">
              <span class="btn-text">Creator Dashboard</span>
              <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <path d="M5 12h14"></path>
              </svg>
            </a>
            <a href="#featured" class="hero-btn-secondary">Browse Products ↓</a>
          </div>
        </div>
        <div class="hero-visual">
          <div class="ai-preview">
            <div class="ai-msg-user">How much revenue this month?</div>
            <div class="ai-msg-bot">
              <div class="ai-result">
                <span class="ai-label">Monthly Revenue</span>
                <span class="ai-value">Rp 47.500.000</span>
              </div>
            </div>
            <div class="ai-msg-user">Top selling products</div>
            <div class="ai-msg-bot">
              <div class="ai-bars">
                <div class="ai-bar" style="--w: 100%"><span>Notion Template</span><span>Rp 15M</span></div>
                <div class="ai-bar" style="--w: 73%"><span>Python Course</span><span>Rp 11M</span></div>
                <div class="ai-bar" style="--w: 53%"><span>SEO Software</span><span>Rp 8M</span></div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- Featured Products -->
    <section id="featured" class="featured">
      <div class="section-inner">
        <div class="section-header">
          <h2 class="section-title">Featured Creators</h2>
          <p class="section-desc">Discover digital products from our talented creators.</p>
        </div>

        <div v-if="pending" class="loading-grid">
          <div v-for="i in 3" :key="i" class="skeleton-card">
            <div class="skeleton" style="height: 160px; border-radius: 8px;"></div>
            <div class="skeleton" style="height: 1em; width: 60%; margin-top: 1rem;"></div>
            <div class="skeleton" style="height: 0.8em; width: 40%; margin-top: 0.5rem;"></div>
          </div>
        </div>

        <div v-else class="creators-grid">
          <NuxtLink
            v-for="creator in creators"
            :key="creator.id"
            :to="`/store/${creator.id}`"
            class="creator-card"
          >
            <div class="creator-avatar">
              {{ creator.name?.charAt(0) || 'C' }}
            </div>
            <div class="creator-info">
              <h3 class="creator-name">{{ creator.name }}</h3>
              <p class="creator-email">{{ creator.email }}</p>
              <div class="creator-meta">
                <span class="product-count">
                  <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 12V5.5A2.5 2.5 0 0017.5 3h-11A2.5 2.5 0 004 5.5V18a2 2 0 002 2h6"/><path d="M14 2v4a2 2 0 002 2h4"/></svg>
                  {{ creator.products?.length || 0 }} products
                </span>
              </div>
            </div>
            <svg class="card-arrow" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 18l6-6-6-6"/></svg>
          </NuxtLink>
        </div>
      </div>
    </section>

    <!-- Features Section -->
    <section class="features">
      <div class="section-inner">
        <div class="section-header">
          <h2 class="section-title">Built for Creators</h2>
          <p class="section-desc">Everything you need to sell digital products and understand your business.</p>
        </div>
        <div class="features-grid">
          <div class="feature-card">
            <div class="feature-icon icon-purple">
              <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M13 2L3 14h9l-1 8 10-12h-9l1-8z"/></svg>
            </div>
            <h3>AI Analytics Agent</h3>
            <p>Ask questions in plain English. Get instant charts, tables, and insights from your sales data.</p>
          </div>
          <div class="feature-card">
            <div class="feature-icon icon-blue">
              <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M18 20V10M12 20V4M6 20v-6"/></svg>
            </div>
            <h3>Real-Time Dashboard</h3>
            <p>Revenue metrics, conversion rates, and product performance — updated in real time.</p>
          </div>
          <div class="feature-card">
            <div class="feature-icon icon-green">
              <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>
            </div>
            <h3>Secure by Design</h3>
            <p>Read-only database roles for AI queries. No accidental data modification, ever.</p>
          </div>
        </div>
      </div>
    </section>
  </div>
</template>

<script setup lang="ts">
const config = useRuntimeConfig()
const { data: creatorsData, pending } = await useFetch(`${config.public.apiBase}/creators`)
const creators = computed(() => (creatorsData.value as any)?.data || [])

useSeoMeta({
  title: 'CreatorPulse — AI-Powered Digital Product Store',
  description: 'Sell e-books, courses, templates, and software. Get AI-powered sales analytics with natural language queries.',
  ogTitle: 'CreatorPulse — AI-Powered Digital Product Store',
  ogDescription: 'Sell e-books, courses, templates, and software. Get AI-powered sales analytics.',
})
</script>

<style scoped>
/* Hero */
.hero {
  background: linear-gradient(135deg, #0f172a 0%, #1e1b4b 50%, #312e81 100%);
  color: white;
  overflow: hidden;
}

.hero-inner {
  max-width: 1200px;
  margin: 0 auto;
  padding: 5rem 1.5rem 4rem;
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 3rem;
  align-items: center;
}

.hero-badge {
  display: inline-block;
  padding: 0.375rem 0.875rem;
  background: rgba(99, 102, 241, 0.2);
  border: 1px solid rgba(99, 102, 241, 0.3);
  border-radius: 20px;
  font-size: 0.75rem;
  font-weight: 600;
  color: #a5b4fc;
  margin-bottom: 1.5rem;
}

.hero-title {
  font-size: 3rem;
  font-weight: 900;
  line-height: 1.1;
  letter-spacing: -0.03em;
}

.gradient-text {
  background: linear-gradient(135deg, #818cf8, #c084fc, #f472b6);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
}

.hero-desc {
  margin-top: 1.25rem;
  font-size: 1.0625rem;
  color: #94a3b8;
  line-height: 1.7;
  max-width: 520px;
}

.hero-actions {
  display: flex;
  gap: 0.75rem;
  margin-top: 2rem;
}

.hero-btn-primary {
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
  padding: 0.75rem 1.5rem;
  background: linear-gradient(135deg, #6366f1, #8b5cf6);
  color: white;
  font-weight: 700;
  font-size: 0.9375rem;
  border-radius: 10px;
  box-shadow: 0 4px 16px rgba(99, 102, 241, 0.35);
  transition: all 0.2s;
}

.hero-btn-primary:hover {
  box-shadow: 0 6px 24px rgba(99, 102, 241, 0.5);
  transform: translateY(-2px);
}

.hero-btn-secondary {
  padding: 0.75rem 1.5rem;
  font-weight: 600;
  font-size: 0.9375rem;
  color: #94a3b8;
  border-radius: 10px;
  border: 1px solid rgba(148, 163, 184, 0.25);
  transition: all 0.2s;
}

.hero-btn-secondary:hover {
  border-color: rgba(148, 163, 184, 0.5);
  color: white;
}

/* AI Preview Mock */
.ai-preview {
  background: rgba(255, 255, 255, 0.05);
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 16px;
  padding: 1.5rem;
  backdrop-filter: blur(10px);
  display: flex;
  flex-direction: column;
  gap: 0.75rem;
}

.ai-msg-user {
  align-self: flex-end;
  background: linear-gradient(135deg, #6366f1, #8b5cf6);
  color: white;
  padding: 0.5rem 1rem;
  border-radius: 12px 12px 4px 12px;
  font-size: 0.8125rem;
  font-weight: 500;
  max-width: 75%;
}

.ai-msg-bot {
  align-self: flex-start;
  background: rgba(255, 255, 255, 0.08);
  padding: 0.75rem 1rem;
  border-radius: 12px 12px 12px 4px;
  max-width: 85%;
}

.ai-result {
  display: flex;
  flex-direction: column;
}

.ai-label {
  font-size: 0.6875rem;
  color: #94a3b8;
  text-transform: uppercase;
  letter-spacing: 0.05em;
  font-weight: 600;
}

.ai-value {
  font-size: 1.5rem;
  font-weight: 800;
  color: #34d399;
  margin-top: 0.125rem;
}

.ai-bars {
  display: flex;
  flex-direction: column;
  gap: 0.375rem;
}

.ai-bar {
  display: flex;
  justify-content: space-between;
  padding: 0.375rem 0.75rem;
  background: linear-gradient(90deg, rgba(99, 102, 241, 0.3), transparent);
  border-radius: 6px;
  font-size: 0.75rem;
  width: var(--w, 100%);
  color: #cbd5e1;
}

/* Featured */
.featured, .features {
  padding: 4rem 0;
}

.section-inner {
  max-width: 1200px;
  margin: 0 auto;
  padding: 0 1.5rem;
}

.section-header {
  text-align: center;
  margin-bottom: 2.5rem;
}

.section-title {
  font-size: 2rem;
  font-weight: 800;
  letter-spacing: -0.025em;
  color: var(--sf-dark);
}

.section-desc {
  font-size: 1rem;
  color: var(--sf-text-secondary);
  margin-top: 0.5rem;
}

.loading-grid, .creators-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(340px, 1fr));
  gap: 1.25rem;
}

.skeleton-card {
  padding: 1.5rem;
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

.creator-card {
  display: flex;
  align-items: center;
  gap: 1rem;
  padding: 1.25rem 1.5rem;
  background: var(--sf-card);
  border-radius: var(--sf-radius);
  border: 1px solid var(--sf-border);
  box-shadow: var(--sf-shadow);
  transition: all 0.2s;
}

.creator-card:hover {
  box-shadow: var(--sf-shadow-lg);
  transform: translateY(-2px);
  border-color: var(--sf-accent);
}

.creator-avatar {
  width: 48px;
  height: 48px;
  border-radius: 12px;
  background: linear-gradient(135deg, #6366f1, #8b5cf6);
  display: flex;
  align-items: center;
  justify-content: center;
  color: white;
  font-size: 1.125rem;
  font-weight: 800;
  flex-shrink: 0;
}

.creator-info {
  flex: 1;
  min-width: 0;
}

.creator-name {
  font-size: 1rem;
  font-weight: 700;
  color: var(--sf-dark);
}

.creator-email {
  font-size: 0.8125rem;
  color: var(--sf-text-muted);
}

.creator-meta {
  margin-top: 0.375rem;
}

.product-count {
  display: inline-flex;
  align-items: center;
  gap: 0.375rem;
  font-size: 0.75rem;
  color: var(--sf-text-secondary);
  font-weight: 500;
}

.card-arrow {
  color: var(--sf-text-muted);
  flex-shrink: 0;
  transition: transform 0.2s;
}

.creator-card:hover .card-arrow {
  transform: translateX(3px);
  color: var(--sf-accent);
}

/* Features */
.features {
  background: var(--sf-card);
  border-top: 1px solid var(--sf-border);
}

.features-grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 1.5rem;
}

.feature-card {
  padding: 2rem;
  border-radius: var(--sf-radius);
  border: 1px solid var(--sf-border);
  transition: box-shadow 0.2s;
}

.feature-card:hover {
  box-shadow: var(--sf-shadow-lg);
}

.feature-icon {
  width: 48px;
  height: 48px;
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  margin-bottom: 1.25rem;
}

.icon-purple { background: rgba(99, 102, 241, 0.1); color: #6366f1; }
.icon-blue { background: rgba(59, 130, 246, 0.1); color: #3b82f6; }
.icon-green { background: rgba(16, 185, 129, 0.1); color: #10b981; }

.feature-card h3 {
  font-size: 1.0625rem;
  font-weight: 700;
  color: var(--sf-dark);
  margin-bottom: 0.5rem;
}

.feature-card p {
  font-size: 0.875rem;
  color: var(--sf-text-secondary);
  line-height: 1.6;
}

@media (max-width: 1024px) {
  .hero-inner { grid-template-columns: 1fr; text-align: center; }
  .hero-desc { max-width: none; }
  .hero-actions { justify-content: center; }
  .hero-visual { display: none; }
  .hero-title { font-size: 2.25rem; }
}

@media (max-width: 768px) {
  .features-grid { grid-template-columns: 1fr; }
  .loading-grid, .creators-grid { grid-template-columns: 1fr; }
}
</style>
