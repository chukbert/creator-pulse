# Product Requirements Document (PRD): CreatorPulse

## 1. Product Overview

**CreatorPulse** is an AI-augmented storefront and analytics platform designed for digital product creators. It solves a critical pain point for creators: understanding sales data without needing complex spreadsheet skills.

The platform consists of a public-facing, SEO-optimized product storefront and a private creator dashboard featuring an autonomous "Chat with Your Data" AI agent. This agent utilizes a Text-to-SQL architecture, allowing creators to type natural language queries to instantly generate sales analytics, charts, and business insights.

## 2. Target Audience & Business Alignment

* **Target Users:** Digital creators selling e-books, courses, templates, and software licenses.
* **Business Goal:** Demonstrate a deep understanding of Scalev's core business model (digital product delivery) while showcasing senior-level proficiency in their exact technical stack, including AI-augmented development workflows.

## 3. Core Features & Requirements

### 3.1. Public Storefront (SEO & Conversion Focused)

* **Product Listings:** High-performance, Server-Side Rendered (SSR) pages displaying a creator's digital products.
* **Checkout Flow UI:** Responsive and modern checkout interface components.
* **Tech Justification:** Proves mastery of **Nuxt 3 SSR** for SEO-critical pages and **Vue 3** for interactive UI components.

### 3.2. Private Creator Dashboard

* **Sales Overview:** Real-time metrics of daily/monthly revenue.
* **Interactive UI:** Seamless dashboard navigation without full page reloads.
* **Tech Justification:** Demonstrates proficiency in **Vue 3 (Composition API)** and Single Page Application (SPA) state management.

### 3.3. "Chat with Your Data" (AI Analytics Agent)

* **Natural Language to SQL:** Creators can type questions like, *"How many Notion templates did I sell last week compared to this week?"* The system translates this into a secure, read-only SQL query, executes it, and returns the data.
* **Dynamic Data Visualization:** The frontend receives the JSON payload and dynamically renders the appropriate chart (bar, line, or pie chart) based on the AI's recommendation.
* **Query Caching:** Frequently asked questions are cached in memory to reduce database load and LLM API costs.
* **Tech Justification:** Showcases **Elixir** and **Phoenix** backend architecture. Uses **OTP/GenServers** for the caching layer and background LLM API calls. Demonstrates advanced **PostgreSQL** knowledge through secure query execution.

---

## 4. Technical Stack Specifications

| Layer | Technology | Purpose & Scalev Alignment |
| --- | --- | --- |
| **Backend** | Elixir & Phoenix | High-concurrency API handling, WebSockets for real-time AI chat streams. |
| **State & Concurrency** | OTP (GenServers) | In-memory caching for AI queries, background processing for analytics. |
| **Database** | PostgreSQL & Ecto | Relational data storage, complex query execution, and schema migrations. |
| **Frontend (Public)** | Nuxt 3 (SSR) | SEO-friendly storefront generation and routing middleware. |
| **Frontend (Private)** | Vue 3 (Composition API) | Highly interactive dashboard components and dynamic AI chart rendering. |
| **AI Integration** | OpenAI/Anthropic API | LLM engine for Text-to-SQL translation. |
| **Dev Workflow** | Claude Code | AI-augmented coding, refactoring, and test generation (Explicit JD requirement). |

---

## 5. Database Schema (PostgreSQL via Ecto)

To support the Text-to-SQL feature, the database must represent a realistic digital product platform.

### 5.1. `creators`

Stores the platform users (sellers).

* `id` (UUID, Primary Key)
* `name` (String)
* `email` (String, Unique)
* `inserted_at` (Timestamp)
* `updated_at` (Timestamp)

### 5.2. `products`

Stores the digital items available for sale.

* `id` (UUID, Primary Key)
* `creator_id` (UUID, Foreign Key -> creators.id, Indexed)
* `title` (String)
* `product_type` (Enum: 'ebook', 'course', 'template', 'software')
* `price_idr` (Integer)
* `is_active` (Boolean, Default: true)
* `inserted_at` (Timestamp)
* `updated_at` (Timestamp)

### 5.3. `transactions`

Records every purchase. **This is the primary target for AI analytics.**

* `id` (UUID, Primary Key)
* `product_id` (UUID, Foreign Key -> products.id, Indexed)
* `buyer_email` (String)
* `amount_paid_idr` (Integer)
* `status` (Enum: 'pending', 'success', 'failed', 'refunded', Indexed)
* `purchased_at` (Timestamp, Indexed for time-series queries)

### 5.4. `page_views` (Analytics Data)

Tracks traffic to storefronts to allow conversion rate queries.

* `id` (UUID, Primary Key)
* `product_id` (UUID, Foreign Key -> products.id, Indexed)
* `visitor_id` (String/Hash)
* `viewed_at` (Timestamp, Indexed)

### 5.5. Database Security & Optimization (Crucial for AI)

* **Read-Only Role:** The Elixir backend will utilize a specific restricted database role (`analytics_reader`) when executing the raw SQL generated by the AI to prevent accidental `DROP`, `UPDATE`, or `DELETE` commands (SQL Injection mitigation).
* **Indexing:** B-Tree indexes will be applied to `purchased_at`, `status`, and `creator_id` to ensure AI-generated aggregations run in milliseconds.

---

## 6. AI-Augmented Development Workflow (Claude Code)

To fulfill the specific "Proficient with Claude Code workflows" requirement, the development process will strictly adhere to the following steps, which will be documented in the final repository:

1. **Scaffolding:** Use Claude Code to generate the Elixir/Phoenix boilerplate and Ecto migration files based on this PRD.
2. **Mock Data Generation:** Utilize AI to seed the PostgreSQL database with 10,000+ realistic transaction records spanning 6 months to ensure the analytics dashboard has meaningful data to query.
3. **Refactoring:** Use AI to refactor standard Vue components into Vue 3 Composition API using `<script setup>`.
4. **QA & Testing:** Prompt Claude Code to generate `ExUnit` tests for the Elixir GenServer caching logic and `Vitest` for Vue component rendering.


