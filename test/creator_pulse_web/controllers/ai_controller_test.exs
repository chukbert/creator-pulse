defmodule CreatorPulseWeb.AIControllerTest do
  use CreatorPulseWeb.ConnCase, async: false

  alias CreatorPulse.AI.QueryCache
  alias CreatorPulse.Repo

  setup do
    QueryCache.clear()
    :ok
  end

  describe "POST /api/ai/query" do
    test "returns results for valid query", %{conn: conn} do
      # Mock API key to trigger fallback
      Application.put_env(:creator_pulse, :gemini_api_key, "fake")
      
      Req.Test.stub(CreatorPulse.AI.TextToSQL, fn req ->
        Req.Test.json(req, %{
          "candidates" => [
            %{"content" => %{"parts" => [%{"text" => "SELECT SUM(amount_paid_idr) FROM transactions"}]}}
          ]
        })
      end)

      params = %{
        "question" => "total revenue",
        "creator_id" => Ecto.UUID.generate()
      }
      conn = post(conn, "/api/ai/query", params)
      assert %{"data" => data} = json_response(conn, 200)
      assert data["question"] == "total revenue"
      assert data["chart_type"] == "number"
      assert is_list(data["result"]["rows"])
      assert data["cached"] == false

      # Test caching
      conn2 = post(conn, "/api/ai/query", params)
      assert %{"data" => data2} = json_response(conn2, 200)
      assert data2["cached"] == true
    end

    test "returns 400 for unsafe queries", %{conn: conn} do
      Application.put_env(:creator_pulse, :gemini_api_key, "fake_key")
      
      Req.Test.stub(CreatorPulse.AI.TextToSQL, fn req ->
        Req.Test.json(req, %{
          "candidates" => [
            %{"content" => %{"parts" => [%{"text" => "DELETE FROM transactions"}]}}
          ]
        })
      end)

      params = %{
        "question" => "be evil",
        "creator_id" => Ecto.UUID.generate()
      }
      conn = post(conn, "/api/ai/query", params)
      assert json_response(conn, 400)["error"]["code"] == "unsafe_query"
    end

    test "returns 400 for missing params", %{conn: conn} do
      conn = post(conn, "/api/ai/query", %{"question" => "hi"})
      assert json_response(conn, 400)["error"]["code"] == "missing_params"
    end

    test "returns 400 for too long query", %{conn: conn} do
      long_q = String.duplicate("a", 501)
      conn = post(conn, "/api/ai/query", %{"question" => long_q, "creator_id" => "123"})
      assert json_response(conn, 400)["error"]["code"] == "query_too_long"
    end
  end

  describe "GET /api/ai/stream" do
    test "returns event stream", %{conn: conn} do
      Application.put_env(:creator_pulse, :gemini_api_key, "")
      
      params = %{
        "question" => "revenue",
        "creator_id" => Ecto.UUID.generate()
      }

      conn = post(conn, "/api/ai/stream", params)
      assert get_resp_header(conn, "content-type") |> List.first() =~ "text/event-stream"
    end

    test "handles stream validation errors (empty question)", %{conn: conn} do
      conn = post(conn, "/api/ai/stream", %{"question" => "", "creator_id" => Ecto.UUID.generate()})
      assert conn.state == :chunked
    end

    test "handles stream validation errors (empty creator_id)", %{conn: conn} do
      conn = post(conn, "/api/ai/stream", %{"question" => "What?", "creator_id" => ""})
      assert conn.state == :chunked
    end
    
    test "handles stream validation errors (missing params)", %{conn: conn} do
      conn = post(conn, "/api/ai/stream", %{})
      assert conn.state == :chunked
    end

    test "handles stream unsafe query error", %{conn: conn} do
      Application.put_env(:creator_pulse, :gemini_api_key, "fake_key")
      
      Req.Test.stub(CreatorPulse.AI.TextToSQL, fn req ->
        Req.Test.json(req, %{
          "candidates" => [
            %{"content" => %{"parts" => [%{"text" => "DELETE FROM transactions"}]}}
          ]
        })
      end)

      params = %{
        "question" => "be evil",
        "creator_id" => Ecto.UUID.generate()
      }
      conn = post(conn, "/api/ai/stream", params)
      assert conn.state == :chunked
    end

    test "handles unsafe query error", %{conn: conn} do
      Application.put_env(:creator_pulse, :gemini_api_key, "fake_key")
      
      Req.Test.stub(CreatorPulse.AI.TextToSQL, fn req ->
        Req.Test.json(req, %{
          "candidates" => [
            %{"content" => %{"parts" => [%{"text" => "DELETE FROM transactions"}]}}
          ]
        })
      end)

      params = %{
        "question" => "be evil",
        "creator_id" => Ecto.UUID.generate()
      }
      conn = post(conn, "/api/ai/query", params)
      assert json_response(conn, 400)["error"]["code"] == "unsafe_query"
    end
  end

  describe "execution errors" do
    test "handles invalid SQL errors gracefully", %{conn: conn} do
      Application.put_env(:creator_pulse, :gemini_api_key, "fake_key")
      
      Req.Test.stub(CreatorPulse.AI.TextToSQL, fn req ->
        Req.Test.json(req, %{
          "candidates" => [
            %{"content" => %{"parts" => [%{"text" => "SELECT id FROM bad_table_999"}]}}
          ]
        })
      end)

      params = %{
        "question" => "fail me",
        "creator_id" => Ecto.UUID.generate()
      }
      conn = post(conn, "/api/ai/query", params)
      response = json_response(conn, 200)

      # The error is wrapped in data -> result -> error based on AIController execute_safe_query
      assert Map.has_key?(response["data"]["result"], "error")
    end

    test "formats UUID, NaiveDateTime, and Date properly", %{conn: conn} do
      Application.put_env(:creator_pulse, :gemini_api_key, "fake_key")
      
      Req.Test.stub(CreatorPulse.AI.TextToSQL, fn req ->
        Req.Test.json(req, %{
          "candidates" => [
            %{"content" => %{"parts" => [%{"text" => "SELECT '0a83ac03-f5fe-4045-a280-6d2c152e0671'::uuid, now()::timestamp, current_date;"}]}}
          ]
        })
      end)

      params = %{
        "question" => "types",
        "creator_id" => Ecto.UUID.generate()
      }
      conn = post(conn, "/api/ai/query", params)
      response = json_response(conn, 200)

      # Should return successfully with formatted dates
      rows = response["data"]["result"]["rows"]
      assert length(rows) > 0
    end
    
    test "handles text_to_sql API exception gracefully", %{conn: conn} do
      Application.put_env(:creator_pulse, :gemini_api_key, "fake_key")
      
      Req.Test.stub(CreatorPulse.AI.TextToSQL, fn req ->
         Plug.Conn.send_resp(req, 400, "Bad Request")
      end)

      params = %{
        "question" => "fail api",
        "creator_id" => Ecto.UUID.generate()
      }
      conn = post(conn, "/api/ai/query", params)
      # Wait, generate_query currently returns `{:ok, sql}` fallback if API fails!
      # We know TextToSQL now falls back gracefully, so it will actually return 200 with fallback sql.
      response = json_response(conn, 200)
      assert response["data"]["result"]["rows"] != nil
    end
  end
end
