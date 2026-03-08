# E2E Tests for CreatorPulse

## Test Scenarios

### 1. Home Page
- [ ] Loads home page successfully
- [ ] Displays featured creators
- [ ] Navigation links work correctly

### 2. Store Page
- [ ] Store page loads for valid creator
- [ ] Products are displayed correctly
- [ ] Product cards have correct information

### 3. Product Detail Page
- [ ] Product detail page loads
- [ ] Price displays correctly in IDR format
- [ ] Back navigation works

### 4. Creator Dashboard
- [ ] Dashboard loads successfully
- [ ] Analytics summary displays
- [ ] AI chat component initializes

### 5. API Endpoints
- [ ] GET /api/creators returns all creators
- [ ] GET /api/creators/:id returns creator with products
- [ ] GET /api/products returns all products
- [ ] GET /api/products/:id returns single product
- [ ] GET /api/analytics/summary/:id returns summary
- [ ] POST /api/ai/query processes queries

### 6. AI Chat
- [ ] Can ask revenue questions
- [ ] Can ask count questions
- [ ] Handles unknown queries gracefully
- [ ] Results are cached

### 7. Edge Cases
- [ ] 404 page for invalid creator
- [ ] 404 page for invalid product
- [ ] Empty store displays message

### 8. Performance
- [ ] Page load under 2 seconds
- [ ] API response under 500ms

### 9. Mobile Responsiveness
- [ ] Store grid adapts to screen size
- [ ] Dashboard sidebar collapses

### 10. Data Integrity
- [ ] Page views are logged
- [ ] Transaction data persists correctly
