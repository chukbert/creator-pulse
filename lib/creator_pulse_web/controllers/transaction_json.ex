defmodule CreatorPulseWeb.TransactionJSON do
  def index(%{transactions: transactions}) do
    %{data: for(transaction <- transactions, do: transaction(transaction))}
  end

  defp transaction(transaction) do
    data = %{
      id: transaction.id,
      product_id: transaction.product_id,
      buyer_email: transaction.buyer_email,
      amount_paid_idr: transaction.amount_paid_idr,
      status: transaction.status,
      purchased_at: transaction.purchased_at,
      inserted_at: transaction.inserted_at,
      updated_at: transaction.updated_at
    }

    if Ecto.assoc_loaded?(transaction.product) and transaction.product != nil do
      Map.put(data, :product, %{
        id: transaction.product.id,
        title: transaction.product.title,
        product_type: transaction.product.product_type
      })
    else
      data
    end
  end
end
