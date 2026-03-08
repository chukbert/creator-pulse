<template>
  <div class="analytics-page">
    <div class="page-header">
      <div>
        <h1 class="page-title">Analytics</h1>
        <p class="page-subtitle">Revenue trends, product performance, and sales breakdown.</p>
      </div>
    </div>

    <!-- Charts Grid -->
    <div class="charts-grid">
      <!-- Revenue Line Chart -->
      <div class="card fade-in">
        <div class="card-header">
          <h2 class="card-title">Revenue (Last 30 Days)</h2>
        </div>
        <div class="card-body">
          <div class="chart-container">
            <template v-if="store.loadingRevenue">
              <div class="skeleton" style="height: 300px;"></div>
            </template>
            <template v-else>
              <Line v-if="revenueChartData" :data="revenueChartData" :options="lineOptions" />
            </template>
          </div>
        </div>
      </div>

      <!-- Product Sales Bar Chart (REAL DATA) -->
      <div class="card fade-in">
        <div class="card-header">
          <h2 class="card-title">Sales by Product</h2>
        </div>
        <div class="card-body">
          <div class="chart-container">
            <template v-if="store.loadingProductSales">
              <div class="skeleton" style="height: 300px;"></div>
            </template>
            <template v-else>
              <Bar v-if="salesChartData" :data="salesChartData" :options="barOptions" />
            </template>
          </div>
        </div>
      </div>
    </div>

    <!-- Second Row -->
    <div class="charts-grid mt-grid">
      <!-- Type Distribution Pie -->
      <div class="card fade-in">
        <div class="card-header">
          <h2 class="card-title">Revenue by Product Type</h2>
        </div>
        <div class="card-body">
          <div class="chart-container chart-container-pie">
            <Pie v-if="typeChartData" :data="typeChartData" :options="pieOptions" />
          </div>
        </div>
      </div>

      <!-- Revenue Table -->
      <div class="card fade-in">
        <div class="card-header">
          <h2 class="card-title">Daily Revenue Data</h2>
        </div>
        <div class="card-body table-body">
          <div class="table-wrap">
            <table class="data-table">
              <thead>
                <tr>
                  <th>Date</th>
                  <th style="text-align:right">Revenue</th>
                </tr>
              </thead>
              <tbody>
                <tr v-for="item in store.revenueData" :key="item.date">
                  <td>{{ item.date }}</td>
                  <td style="text-align:right">{{ store.formatCurrency(item.revenue) }}</td>
                </tr>
                <tr v-if="store.revenueData.length === 0">
                  <td colspan="2" class="empty-cell">No data available</td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted } from 'vue'
import { Line, Bar, Pie } from 'vue-chartjs'
import {
  Chart as ChartJS,
  CategoryScale,
  LinearScale,
  PointElement,
  LineElement,
  BarElement,
  ArcElement,
  Title,
  Tooltip,
  Legend,
  Filler
} from 'chart.js'
import { useDashboardStore } from '../stores/dashboard'

ChartJS.register(CategoryScale, LinearScale, PointElement, LineElement, BarElement, ArcElement, Title, Tooltip, Legend, Filler)

const store = useDashboardStore()

onMounted(() => {
  store.fetchRevenue()
  store.fetchProductSales()
  store.fetchTypeDistribution()
})

const chartColors = ['#6366f1', '#8b5cf6', '#3b82f6', '#10b981', '#f59e0b', '#ef4444', '#ec4899', '#06b6d4']

const revenueChartData = computed(() => {
  if (!store.revenueData.length) return null
  return {
    labels: store.revenueData.map(d => d.date),
    datasets: [{
      label: 'Revenue',
      data: store.revenueData.map(d => d.revenue),
      borderColor: '#6366f1',
      backgroundColor: 'rgba(99, 102, 241, 0.08)',
      fill: true,
      tension: 0.4,
      borderWidth: 2.5,
      pointRadius: 2,
      pointHoverRadius: 6,
      pointBackgroundColor: '#6366f1',
      pointHoverBackgroundColor: '#6366f1',
      pointBorderWidth: 0,
    }]
  }
})

const salesChartData = computed(() => {
  if (!store.productSales.length) return null
  const top = store.productSales.slice(0, 8)
  return {
    labels: top.map(p => {
      // Truncate long titles
      const t = p.title.length > 20 ? p.title.slice(0, 20) + '…' : p.title
      return t
    }),
    datasets: [{
      label: 'Revenue',
      data: top.map(p => p.revenue),
      backgroundColor: chartColors.slice(0, top.length),
      borderRadius: 6,
      borderSkipped: false,
    }]
  }
})

const typeChartData = computed(() => {
  if (!store.typeDistribution.length) return null
  return {
    labels: store.typeDistribution.map(t => t.product_type.charAt(0).toUpperCase() + t.product_type.slice(1)),
    datasets: [{
      data: store.typeDistribution.map(t => t.revenue),
      backgroundColor: ['#6366f1', '#3b82f6', '#10b981', '#f59e0b'],
      borderWidth: 0,
      hoverOffset: 8,
    }]
  }
})

const tooltipConfig = {
  backgroundColor: '#0f172a',
  titleColor: '#f8fafc',
  bodyColor: '#cbd5e1',
  borderColor: '#334155',
  borderWidth: 1,
  padding: 12,
  cornerRadius: 8,
  titleFont: { weight: '600' as const },
}

const lineOptions = {
  responsive: true,
  maintainAspectRatio: false,
  plugins: {
    legend: { display: false },
    tooltip: tooltipConfig
  },
  scales: {
    x: {
      grid: { display: false },
      ticks: { color: '#94a3b8', font: { size: 11 }, maxTicksLimit: 10 },
      border: { display: false }
    },
    y: {
      grid: { color: '#f1f5f9' },
      ticks: { color: '#94a3b8', font: { size: 11 } },
      border: { display: false }
    }
  }
}

const barOptions = {
  responsive: true,
  maintainAspectRatio: false,
  indexAxis: 'y' as const,
  plugins: {
    legend: { display: false },
    tooltip: tooltipConfig
  },
  scales: {
    x: {
      grid: { color: '#f1f5f9' },
      ticks: { color: '#94a3b8', font: { size: 11 } },
      border: { display: false }
    },
    y: {
      grid: { display: false },
      ticks: { color: '#64748b', font: { size: 11 } },
      border: { display: false }
    }
  }
}

const pieOptions = {
  responsive: true,
  maintainAspectRatio: false,
  plugins: {
    legend: {
      position: 'bottom' as const,
      labels: {
        padding: 16,
        usePointStyle: true,
        pointStyle: 'circle',
        font: { size: 12, weight: '500' as const }
      }
    },
    tooltip: tooltipConfig
  }
}
</script>

<style scoped>
.analytics-page {
  max-width: 1280px;
  margin: 0 auto;
}

.charts-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 1.5rem;
}

.mt-grid {
  margin-top: 1.5rem;
}

.chart-container {
  height: 320px;
}

.chart-container-pie {
  height: 300px;
}

.table-body {
  padding: 0 !important;
}

.table-wrap {
  max-height: 360px;
  overflow-y: auto;
}

.empty-cell {
  text-align: center;
  color: var(--color-text-muted);
  padding: 2rem !important;
}

@media (max-width: 1024px) {
  .charts-grid { grid-template-columns: 1fr; }
}
</style>
