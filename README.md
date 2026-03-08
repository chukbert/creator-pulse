# CreatorPulse

AI-augmented storefront and analytics platform for digital product creators.

## Overview

CreatorPulse is a full-stack application consisting of:

- **Elixir/Phoenix Backend**: High-concurrency API with WebSocket support
- **Nuxt 3 Frontend**: SSR storefront for SEO optimization
- **Vue 3 Dashboard**: SPA for creator analytics
- **AI Analytics Agent**: Text-to-SQL with caching

## Project Structure

```
creator-pulse/
├── config/              # Phoenix configuration files
├── lib/
│   ├── creator_pulse/  # Core business logic
│   │   ├── ai/         # AI Text-to-SQL and Query Cache
│   │   └── *.ex        # Schemas and models
│   └── creator_pulse_web/  # Web controllers and views
├── nuxt/              # Nuxt 3 SSR storefront
├── dashboard/          # Vue 3 SPA dashboard
├── assets/             # Static assets
├── test/              # ExUnit tests
└── priv/              # Database migrations and seeds
```

## Prerequisites

- Elixir 1.16+
- Erlang/OTP 25+
- PostgreSQL 14+
- Node.js 18+

## Setup

1. Install dependencies:
   ```bash
   cd creator-pulse
   mix deps.get

   # Frontend
   cd nuxt && npm install
   cd ../dashboard && npm install
   ```

2. Create and migrate database:
   ```bash
   mix ecto.setup
   ```

3. Run the Phoenix server:
   ```bash
   mix phx.server
   ```

4. Run the frontend:
   ```bash
   # Terminal 1 - Nuxt store
   cd nuxt && npm run dev

   # Terminal 2 - Vue Dashboard
   cd dashboard && npm run dev
   ```

## API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/creators` | List all creators |
| GET | `/api/creators/:id` | Get creator with products |
| GET | `/api/products` | List active products |
| GET | `/api/products/:id` | Get product details |
| GET | `/api/analytics/summary/:creator_id` | Revenue summary |
| GET | `/api/analytics/revenue/:creator_id` | Revenue by day |
| POST | `/api/ai/query` | Text-to-SQL query |
| POST | `/api/ai/stream` | Streaming query |

## AI Analytics

The "Chat with Your Data" feature translates natural language to SQL:

Example queries:
- "How much did I sell?"
- "How many templates did I sell last week?"
- "What were my sales by product?"

## Testing

```bash
# Run all tests
mix test

# Run specific test file
mix test test/creator_test.exs

# Run with coverage
mix test --cover
```

## Docker

Build and run with Docker:

```bash
docker build -t creator-pulse .
docker run -p 4000:4000 creator-pulse
```

## Technology Stack

| Layer | Technology |
|-------|------------|
| Backend | Elixir, Phoenix |
| Database | PostgreSQL, Ecto |
| AI | OpenAI API |
| Frontend (Store) | Nuxt 3 |
| Frontend (Dashboard) | Vue 3 |
| Styling | Tailwind CSS |

## License

MIT
