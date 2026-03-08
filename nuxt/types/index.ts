export interface Creator {
  id: string
  name: string
  email: string
  products?: Product[]
}

export interface Product {
  id: string
  creator_id: string
  title: string
  product_type: 'ebook' | 'course' | 'template' | 'software'
  price_idr: number
  is_active: boolean
}

export interface Transaction {
  id: string
  product_id: string
  buyer_email: string
  amount_paid_idr: number
  status: 'pending' | 'success' | 'failed' | 'refunded'
  purchased_at: string
  product?: Product
}

export interface AnalyticsSummary {
  monthly_revenue: number
  weekly_revenue: number
  transaction_count: number
  page_views: number
  conversion_rate: number
}

export interface RevenueData {
  date: string
  revenue: number
}

export interface AIQueryResult {
  question: string
  sql: string
  result: {
    columns: string[]
    rows: any[][]
    row_count: number
  }
  cached: boolean
}
