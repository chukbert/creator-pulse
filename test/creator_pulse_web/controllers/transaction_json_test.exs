defmodule CreatorPulseWeb.TransactionJSONTest do
  use CreatorPulseWeb.ConnCase, async: true
  alias CreatorPulseWeb.TransactionJSON
  alias CreatorPulse.Transaction

  describe "index/1" do
    test "renders transactions with product associative data" do
      product = %CreatorPulse.Product{id: Ecto.UUID.generate(), title: "test", product_type: "digital"}
      transaction = %Transaction{
        id: Ecto.UUID.generate(),
        product_id: product.id,
        buyer_email: "test@example.com",
        amount_paid_idr: 1000,
        status: "success",
        product: product
      }
      
      %{data: [rendered]} = TransactionJSON.index(%{transactions: [transaction]})
      assert rendered.id == transaction.id
      assert Map.has_key?(rendered, :product)
      assert rendered.product.title == "test"
    end

    test "renders transactions without product associative data" do
      transaction = %Transaction{
        id: Ecto.UUID.generate(),
        product_id: Ecto.UUID.generate(),
        buyer_email: "test@example.com",
        amount_paid_idr: 1000,
        status: "success"
        # product association not loaded
      }
      
      %{data: [rendered]} = TransactionJSON.index(%{transactions: [transaction]})
      assert rendered.id == transaction.id
      refute Map.has_key?(rendered, :product)
    end
  end
end
