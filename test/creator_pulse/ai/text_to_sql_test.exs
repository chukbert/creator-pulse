defmodule CreatorPulse.AI.TextToSQLTest do
  use CreatorPulse.DataCase, async: true
  alias CreatorPulse.AI.TextToSQL

  describe "TextToSQL error cases" do
    test "handles Gemini API non-200 responses via fallback" do
      Application.put_env(:creator_pulse, :gemini_api_key, "fake_key")

      Req.Test.stub(CreatorPulse.AI.TextToSQL, fn req ->
        Plug.Conn.send_resp(req, 400, "Bad Request")
      end)

      # Should return fallback sql gracefully
      {:ok, %{sql: sql}} = TextToSQL.generate_query("query", Ecto.UUID.generate())
      assert sql =~ "LIMIT 50"
    end

    test "fallback generates specific query variants based on keywords" do
      Application.put_env(:creator_pulse, :gemini_api_key, "fake_key")

      Req.Test.stub(CreatorPulse.AI.TextToSQL, fn req ->
        # Send raw string, this fails JSON extraction logic inside TextToSQL triggering fallback
        Plug.Conn.send_resp(req, 200, "not json")
      end)

      creator_id = Ecto.UUID.generate()
      keywords = [
        {"how much", "total_revenue"},
        {"how many", "COUNT(*) as total_count"},
        {"last week", "INTERVAL '7 days'"},
        {"last month", "INTERVAL '30 days'"},
        {"by type", "GROUP BY p.product_type"},
        {"best", "LIMIT 10"},
        {"product", "GROUP BY p.id, p.title ORDER BY revenue DESC"},
        {"template", "p.product_type = 'template'"}
      ]

      for {keyword, expected_snippet} <- keywords do
        {:ok, %{sql: sql}} = TextToSQL.generate_query("show me #{keyword}", creator_id)
        assert sql =~ expected_snippet
      end
    end
    
    test "extract_sql_from_response logs parse errors" do
       # simulate structural JSON parse error that fails a `is_map` guard
       response = %{"candidates" => [%{"content" => "not_a_map"}]}
       assert {:error, :parse_error} = TextToSQL.extract_sql_from_response(response)
    end
  end
end
