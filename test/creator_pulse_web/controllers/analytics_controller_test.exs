defmodule CreatorPulseWeb.AnalyticsControllerTest do
  use CreatorPulseWeb.ConnCase, async: true

  alias CreatorPulse.{Creator, Product, Transaction, PageView, Repo}

  setup do
    creator = Repo.insert!(%Creator{name: "Test Creator", email: "test@example.com"})
    product = Repo.insert!(%Product{
      title: "Test Product",
      product_type: "ebook",
      price_idr: 100_000,
      creator_id: creator.id,
      is_active: true
    })
    
    # Insert some successes
    now = DateTime.utc_now() |> DateTime.truncate(:second)
    Repo.insert!(%Transaction{
      product_id: product.id,
      buyer_email: "buyer@test.com",
      amount_paid_idr: 100_000,
      status: "success",
      purchased_at: now
    })

    Repo.insert!(%PageView{
      visitor_id: "v1",
      product_id: product.id,
      viewed_at: now
    })

    %{creator: creator, product: product}
  end

  describe "GET /api/analytics/summary/:creator_id" do
    test "returns summary for creator with data", %{conn: conn, creator: creator} do
      conn = get(conn, "/api/analytics/summary/#{creator.id}")
      assert %{"data" => data} = json_response(conn, 200)
      assert data["monthly_revenue"] == 100_000
    end

    test "returns empty summary for creator without products", %{conn: conn} do
      other_creator = Repo.insert!(%Creator{name: "Other", email: "other@test.com"})
      conn = get(conn, "/api/analytics/summary/#{other_creator.id}")
      assert %{"data" => data} = json_response(conn, 200)
      assert data["product_count"] == 0
    end
  end

  describe "GET /api/analytics/revenue/:creator_id" do
    test "returns revenue data points", %{conn: conn, creator: creator} do
      conn = get(conn, "/api/analytics/revenue/#{creator.id}")
      assert %{"data" => [point]} = json_response(conn, 200)
      assert point["revenue"] == 100_000
    end

    test "returns empty list for creator without products", %{conn: conn} do
      other_creator = Repo.insert!(%Creator{name: "Other", email: "other@test.com"})
      conn = get(conn, "/api/analytics/revenue/#{other_creator.id}")
      assert %{"data" => []} = json_response(conn, 200)
    end
  end

  describe "GET /api/analytics/product-sales/:creator_id" do
    test "returns product sales breakdown", %{conn: conn, creator: creator, product: product} do
      conn = get(conn, "/api/analytics/product-sales/#{creator.id}")
      assert %{"data" => [sales]} = json_response(conn, 200)
      assert sales["product_id"] == product.id
    end

    test "returns empty list for creator without products", %{conn: conn} do
      other_creator = Repo.insert!(%Creator{name: "Other", email: "other@test.com"})
      conn = get(conn, "/api/analytics/product-sales/#{other_creator.id}")
      assert %{"data" => []} = json_response(conn, 200)
    end
  end

  describe "GET /api/analytics/type-distribution/:creator_id" do
    test "returns type distribution breakdown", %{conn: conn, creator: creator} do
      conn = get(conn, "/api/analytics/type-distribution/#{creator.id}")
      assert %{"data" => [dist]} = json_response(conn, 200)
      assert dist["product_type"] == "ebook"
    end

    test "returns empty list for creator without products", %{conn: conn} do
      other_creator = Repo.insert!(%Creator{name: "Other", email: "other@test.com"})
      conn = get(conn, "/api/analytics/type-distribution/#{other_creator.id}")
      assert %{"data" => []} = json_response(conn, 200)
    end
  end
end
