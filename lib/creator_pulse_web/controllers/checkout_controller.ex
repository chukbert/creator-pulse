defmodule CreatorPulseWeb.CheckoutController do
  use CreatorPulseWeb, :controller

  alias CreatorPulse.{Repo, Transaction, Product}

  action_fallback CreatorPulseWeb.FallbackController

  def create(conn, %{"product_id" => product_id, "buyer_email" => buyer_email}) do
    case Repo.get(Product, product_id) do
      nil ->
        conn
        |> put_status(:not_found)
        |> json(%{error: "Product not found"})

      product ->
        # Create a new successful transaction
        transaction_params = %{
          "product_id" => product.id,
          "buyer_email" => buyer_email,
          "amount_paid_idr" => product.price_idr,
          "status" => "success",
          "purchased_at" => DateTime.truncate(DateTime.utc_now(), :second)
        }

        changeset = Transaction.changeset(%Transaction{}, transaction_params)

        case Repo.insert(changeset) do
          {:ok, transaction} ->
            conn
            |> put_status(:created)
            |> put_view(CreatorPulseWeb.CheckoutJSON)
            |> render(:show, transaction: transaction)

          {:error, _changeset} ->
            conn
            |> put_status(:unprocessable_entity)
            |> json(%{error: "Failed to process checkout"})
        end
    end
  end
end
