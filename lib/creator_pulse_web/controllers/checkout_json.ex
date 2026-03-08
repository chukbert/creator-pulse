defmodule CreatorPulseWeb.CheckoutJSON do
  def show(%{transaction: transaction}) do
    %{
      data: %{
        id: transaction.id,
        product_id: transaction.product_id,
        buyer_email: transaction.buyer_email,
        amount_paid_idr: transaction.amount_paid_idr,
        status: transaction.status,
        inserted_at: transaction.inserted_at
      }
    }
  end

  def error(%{message: message}) do
    %{error: message}
  end
end
