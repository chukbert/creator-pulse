defmodule CreatorPulseWeb.ProductControllerTest do
  use CreatorPulseWeb.ConnCase, async: true

  alias CreatorPulse.{Product, Creator, Repo}

  setup do
    creator = Repo.insert!(%Creator{name: "Test", email: "test@test.com"})
    product = Repo.insert!(%Product{
      title: "Test Product",
      product_type: "ebook",
      price_idr: 100_000,
      creator_id: creator.id,
      is_active: true
    })
    %{product: product}
  end

  describe "GET /api/products" do
    test "lists all active products", %{conn: conn} do
      conn = get(conn, "/api/products")
      assert %{"data" => products} = json_response(conn, 200)
      assert is_list(products)
    end
  end

  describe "GET /api/products/:id" do
    test "shows single product", %{conn: conn, product: product} do
      conn = get(conn, "/api/products/#{product.id}")
      assert %{"data" => data} = json_response(conn, 200)
      assert data["title"] == "Test Product"
    end

    test "returns 404 for non-existent product", %{conn: conn} do
      conn = get(conn, "/api/products/00000000-0000-0000-0000-000000000000")
      assert response(conn, 404)
    end
  end
end
