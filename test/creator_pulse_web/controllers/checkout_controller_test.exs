defmodule CreatorPulseWeb.CheckoutControllerTest do
  use CreatorPulseWeb.ConnCase, async: true

  alias CreatorPulse.{Creator, Product, Repo}

  setup do
    creator = Repo.insert!(%Creator{name: "Shop", email: "shop@test.com"})
    product = Repo.insert!(%Product{
      title: "Gadget",
      product_type: "software",
      price_idr: 50_000,
      creator_id: creator.id,
      is_active: true
    })
    %{product: product}
  end

  describe "POST /api/checkout" do
    test "creates successful transaction", %{conn: conn, product: product} do
      params = %{
        "product_id" => product.id,
        "buyer_email" => "buyer@test.com"
      }

      conn = post(conn, "/api/checkout", params)
      assert %{"data" => data} = json_response(conn, 201)
      assert data["status"] == "success"
      assert data["amount_paid_idr"] == 50_000
    end

    test "returns 404 for missing product", %{conn: conn} do
      params = %{
        "product_id" => Ecto.UUID.generate(),
        "buyer_email" => "buyer@test.com"
      }

      conn = post(conn, "/api/checkout", params)
      assert json_response(conn, 404)["error"] == "Product not found"
    end

    test "returns 422 for invalid transaction data", %{conn: conn, product: product} do
      params = %{
        "product_id" => product.id,
        "buyer_email" => ""
      }

      conn = post(conn, "/api/checkout", params)
      assert json_response(conn, 422)["error"] == "Failed to process checkout"
    end
  end
end
