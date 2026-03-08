defmodule CreatorPulseWeb.AIController do
  use CreatorPulseWeb, :controller
  alias CreatorPulse.AI.{QueryCache, TextToSQL}
  alias CreatorPulse.Repo
  require Logger

  action_fallback CreatorPulseWeb.FallbackController

  @max_query_length 500

  plug CreatorPulseWeb.Plugs.RateLimiter, limit: 10

  def query(conn, params) do
    with {:ok, question, creator_id} <- validate_params(params),
         {:ok, %{sql: sql, chart_type: chart_type, summary: summary}} <- TextToSQL.generate_query(question, creator_id),
         true <- TextToSQL.is_safe_sql?(sql) do
      # Check cache first
      query_hash = :crypto.hash(:sha256, sql) |> Base.encode16()

      case QueryCache.get(query_hash) do
        nil ->
          # Execute query
          result = execute_safe_query(sql)

          # Cache the result
          QueryCache.put(query_hash, result)

          render(conn, :query_result, %{
            question: question,
            sql: sql,
            chart_type: chart_type,
            summary: summary,
            result: result,
            cached: false
          })

        result ->
          render(conn, :query_result, %{
            question: question,
            sql: sql,
            chart_type: chart_type,
            summary: summary,
            result: result,
            cached: true
          })
      end
    else
      false ->
        conn
        |> put_status(:bad_request)
        |> json(%{error: %{code: "unsafe_query", message: "Invalid query — only SELECT queries are allowed"}})

      {:error, :missing_params} ->
        conn
        |> put_status(:bad_request)
        |> json(%{error: %{code: "missing_params", message: "Both 'question' and 'creator_id' are required"}})

      {:error, :query_too_long} ->
        conn
        |> put_status(:bad_request)
        |> json(%{error: %{code: "query_too_long", message: "Query must be under #{@max_query_length} characters"}})

      {:error, reason} ->
        Logger.error("AI Query Error: #{inspect(reason)}")
        conn
        |> put_status(:internal_server_error)
        |> json(%{error: %{code: "processing_error", message: "Failed to process query"}})
    end
  end

  def stream(conn, params) do
    conn = conn
    |> put_resp_content_type("text/event-stream")
    |> put_resp_header("cache-control", "no-cache")
    |> put_resp_header("connection", "keep-alive")
    |> send_chunked(200)

    with {:ok, question, creator_id} <- validate_params(params),
         {:ok, %{sql: sql, chart_type: chart_type, summary: summary}} <- TextToSQL.generate_query(question, creator_id),
         true <- TextToSQL.is_safe_sql?(sql) do
      # Stream the SQL first
      chunk(conn, "data: #{Jason.encode!(%{type: "sql", sql: sql, chart_type: chart_type, summary: summary})}\n\n")
      :timer.sleep(100)

      # Execute and stream results
      result = execute_safe_query(sql)

      chunk(conn, "data: #{Jason.encode!(%{type: "result", data: result, chart_type: chart_type})}\n\n")
      :timer.sleep(100)

      chunk(conn, "data: #{Jason.encode!(%{type: "done"})}\n\n")
    else
      false ->
        chunk(conn, "data: #{Jason.encode!(%{type: "error", code: "unsafe_query", message: "Invalid query"})}\n\n")

      {:error, reason} ->
        chunk(conn, "data: #{Jason.encode!(%{type: "error", code: "processing_error", message: "#{reason}"})}\n\n")
    end

    conn
  end

  defp validate_params(%{"question" => question, "creator_id" => creator_id}) do
    cond do
      String.length(String.trim(question)) == 0 ->
        {:error, :missing_params}

      String.length(question) > @max_query_length ->
        {:error, :query_too_long}

      String.length(String.trim(creator_id)) == 0 ->
        {:error, :missing_params}

      true ->
        {:ok, String.trim(question), String.trim(creator_id)}
    end
  end

  defp validate_params(_), do: {:error, :missing_params}

  defp execute_safe_query(sql) do
    try do
      case Repo.query(sql) do
        {:ok, %{columns: columns, rows: rows}} ->
          formatted_rows = format_rows(rows)
          %{
            columns: columns,
            rows: formatted_rows,
            row_count: length(rows)
          }

        {:error, error} ->
          %{error: error.message}
      end
    rescue
      e ->
        %{error: Exception.message(e)}
    end
  end

  defp format_rows(rows) do
    Enum.map(rows, &format_row/1)
  end

  defp format_row(row) do
    Enum.map(row, fn value ->
      cond do
        # Format UUID (16 bytes inside Erlang binary string containing invalid utf8)
        is_binary(value) and byte_size(value) == 16 and not String.valid?(value) ->
          Ecto.UUID.cast!(value)

        # Handle DateTimes natively returned by driver
        is_struct(value, NaiveDateTime) ->
          NaiveDateTime.to_iso8601(value)

        is_struct(value, DateTime) ->
          DateTime.to_iso8601(value)

        is_struct(value, Date) ->
          Date.to_iso8601(value)

        true ->
          value
      end
    end)
  end
end
