<template>
  <div class="dashboard-page">
    <div class="page-header">
      <div>
        <h1 class="page-title">Dashboard</h1>
        <p class="page-subtitle">Welcome back! Here's an overview of your sales.</p>
      </div>
    </div>

    <!-- Stats Grid -->
    <div class="stats-grid">
      <StatCard
        title="Monthly Revenue"
        :value="store.formattedMonthlyRevenue"
        type="revenue"
        :loading="store.loadingSummary"
        class="fade-in fade-in-delay-1"
      />
      <StatCard
        title="Weekly Revenue"
        :value="store.formattedWeeklyRevenue"
        type="revenue"
        :loading="store.loadingSummary"
        class="fade-in fade-in-delay-2"
      />
      <StatCard
        title="Transactions (Last 30 Days)"
        :value="store.summary?.transaction_count?.toString() || '0'"
        type="count"
        :loading="store.loadingSummary"
        class="fade-in fade-in-delay-3"
      />
      <StatCard
        title="Conversion Rate (Last 30 Days)"
        :value="`${store.summary?.conversion_rate || 0}%`"
        type="percent"
        :loading="store.loadingSummary"
        class="fade-in fade-in-delay-4"
      />
    </div>

    <!-- Main Content Grid -->
    <div class="content-grid">
      <!-- AI Chat -->
      <div class="card chat-card fade-in">
        <div class="card-header">
          <div class="card-title-group">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="var(--color-accent)" stroke-width="1.8">
              <path d="M21 15a2 2 0 01-2 2H7l-4 4V5a2 2 0 012-2h14a2 2 0 012 2z" />
            </svg>
            <h2 class="card-title">Chat with Your Data</h2>
          </div>
          <span class="badge badge-accent">AI Powered</span>
        </div>
        <div class="card-body chat-body">
          <AIChat />
        </div>
      </div>

      <!-- Quick Actions -->
      <div class="card fade-in">
        <div class="card-header">
          <h2 class="card-title">Quick Actions</h2>
        </div>
        <div class="card-body">
          <div class="quick-actions">
            <router-link to="/analytics" class="action-btn">
              <div class="action-icon action-icon-blue">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                  <path d="M18 20V10M12 20V4M6 20v-6" />
                </svg>
              </div>
              <div class="action-text">
                <span class="action-title">View Revenue Report</span>
                <span class="action-desc">Detailed revenue analytics</span>
              </div>
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="var(--color-text-muted)" stroke-width="2">
                <path d="M9 18l6-6-6-6" />
              </svg>
            </router-link>
            <router-link to="/products" class="action-btn">
              <div class="action-icon action-icon-green">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                  <path d="M20 12V5.5A2.5 2.5 0 0017.5 3h-11A2.5 2.5 0 004 5.5V18a2 2 0 002 2h6" />
                  <path d="M14 2v4a2 2 0 002 2h4" />
                </svg>
              </div>
              <div class="action-text">
                <span class="action-title">Manage Products</span>
                <span class="action-desc">View and edit your products</span>
              </div>
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="var(--color-text-muted)" stroke-width="2">
                <path d="M9 18l6-6-6-6" />
              </svg>
            </router-link>
            <a href="/" class="action-btn">
              <div class="action-icon action-icon-purple">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                  <path d="M3 9l9-7 9 7v11a2 2 0 01-2 2H5a2 2 0 01-2-2z" />
                  <polyline points="9 22 9 12 15 12 15 22" />
                </svg>
              </div>
              <div class="action-text">
                <span class="action-title">Visit Storefront</span>
                <span class="action-desc">See your public store</span>
              </div>
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="var(--color-text-muted)" stroke-width="2">
                <path d="M9 18l6-6-6-6" />
              </svg>
            </a>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted } from 'vue'
import StatCard from '../components/StatCard.vue'
import AIChat from '../components/AIChat.vue'
import { useDashboardStore } from '../stores/dashboard'

const store = useDashboardStore()

onMounted(() => {
  store.fetchSummary()
})
</script>

<style scoped>
.dashboard-page {
  max-width: 1280px;
  margin: 0 auto;
  display: flex;
  flex-direction: column;
  height: 100%;
}

.stats-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 1.25rem;
  margin-bottom: 2rem;
}

.content-grid {
  display: grid;
  grid-template-columns: 2.5fr 1fr;
  gap: 1.5rem;
  flex: 1;
}

.chat-card {
  display: flex;
  flex-direction: column;
  height: 100%;
}

.chat-body {
  flex: 1;
  display: flex;
  flex-direction: column;
  padding: 0 !important;
}

.card-title-group {
  display: flex;
  align-items: center;
  gap: 0.625rem;
}

.card-title {
  font-size: 1rem;
  font-weight: 700;
  color: var(--color-text-primary);
  letter-spacing: -0.01em;
}

.quick-actions {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

.action-btn {
  display: flex;
  align-items: center;
  gap: 0.875rem;
  padding: 1rem;
  border-radius: var(--radius-md);
  text-decoration: none;
  color: inherit;
  transition: all var(--transition-fast);
  border: 1px solid transparent;
}

.action-btn:hover {
  background: var(--color-bg-card-hover);
  border-color: var(--color-border);
}

.action-icon {
  width: 40px;
  height: 40px;
  border-radius: var(--radius-md);
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.action-icon-blue { background: var(--color-info-light); color: var(--color-info); }
.action-icon-green { background: var(--color-success-light); color: var(--color-success); }
.action-icon-purple { background: var(--color-accent-light); color: var(--color-accent); }

.action-text {
  flex: 1;
}

.action-title {
  display: block;
  font-size: 0.875rem;
  font-weight: 600;
  color: var(--color-text-primary);
}

.action-desc {
  display: block;
  font-size: 0.75rem;
  color: var(--color-text-muted);
  margin-top: 0.125rem;
}

@media (max-width: 1024px) {
  .stats-grid { grid-template-columns: repeat(2, 1fr); }
  .content-grid { grid-template-columns: 1fr; }
}

@media (max-width: 640px) {
  .stats-grid { grid-template-columns: 1fr; }
}
</style>
