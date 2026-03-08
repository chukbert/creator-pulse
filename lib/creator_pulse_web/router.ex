defmodule CreatorPulseWeb.Router do
  use CreatorPulseWeb, :router

  pipeline :api do
    plug :accepts, ["json"]
    plug CreatorPulseWeb.Plugs.CORS
  end

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  scope "/api", CreatorPulseWeb do
    pipe_through :api

    # Products
    get "/products", ProductController, :index
    get "/products/:id", ProductController, :show

    # Transactions
    get "/transactions", TransactionController, :index
    get "/transactions/by-product/:product_id", TransactionController, :by_product
    post "/checkout", CheckoutController, :create

    # Analytics
    get "/analytics/summary/:creator_id", AnalyticsController, :summary
    get "/analytics/revenue/:creator_id", AnalyticsController, :revenue
    get "/analytics/product-sales/:creator_id", AnalyticsController, :product_sales
    get "/analytics/type-distribution/:creator_id", AnalyticsController, :type_distribution

    # Creators
    get "/creators", CreatorController, :index
    get "/creators/:id", CreatorController, :show

    # AI Chat
    post "/ai/query", AIController, :query
    post "/ai/stream", AIController, :stream
  end

  scope "/", CreatorPulseWeb do
    pipe_through :browser

    # Home page with SSR storefront templates
    get "/", PageController, :home

    # Vue SPA Dashboard (catch-all for SPA routes)
    get "/dashboard", PageController, :dashboard
    get "/dashboard/*path", PageController, :dashboard

    # Storefront dynamic routes (server-rendered)
    get "/store/:creator_id", PageController, :store
    get "/product/:id", PageController, :product
  end

  if Application.compile_env(:creator_pulse, :dev_routes) do
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through [:browser, :fetch_session]

      live_dashboard "/dashboard", metrics: CreatorPulse.Telemetry
    end
  end
end
