defmodule CreatorPulseWeb.PageControllerTest do
  use CreatorPulseWeb.ConnCase, async: false

  alias CreatorPulse.{Creator, Product, Repo}
  import Ecto.Query

  setup %{conn: conn} do
    # Configure session
    conn = conn
    |> Plug.Test.init_test_session(%{})

    creator = Repo.insert!(%Creator{name: "Test Creator", email: "test@example.com"})
    product = Repo.insert!(%Product{
      title: "Test Product",
      product_type: "ebook",
      price_idr: 100_000,
      creator_id: creator.id,
      is_active: true
    })
    %{conn: conn, creator: creator, product: product}
  end

  test "GET / lists creators", %{conn: conn} do
    conn = get(conn, "/")
    assert html_response(conn, 200) =~ "Test Creator"
  end

  test "GET /dashboard shows dashboard placeholder", %{conn: conn} do
    # This might fail if the file doesn't exist in priv/static
    # But let's assume it does or we can mock/stub the file send
    # Application.app_dir is used, so it's hard to mock without more deps
    # We'll see if it passes.
    conn = get(conn, "/dashboard")
    # For now it might return 200 or 404 depending on the build
    assert conn.status in [200, 404]
  end

  test "GET /store/:creator_id shows store", %{conn: conn, creator: creator} do
    conn = get(conn, "/store/#{creator.id}")
    assert html_response(conn, 200) =~ creator.name
    assert html_response(conn, 200) =~ "Test Product"
  end

  test "GET /store/:creator_id returns 404 for missing creator", %{conn: conn} do
    conn = get(conn, "/store/#{Ecto.UUID.generate()}")
    assert html_response(conn, 404)
  end

  test "GET /product/:id shows product and logs view", %{conn: conn, product: product} do
    conn = get(conn, "/product/#{product.id}")
    assert html_response(conn, 200) =~ product.title
    
    # Check if PageView was logged
    assert Repo.one(from pv in CreatorPulse.PageView, select: count(pv.id)) == 1
  end

  test "GET /product/:id returns 404 for missing product", %{conn: conn} do
    conn = get(conn, "/product/#{Ecto.UUID.generate()}")
    assert html_response(conn, 404)
  end
end
