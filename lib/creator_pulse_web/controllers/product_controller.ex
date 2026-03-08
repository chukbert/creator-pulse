defmodule CreatorPulseWeb.ProductController do
  use CreatorPulseWeb, :controller

  alias CreatorPulse.{Repo, Product}
  import Ecto.Query

  action_fallback CreatorPulseWeb.FallbackController

  def index(conn, params) do
    query = Product |> Product.active()

    query =
      if creator_id = params["creator_id"] do
        Product.by_creator(query, creator_id)
      else
        query
      end

    products = Repo.all(query)
    render(conn, :index, products: products)
  end

  def show(conn, %{"id" => id}) do
    case Repo.get(Product, id) do
      nil ->
        {:error, :not_found}

      product ->
        render(conn, :show, product: product)
    end
  end
end
