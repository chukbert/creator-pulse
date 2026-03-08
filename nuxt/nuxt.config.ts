export default defineNuxtConfig({
  devtools: { enabled: true },

  modules: [
    '@nuxtjs/tailwindcss',
    '@nuxt/image',
  ],

  runtimeConfig: {
    public: {
      apiBase: process.env.API_BASE_URL || '/api',
    }
  },

  app: {
    head: {
      htmlAttrs: { lang: 'en' },
      title: 'CreatorPulse — AI-Powered Digital Product Store',
      meta: [
        { charset: 'utf-8' },
        { name: 'viewport', content: 'width=device-width, initial-scale=1' },
        { name: 'description', content: 'Sell digital products and get AI-powered sales analytics. E-books, courses, templates, and software with natural language query insights.' },
        { property: 'og:title', content: 'CreatorPulse — AI-Powered Digital Product Store' },
        { property: 'og:description', content: 'Sell digital products and get AI-powered sales analytics.' },
        { property: 'og:type', content: 'website' },
        { name: 'twitter:card', content: 'summary_large_image' },
      ],
      link: [
        { rel: 'icon', type: 'image/x-icon', href: '/favicon.ico' },
        { rel: 'preconnect', href: 'https://fonts.googleapis.com' },
        { rel: 'preconnect', href: 'https://fonts.gstatic.com', crossorigin: '' },
      ]
    }
  },

  routeRules: {
    '/': { prerender: true },
    '/api/**': { proxy: 'http://localhost:4000/api/**' }
  },

  nitro: {
    preset: 'node-server'
  },

  compatibilityDate: '2025-01-01',
})
