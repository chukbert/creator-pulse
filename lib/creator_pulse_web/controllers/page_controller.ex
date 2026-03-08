defmodule CreatorPulseWeb.PageController do
  use CreatorPulseWeb, :controller
  alias CreatorPulse.{Repo, Creator, Product, PageView}
  import Ecto.Query

  plug :put_layout, false

  # Vue SPA Dashboard
  def dashboard(conn, _params) do
    conn
    |> put_resp_content_type("text/html")
    |> send_file(200, Application.app_dir(:creator_pulse, "priv/static/dashboard/index.html"))
  end

  # Nuxt Static Storefront
  def storefront(conn, _params) do
    conn
    |> put_resp_content_type("text/html")
    |> send_file(200, Application.app_dir(:creator_pulse, "priv/static/index.html"))
  end

  def home(conn, _params) do
    creators = Repo.all(Creator) |> Repo.preload(:products)
    render(conn, :home, creators: creators)
  end

  def store(conn, %{"creator_id" => creator_id}) do
    case Repo.get(Creator, creator_id) do
      nil ->
        conn
        |> put_status(:not_found)
        |> put_view(html: CreatorPulseWeb.ErrorHTML)
        |> render(:"404")

      creator ->
        products = Product |> Product.by_creator(creator_id) |> Product.active() |> Repo.all()
        render(conn, :store, creator: creator, products: products)
    end
  end

  def product(conn, %{"id" => id}) do
    case Repo.get(Product, id) do
      nil ->
        conn
        |> put_status(:not_found)
        |> put_view(html: CreatorPulseWeb.ErrorHTML)
        |> render(:"404")

      product ->
        creator = Repo.get(Creator, product.creator_id) |> Repo.preload(:products)

        # Log page view
        visitor_id = get_session(conn, :visitor_id) || :crypto.strong_rand_bytes(16) |> Base.encode16()
        conn = put_session(conn, :visitor_id, visitor_id)

        %PageView{
          product_id: product.id,
          visitor_id: visitor_id,
          viewed_at: DateTime.utc_now() |> DateTime.truncate(:second)
        } |> Repo.insert()

        render(conn, :product, product: product, creator: creator)
    end
  end
end
