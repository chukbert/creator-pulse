<template>
  <div class="dynamic-chart">
    <Line v-if="chartType === 'line'" :data="chartData" :options="chartOptions" />
    <Bar v-else-if="chartType === 'bar'" :data="chartData" :options="chartOptions" />
    <Pie v-else-if="chartType === 'pie'" :data="chartData" :options="pieOptions" />
    <div v-else-if="chartType === 'number'" class="number-display">
      <span class="number-value">{{ formatNumber(numberValue) }}</span>
      <span class="number-label">{{ numberLabel }}</span>
    </div>
    <div v-else class="table-display">
      <table class="data-table">
        <thead>
          <tr>
            <th v-for="col in columns" :key="col">{{ formatColumnName(col) }}</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="(row, idx) in rows" :key="idx">
            <td v-for="(cell, cIdx) in row" :key="cIdx">{{ formatCell(cell, columns[cIdx]) }}</td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed } from 'vue'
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

ChartJS.register(CategoryScale, LinearScale, PointElement, LineElement, BarElement, ArcElement, Title, Tooltip, Legend, Filler)

const props = defineProps<{
  chartType: 'line' | 'bar' | 'pie' | 'number' | 'table'
  columns: string[]
  rows: any[][]
}>()

const colors = [
  '#6366f1', '#8b5cf6', '#a78bfa',
  '#3b82f6', '#60a5fa',
  '#10b981', '#34d399',
  '#f59e0b', '#fbbf24',
  '#ef4444', '#f87171'
]

const labels = computed(() => props.rows.map(r => String(r[0])))
const dataValues = computed(() => props.rows.map(r => Number(r[1]) || 0))

const numberValue = computed(() => {
  if (props.rows.length > 0 && props.rows[0].length > 0) {
    return props.rows[0][props.rows[0].length - 1]
  }
  return 0
})

const numberLabel = computed(() => {
  if (props.columns.length > 0) {
    return formatColumnName(props.columns[props.columns.length - 1])
  }
  return ''
})

const chartData = computed(() => ({
  labels: labels.value,
  datasets: [{
    label: props.columns.length > 1 ? formatColumnName(props.columns[1]) : 'Value',
    data: dataValues.value,
    borderColor: colors[0],
    backgroundColor: props.chartType === 'bar'
      ? colors.slice(0, props.rows.length)
      : `${colors[0]}20`,
    fill: props.chartType === 'line',
    tension: 0.4,
    borderWidth: 2,
    borderRadius: props.chartType === 'bar' ? 6 : 0,
    pointRadius: props.chartType === 'line' ? 3 : 0,
    pointHoverRadius: props.chartType === 'line' ? 6 : 0,
  }]
}))

const chartOptions = {
  responsive: true,
  maintainAspectRatio: false,
  plugins: {
    legend: { display: false },
    tooltip: {
      backgroundColor: '#0f172a',
      titleColor: '#f8fafc',
      bodyColor: '#cbd5e1',
      borderColor: '#334155',
      borderWidth: 1,
      padding: 12,
      cornerRadius: 8,
      titleFont: { weight: '600' as const },
    }
  },
  scales: {
    x: {
      grid: { display: false },
      ticks: { color: '#94a3b8', font: { size: 11 } },
      border: { display: false }
    },
    y: {
      grid: { color: '#f1f5f9' },
      ticks: { color: '#94a3b8', font: { size: 11 } },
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
        font: { size: 12 }
      }
    },
    tooltip: {
      backgroundColor: '#0f172a',
      titleColor: '#f8fafc',
      bodyColor: '#cbd5e1',
      padding: 12,
      cornerRadius: 8,
    }
  }
}

function formatColumnName(col: string): string {
  return col.replace(/_/g, ' ').replace(/\b\w/g, c => c.toUpperCase())
}

function formatCell(value: any, colName: string): string {
  if (value === null || value === undefined) return '-'
  if (typeof value === 'number') {
    if (colName.includes('revenue') || colName.includes('amount') || colName.includes('idr')) {
      return `Rp ${value.toLocaleString('id-ID')}`
    }
    return value.toLocaleString('id-ID')
  }
  return String(value)
}

function formatNumber(value: any): string {
  const num = Number(value)
  if (isNaN(num)) return String(value)
  return `Rp ${num.toLocaleString('id-ID')}`
}
</script>

<style scoped>
.dynamic-chart {
  width: 100%;
  min-height: 200px;
}

.number-display {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 2rem 1rem;
  text-align: center;
}

.number-value {
  font-size: 2.5rem;
  font-weight: 800;
  color: var(--color-accent);
  letter-spacing: -0.02em;
}

.number-label {
  font-size: 0.875rem;
  color: var(--color-text-muted);
  margin-top: 0.5rem;
  text-transform: capitalize;
}

.table-display {
  overflow-x: auto;
  border-radius: var(--radius-md);
  width: 100%;
  max-height: 400px;
  overflow-y: auto;
}

.data-table {
  width: 100%;
  border-collapse: collapse;
  white-space: nowrap;
}
</style>
