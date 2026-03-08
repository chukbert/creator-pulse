<template>
  <div class="store-layout">
    <!-- Header -->
    <header class="store-header">
      <div class="header-inner">
        <NuxtLink to="/" class="header-logo">
          <div class="logo-mark">
            <svg width="22" height="22" viewBox="0 0 24 24" fill="none">
              <path d="M13 2L3 14h9l-1 8 10-12h-9l1-8z" fill="url(#lg)" />
              <defs>
                <linearGradient id="lg" x1="3" y1="2" x2="21" y2="22">
                  <stop stop-color="#818cf8" />
                  <stop offset="1" stop-color="#6366f1" />
                </linearGradient>
              </defs>
            </svg>
          </div>
          <span class="logo-name">CreatorPulse</span>
        </NuxtLink>
        <nav class="header-nav">
          <NuxtLink to="/" class="nav-link">Home</NuxtLink>
          <a href="http://localhost:3000/" class="nav-link nav-cta">Dashboard →</a>
        </nav>
      </div>
    </header>

    <!-- Page Content -->
    <main>
      <slot />
    </main>

    <!-- Footer -->
    <footer class="store-footer">
      <div class="footer-inner">
        <div class="footer-brand">
          <span class="footer-logo">CreatorPulse</span>
          <p class="footer-tagline">AI-powered storefront for digital product creators.</p>
        </div>
        <div class="footer-links">
          <div class="footer-col">
            <h4>Platform</h4>
            <NuxtLink to="/">Home</NuxtLink>
            <a href="http://localhost:3000/">Dashboard</a>
          </div>
          <div class="footer-col">
            <h4>Product Types</h4>
            <span>E-Books</span>
            <span>Courses</span>
            <span>Templates</span>
            <span>Software</span>
          </div>
        </div>
      </div>
      <div class="footer-bottom">
        <p>&copy; {{ new Date().getFullYear() }} CreatorPulse. Built with Nuxt 3, Vue 3, Elixir &amp; Phoenix.</p>
      </div>
    </footer>
  </div>
</template>

<style>
@import url('https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800;900&display=swap');

:root {
  --sf-accent: #6366f1;
  --sf-accent-hover: #818cf8;
  --sf-accent-light: rgba(99, 102, 241, 0.08);
  --sf-dark: #0f172a;
  --sf-text: #1e293b;
  --sf-text-secondary: #64748b;
  --sf-text-muted: #94a3b8;
  --sf-bg: #f8fafc;
  --sf-card: #ffffff;
  --sf-border: #e2e8f0;
  --sf-success: #10b981;
  --sf-radius: 12px;
  --sf-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05), 0 2px 4px -2px rgba(0, 0, 0, 0.03);
  --sf-shadow-lg: 0 10px 15px -3px rgba(0, 0, 0, 0.07), 0 4px 6px -4px rgba(0, 0, 0, 0.04);
}

* { box-sizing: border-box; margin: 0; padding: 0; }

html {
  font-size: 16px;
  -webkit-font-smoothing: antialiased;
}

body {
  font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
  background: var(--sf-bg);
  color: var(--sf-text);
  line-height: 1.6;
}

a { color: inherit; text-decoration: none; }
</style>

<style scoped>
.store-layout {
  min-height: 100vh;
  display: flex;
  flex-direction: column;
}

/* Header */
.store-header {
  position: sticky;
  top: 0;
  z-index: 50;
  background: rgba(255, 255, 255, 0.85);
  backdrop-filter: blur(12px);
  border-bottom: 1px solid var(--sf-border);
}

.header-inner {
  max-width: 1200px;
  margin: 0 auto;
  padding: 0 1.5rem;
  height: 64px;
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.header-logo {
  display: flex;
  align-items: center;
  gap: 0.625rem;
}

.logo-mark {
  width: 34px;
  height: 34px;
  background: var(--sf-accent-light);
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.logo-name {
  font-size: 1.125rem;
  font-weight: 800;
  color: var(--sf-dark);
  letter-spacing: -0.025em;
}

.header-nav {
  display: flex;
  align-items: center;
  gap: 1.5rem;
}

.nav-link {
  font-size: 0.875rem;
  font-weight: 500;
  color: var(--sf-text-secondary);
  transition: color 0.15s;
}

.nav-link:hover {
  color: var(--sf-dark);
}

.nav-cta {
  padding: 0.5rem 1rem;
  background: var(--sf-dark);
  color: white !important;
  border-radius: 8px;
  font-weight: 600;
  transition: background 0.15s, transform 0.15s;
}

.nav-cta:hover {
  background: #1e293b;
  transform: translateY(-1px);
}

/* Footer */
.store-footer {
  margin-top: auto;
  background: var(--sf-dark);
  color: var(--sf-text-muted);
  padding-top: 3rem;
}

.footer-inner {
  max-width: 1200px;
  margin: 0 auto;
  padding: 0 1.5rem;
  display: flex;
  justify-content: space-between;
  gap: 3rem;
  flex-wrap: wrap;
}

.footer-brand {
  max-width: 320px;
}

.footer-logo {
  font-size: 1.125rem;
  font-weight: 800;
  color: white;
}

.footer-tagline {
  font-size: 0.8125rem;
  margin-top: 0.5rem;
  line-height: 1.6;
}

.footer-links {
  display: flex;
  gap: 3rem;
}

.footer-col {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

.footer-col h4 {
  font-size: 0.75rem;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.06em;
  color: white;
  margin-bottom: 0.25rem;
}

.footer-col a, .footer-col span {
  font-size: 0.8125rem;
  color: var(--sf-text-muted);
  transition: color 0.15s;
}

.footer-col a:hover {
  color: white;
}

.footer-bottom {
  max-width: 1200px;
  margin: 2rem auto 0;
  padding: 1.5rem;
  border-top: 1px solid rgba(255, 255, 255, 0.08);
  text-align: center;
  font-size: 0.75rem;
}

@media (max-width: 640px) {
  .footer-inner { flex-direction: column; gap: 2rem; }
  .footer-links { flex-direction: column; gap: 1.5rem; }
}
</style>
