defmodule CreatorPulseWeb.AnalyticsJSONTest do
  use CreatorPulseWeb.ConnCase, async: true

  alias CreatorPulseWeb.AnalyticsJSON

  test "summary/1 renders summary" do
    data = %{
      monthly_revenue: 100,
      weekly_revenue: 50,
      transaction_count: 10,
      page_views: 100,
      conversion_rate: 10.0,
      product_count: 5
    }
    rendered = AnalyticsJSON.summary(data)

    assert rendered == %{
      data: %{
        monthly_revenue: 100,
        weekly_revenue: 50,
        transaction_count: 10,
        page_views: 100,
        conversion_rate: 10.0,
        product_count: 5
      }
    }
  end

  test "revenue/1 renders revenue" do
    revenue = [%{date: "2024-01-01", revenue: 100}]
    rendered = AnalyticsJSON.revenue(%{revenue: revenue})
    assert rendered == %{data: revenue}
  end
end
