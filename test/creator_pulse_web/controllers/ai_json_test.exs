defmodule CreatorPulseWeb.AIJSONTest do
  use CreatorPulseWeb.ConnCase, async: true

  alias CreatorPulseWeb.AIJSON

  test "query_result/1 renders result" do
    result = %{columns: ["col"], rows: [["val"]], row_count: 1}
    rendered = AIJSON.query_result(%{
      question: "test",
      sql: "SELECT 1",
      result: result,
      cached: false,
      chart_type: "bar",
      summary: "test summary"
    })

    assert rendered == %{
      data: %{
        question: "test",
        sql: "SELECT 1",
        result: result,
        cached: false,
        chart_type: "bar",
        summary: "test summary"
      }
    }
  end
end
