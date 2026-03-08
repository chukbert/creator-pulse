import { defineStore } from 'pinia'
import { ref, computed } from 'vue'

const API_BASE = '/api'

interface Summary {
    monthly_revenue: number
    weekly_revenue: number
    transaction_count: number
    page_views: number
    conversion_rate: number
    product_count: number
}

interface RevenueItem {
    date: string
    revenue: number
}

interface ProductSale {
    product_id: string
    title: string
    product_type: string
    sales_count: number
    revenue: number
}

interface TypeDistribution {
    product_type: string
    sales_count: number
    revenue: number
}

interface Product {
    id: string
    title: string
    product_type: string
    price_idr: number
    is_active: boolean
}

interface Creator {
    id: string
    name: string
    email: string
}

interface ChatMessage {
    role: 'user' | 'assistant'
    content: string
    timestamp: Date
    chartData?: {
        chartType: string
        columns: string[]
        rows: any[][]
    }
    sql?: string
    cached?: boolean
}

export const useDashboardStore = defineStore('dashboard', () => {
    // State
    const creatorId = ref<string | null>(null)
    const creators = ref<Creator[]>([])
    const summary = ref<Summary | null>(null)
    const revenueData = ref<RevenueItem[]>([])
    const productSales = ref<ProductSale[]>([])
    const typeDistribution = ref<TypeDistribution[]>([])
    const products = ref<Product[]>([])
    const chatMessages = ref<ChatMessage[]>([])

    // Loading states
    const loadingSummary = ref(false)
    const loadingRevenue = ref(false)
    const loadingProductSales = ref(false)
    const loadingProducts = ref(false)
    const loadingChat = ref(false)

    // Error states
    const errorSummary = ref<string | null>(null)
    const errorRevenue = ref<string | null>(null)

    // Computed
    const formattedMonthlyRevenue = computed(() => formatCurrency(summary.value?.monthly_revenue))
    const formattedWeeklyRevenue = computed(() => formatCurrency(summary.value?.weekly_revenue))

    // Bootstrap: fetch first creator's ID
    async function initCreator() {
        try {
            const res = await fetch(`${API_BASE}/creators`)
            const data = await res.json()
            if (data.data?.length > 0) {
                creators.value = data.data
                if (!creatorId.value) {
                    creatorId.value = data.data[0].id
                }
                return creatorId.value
            }
        } catch (e) {
            console.error('Failed to load creators:', e)
        }
        return null
    }

    async function setCreatorId(id: string) {
        creatorId.value = id
        await Promise.all([
            fetchSummary(),
            fetchRevenue(),
            fetchProductSales(),
            fetchTypeDistribution(),
            fetchProducts()
        ])
    }

    // Actions
    async function fetchSummary() {
        if (!creatorId.value) await initCreator()
        if (!creatorId.value) return
        loadingSummary.value = true
        errorSummary.value = null
        try {
            const res = await fetch(`${API_BASE}/analytics/summary/${creatorId.value}`)
            const data = await res.json()
            summary.value = data.data
        } catch (e) {
            errorSummary.value = 'Failed to load summary'
            console.error('Failed to load summary:', e)
        } finally {
            loadingSummary.value = false
        }
    }

    async function fetchRevenue() {
        if (!creatorId.value) await initCreator()
        if (!creatorId.value) return
        loadingRevenue.value = true
        errorRevenue.value = null
        try {
            const res = await fetch(`${API_BASE}/analytics/revenue/${creatorId.value}`)
            const data = await res.json()
            revenueData.value = data.data
        } catch (e) {
            errorRevenue.value = 'Failed to load revenue data'
            console.error('Failed to load revenue:', e)
        } finally {
            loadingRevenue.value = false
        }
    }

    async function fetchProductSales() {
        if (!creatorId.value) await initCreator()
        if (!creatorId.value) return
        loadingProductSales.value = true
        try {
            const res = await fetch(`${API_BASE}/analytics/product-sales/${creatorId.value}`)
            const data = await res.json()
            productSales.value = data.data
        } catch (e) {
            console.error('Failed to load product sales:', e)
        } finally {
            loadingProductSales.value = false
        }
    }

    async function fetchTypeDistribution() {
        if (!creatorId.value) await initCreator()
        if (!creatorId.value) return
        try {
            const res = await fetch(`${API_BASE}/analytics/type-distribution/${creatorId.value}`)
            const data = await res.json()
            typeDistribution.value = data.data
        } catch (e) {
            console.error('Failed to load type distribution:', e)
        }
    }

    async function fetchProducts() {
        console.log('fetchProducts called', { creatorId: creatorId.value })
        if (!creatorId.value) {
            console.log('No creatorId, calling initCreator...')
            await initCreator()
        }
        if (!creatorId.value) {
            console.log('Still no creatorId, aborting fetchProducts.')
            return
        }
        console.log('Proceeding to fetch products for creator:', creatorId.value)
        loadingProducts.value = true
        try {
            console.log(`Fetching from: ${API_BASE}/products?creator_id=${creatorId.value}`)
            const res = await fetch(`${API_BASE}/products?creator_id=${creatorId.value}`)
            const data = await res.json()
            console.log('Products fetched successfully:', data.data)
            products.value = data.data
        } catch (e) {
            console.error('Failed to load products:', e)
        } finally {
            loadingProducts.value = false
        }
    }

    async function sendAIQuery(question: string) {
        chatMessages.value.push({
            role: 'user',
            content: question,
            timestamp: new Date()
        })

        loadingChat.value = true

        try {
            if (!creatorId.value) await initCreator()
            const res = await fetch(`${API_BASE}/ai/query`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ question, creator_id: creatorId.value })
            })

            const data = await res.json()

            if (data.error) {
                chatMessages.value.push({
                    role: 'assistant',
                    content: data.error.message || 'An error occurred.',
                    timestamp: new Date()
                })
                return
            }

            if (data.data) {
                const result = data.data
                let content = ''

                if (result.result?.rows?.length > 0) {
                    if (result.chart_type === 'number' && result.result.rows.length === 1) {
                        const cols = result.result.columns
                        const row = result.result.rows[0]
                        content = cols.map((c: string, i: number) =>
                            `${c.replace(/_/g, ' ')}: ${formatCellValue(row[i], c)}`
                        ).join('\n')
                    } else {
                        content = `Found ${result.result.row_count} result(s).`
                    }

                    chatMessages.value.push({
                        role: 'assistant',
                        content,
                        timestamp: new Date(),
                        chartData: {
                            chartType: result.chart_type || 'table',
                            columns: result.result.columns,
                            rows: result.result.rows
                        },
                        sql: result.sql,
                        cached: result.cached
                    })
                } else {
                    chatMessages.value.push({
                        role: 'assistant',
                        content: 'No results found for your query.',
                        timestamp: new Date()
                    })
                }
            }
        } catch (e) {
            chatMessages.value.push({
                role: 'assistant',
                content: 'Sorry, I encountered an error processing your query.',
                timestamp: new Date()
            })
        } finally {
            loadingChat.value = false
        }
    }

    // Utilities
    function formatCurrency(value?: number | null): string {
        if (!value) return 'Rp 0'
        return `Rp ${value.toLocaleString('id-ID')}`
    }

    function formatCellValue(value: any, colName: string): string {
        if (value === null || value === undefined) return '-'
        if (typeof value === 'number') {
            if (colName.includes('revenue') || colName.includes('amount') || colName.includes('idr')) {
                return `Rp ${value.toLocaleString('id-ID')}`
            }
            return value.toLocaleString('id-ID')
        }
        return String(value)
    }

    return {
        // State
        creatorId,
        creators,
        summary,
        revenueData,
        productSales,
        typeDistribution,
        products,
        chatMessages,

        // Loading
        loadingSummary,
        loadingRevenue,
        loadingProductSales,
        loadingProducts,
        loadingChat,

        // Errors
        errorSummary,
        errorRevenue,

        // Computed
        formattedMonthlyRevenue,
        formattedWeeklyRevenue,

        // Actions
        fetchSummary,
        fetchRevenue,
        fetchProductSales,
        fetchTypeDistribution,
        fetchProducts,
        sendAIQuery,
        setCreatorId,
        initCreator,
        formatCurrency,
    }
})
