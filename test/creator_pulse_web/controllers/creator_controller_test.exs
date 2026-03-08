defmodule CreatorPulseWeb.CreatorControllerTest do
  use CreatorPulseWeb.ConnCase, async: true

  alias CreatorPulse.{Creator, Product, Repo}

  setup do
    creator = Repo.insert!(%Creator{name: "Test Creator", email: "test@example.com"})
    product = Repo.insert!(%Product{
      title: "Test Product",
      product_type: "ebook",
      price_idr: 100_000,
      creator_id: creator.id,
      is_active: true
    })
    %{creator: creator, product: product}
  end

  describe "GET /api/creators" do
    test "lists all creators", %{conn: conn} do
      conn = get(conn, "/api/creators")
      assert %{"data" => _creators} = json_response(conn, 200)
    end
  end

  describe "GET /api/creators/:id" do
    test "shows single creator with products", %{conn: conn, creator: creator} do
      conn = get(conn, "/api/creators/#{creator.id}")
      assert %{"data" => data} = json_response(conn, 200)
      assert data["name"] == "Test Creator"
      assert length(data["products"]) > 0
    end

    test "returns 404 for non-existent creator", %{conn: conn} do
      conn = get(conn, "/api/creators/00000000-0000-0000-0000-000000000000")
      assert response(conn, 404)
    end
  end
end
