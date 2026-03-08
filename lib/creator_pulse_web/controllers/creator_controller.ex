defmodule CreatorPulseWeb.CreatorController do
  use CreatorPulseWeb, :controller

  alias CreatorPulse.{Repo, Creator, Product}
  import Ecto.Query

  action_fallback CreatorPulseWeb.FallbackController

  def index(conn, _params) do
    creators = Repo.all(Creator) |> Repo.preload(:products)
    render(conn, :index, creators: creators)
  end

  def show(conn, %{"id" => id}) do
    case Repo.get(Creator, id) do
      nil ->
        {:error, :not_found}

      creator ->
        products = Product |> Product.by_creator(creator.id) |> Product.active() |> Repo.all()
        render(conn, :show, creator: creator, products: products)
    end
  end
end
