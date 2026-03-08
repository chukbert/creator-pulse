defmodule CreatorPulseWeb.TransactionControllerTest do
  use CreatorPulseWeb.ConnCase, async: true

  alias CreatorPulse.{Creator, Product, Transaction, Repo}

  setup do
    creator = Repo.insert!(%Creator{name: "Merchant", email: "merch@test.com"})
    product = Repo.insert!(%Product{
      title: "Item",
      product_type: "ebook",
      price_idr: 20_000,
      creator_id: creator.id,
      is_active: true
    })
    
    transaction = Repo.insert!(%Transaction{
      product_id: product.id,
      buyer_email: "buyer@test.com",
      amount_paid_idr: 20_000,
      status: "success",
      purchased_at: DateTime.utc_now() |> DateTime.truncate(:second)
    })

    %{creator: creator, product: product, transaction: transaction}
  end

  describe "GET /api/transactions" do
    test "lists all successful transactions", %{conn: conn} do
      conn = get(conn, "/api/transactions")
      assert %{"data" => [t]} = json_response(conn, 200)
      assert t["buyer_email"] == "buyer@test.com"
      assert t["product"]["title"] == "Item"
    end
  end

  describe "GET /api/transactions/by-product/:product_id" do
    test "lists transactions for product", %{conn: conn, product: product} do
      conn = get(conn, "/api/transactions/by-product/#{product.id}")
      assert %{"data" => [t]} = json_response(conn, 200)
      assert t["buyer_email"] == "buyer@test.com"
    end
  end
end
