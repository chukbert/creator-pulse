defmodule CreatorPulseWeb.TransactionController do
  use CreatorPulseWeb, :controller

  alias CreatorPulse.{Repo, Transaction, Product}
  import Ecto.Query

  action_fallback CreatorPulseWeb.FallbackController

  def index(conn, _params) do
    transactions = Transaction |> Transaction.successful() |> Repo.all() |> Repo.preload(:product)
    render(conn, :index, transactions: transactions)
  end

  def by_product(conn, %{"product_id" => product_id}) do
    transactions =
      Transaction
      |> Transaction.by_product(product_id)
      |> Transaction.successful()
      |> Repo.all()
      |> Repo.preload(:product)

    render(conn, :index, transactions: transactions)
  end
end
