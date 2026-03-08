defmodule CreatorPulse.AI.TextToSQL do
  @moduledoc """
  Converts natural language queries into safe, read-only PostgreSQL queries
  using the Gemini API, with fallback rule-based generation.
  Also recommends chart types for frontend visualization.
  """
  require Logger

  @system_prompt """
  You are an AI assistant that converts natural language queries into SQL queries for a digital product sales database.

  Database Schema:
  - creators (id UUID, name STRING, email STRING)
  - products (id UUID, creator_id UUID FK, title STRING, product_type STRING ['ebook', 'course', 'template', 'software'], price_idr INTEGER, is_active BOOLEAN)
  - transactions (id UUID, product_id UUID FK, buyer_email STRING, amount_paid_idr INTEGER, status STRING ['pending', 'success', 'failed', 'refunded'], purchased_at TIMESTAMP)
  - page_views (id UUID, product_id UUID FK, visitor_id STRING, viewed_at TIMESTAMP)

  Rules:
  1. Only generate SELECT queries (no INSERT, UPDATE, DELETE, DROP, ALTER, CREATE, TRUNCATE)
  2. Use proper SQL syntax for PostgreSQL
  3. Always filter by the provided creator_id when relevant using JOIN on products
  4. Use COUNT, SUM, AVG for aggregations as needed
  5. Format dates appropriately using date_trunc
  6. Return ONLY the raw SQL query — no markdown, no explanations, no code fences
  7. Never use semicolons or multiple statements
  8. Alias all computed columns for clarity
  9. Only query the tables explicitly defined above. NEVER query system tables like information_schema or pg_catalog.

  Example conversions:
  - "How much did I sell?" -> "SELECT COALESCE(SUM(t.amount_paid_idr), 0) as total_revenue FROM transactions t JOIN products p ON t.product_id = p.id WHERE t.status = 'success' AND p.creator_id = '<creator_id>'"
  - "How many products did I sell?" -> "SELECT COUNT(*) as total_sales FROM transactions t JOIN products p ON t.product_id = p.id WHERE t.status = 'success' AND p.creator_id = '<creator_id>'"
  - "What were my sales last week?" -> "SELECT DATE_TRUNC('day', t.purchased_at) as date, SUM(t.amount_paid_idr) as revenue FROM transactions t JOIN products p ON t.product_id = p.id WHERE t.status = 'success' AND t.purchased_at >= NOW() - INTERVAL '7 days' AND p.creator_id = '<creator_id>' GROUP BY DATE_TRUNC('day', t.purchased_at) ORDER BY date"
  - "Sales by product type" -> "SELECT p.product_type, COUNT(t.id) as sales_count, SUM(t.amount_paid_idr) as revenue FROM transactions t JOIN products p ON t.product_id = p.id WHERE t.status = 'success' AND p.creator_id = '<creator_id>' GROUP BY p.product_type ORDER BY revenue DESC"
  - "Top selling products" -> "SELECT p.title, COUNT(t.id) as sales_count, SUM(t.amount_paid_idr) as revenue FROM transactions t JOIN products p ON t.product_id = p.id WHERE t.status = 'success' AND p.creator_id = '<creator_id>' GROUP BY p.id, p.title ORDER BY revenue DESC LIMIT 10"
  """

  @gemini_model "gemini-3.1-flash-lite-preview"

  @doc """
  Generates SQL from a natural language query and recommends a chart type.
  Returns `{:ok, %{sql: sql, chart_type: type, summary: summary}}` or `{:error, reason}`.
  """
  def generate_query(user_query, creator_id) do
    case generate_sql(user_query, creator_id) do
      {:ok, sql} ->
        chart_type = recommend_chart_type(user_query, sql)
        summary = generate_summary(user_query)
        {:ok, %{sql: sql, chart_type: chart_type, summary: summary}}

      {:error, reason} ->
        {:error, reason}
    end
  end

  def generate_sql(user_query, creator_id) do
    full_prompt = """
    #{@system_prompt}

    Creator ID: #{creator_id}

    Convert this question to SQL: #{user_query}

    SQL Query:
    """

    case call_gemini(full_prompt) do
      {:ok, sql} ->
        sanitized = sanitize_sql(sql)
        {:ok, sanitized}

      {:error, reason} ->
        Logger.error("Gemini API Error: #{reason}")
        # Fallback to rule-based if API fails
        {:ok, generate_fallback_sql(user_query, creator_id)}
    end
  end

  defp call_gemini(prompt) do
    api_key = Application.get_env(:creator_pulse, :gemini_api_key)

    if is_nil(api_key) or api_key == "" do
      Logger.warning("No Gemini API key configured, using fallback")
      {:error, :no_api_key}
    else
      make_gemini_request(prompt, api_key)
    end
  end

  defp make_gemini_request(prompt, api_key) do
    url = "https://generativelanguage.googleapis.com/v1beta/models/#{@gemini_model}:generateContent"

    body = %{
      contents: [
        %{
          parts: [
            %{text: prompt}
          ]
        }
      ],
      generationConfig: %{
        temperature: 0.1,
        maxOutputTokens: 1024,
        topP: 0.95,
        topK: 40
      }
    }

    options = [
      json: body,
      headers: [{"x-goog-api-key", api_key}],
      receive_timeout: 30_000
    ]
    
    options = Keyword.merge(options, Application.get_env(:creator_pulse, :gemini_req_options, []))

    Req.post(url, options)
    |> case do
      {:ok, %{status: 200, body: response}} ->
        extract_sql_from_response(response)

      {:ok, %{status: status, body: body}} ->
        Logger.error("Gemini API error: #{status} - #{inspect(body)}")
        {:error, :api_error}

      {:error, reason} ->
        Logger.error("Request failed: #{inspect(reason)}")
        {:error, :request_failed}
    end
  end

  @doc false
  def extract_sql_from_response(%{"candidates" => candidates}) when length(candidates) > 0 do
    candidate = hd(candidates)

    with content when is_map(content) <- Map.get(candidate, "content"),
         parts when is_list(parts) <- Map.get(content, "parts"),
         part when is_map(part) <- hd(parts),
         text <- Map.get(part, "text") do
      {:ok, text}
    else
      _ ->
        Logger.error("Failed to extract text from Gemini response")
        {:error, :parse_error}
    end
  end

  @doc false
  def extract_sql_from_response(response) do
    Logger.error("Invalid Gemini response: #{inspect(response)}")
    {:error, :invalid_response}
  end

  @doc false
  def generate_fallback_sql(prompt, creator_id) do
    prompt = String.downcase(prompt)

    cond do
      String.contains?(prompt, "how much") or String.contains?(prompt, "revenue") or String.contains?(prompt, "sold") ->
        "SELECT COALESCE(SUM(t.amount_paid_idr), 0) as total_revenue FROM transactions t JOIN products p ON t.product_id = p.id WHERE t.status = 'success' AND p.creator_id = '#{creator_id}'"

      String.contains?(prompt, "how many") or String.contains?(prompt, "count") or String.contains?(prompt, "number of") ->
        "SELECT COUNT(*) as total_count FROM transactions t JOIN products p ON t.product_id = p.id WHERE t.status = 'success' AND p.creator_id = '#{creator_id}'"

      String.contains?(prompt, "last week") or String.contains?(prompt, "this week") ->
        "SELECT DATE_TRUNC('day', t.purchased_at) as date, SUM(t.amount_paid_idr) as revenue FROM transactions t JOIN products p ON t.product_id = p.id WHERE t.status = 'success' AND t.purchased_at >= NOW() - INTERVAL '7 days' AND p.creator_id = '#{creator_id}' GROUP BY DATE_TRUNC('day', t.purchased_at) ORDER BY date"

      String.contains?(prompt, "last month") or String.contains?(prompt, "this month") ->
        "SELECT DATE_TRUNC('day', t.purchased_at) as date, SUM(t.amount_paid_idr) as revenue FROM transactions t JOIN products p ON t.product_id = p.id WHERE t.status = 'success' AND t.purchased_at >= NOW() - INTERVAL '30 days' AND p.creator_id = '#{creator_id}' GROUP BY DATE_TRUNC('day', t.purchased_at) ORDER BY date"

      String.contains?(prompt, "by type") or String.contains?(prompt, "product type") ->
        "SELECT p.product_type, COUNT(t.id) as sales_count, COALESCE(SUM(t.amount_paid_idr), 0) as revenue FROM products p LEFT JOIN transactions t ON p.id = t.product_id AND t.status = 'success' WHERE p.creator_id = '#{creator_id}' GROUP BY p.product_type ORDER BY revenue DESC"

      String.contains?(prompt, "top") or String.contains?(prompt, "best") ->
        "SELECT p.title, COUNT(t.id) as sales_count, COALESCE(SUM(t.amount_paid_idr), 0) as revenue FROM products p LEFT JOIN transactions t ON p.id = t.product_id AND t.status = 'success' WHERE p.creator_id = '#{creator_id}' GROUP BY p.id, p.title ORDER BY revenue DESC LIMIT 10"

      String.contains?(prompt, "product") ->
        "SELECT p.title, COUNT(t.id) as sales_count, COALESCE(SUM(t.amount_paid_idr), 0) as revenue FROM products p LEFT JOIN transactions t ON p.id = t.product_id AND t.status = 'success' WHERE p.creator_id = '#{creator_id}' GROUP BY p.id, p.title ORDER BY revenue DESC"

      String.contains?(prompt, "template") ->
        "SELECT COUNT(*) as count FROM transactions t JOIN products p ON t.product_id = p.id WHERE p.product_type = 'template' AND t.status = 'success' AND p.creator_id = '#{creator_id}'"

      true ->
        # Default fallback: list all transactions for the creator
        "SELECT t.id, t.buyer_email, t.amount_paid_idr, t.status, t.purchased_at, p.title as product_title FROM transactions t JOIN products p ON t.product_id = p.id WHERE t.status = 'success' AND p.creator_id = '#{creator_id}' ORDER BY t.purchased_at DESC LIMIT 50"
    end
  end

  defp sanitize_sql(sql) do
    sql
    |> String.trim()
    |> String.replace(~r/;.*$/s, "")
    |> String.replace(~r/^```sql\s*/i, "")
    |> String.replace(~r/^```\s*/, "")
    |> String.replace(~r/\s*```$/, "")
    |> String.trim()
  end

  @doc """
  Validates that a SQL string is a safe, read-only SELECT query.
  Rejects any query containing dangerous keywords or multiple statements.
  """
  def is_safe_sql?(sql) do
    normalized = sql |> String.trim() |> String.upcase()

    # Must start with SELECT (after optional whitespace)
    starts_with_select = String.match?(normalized, ~r/^\s*SELECT\b/)

    # Must not contain dangerous keywords as standalone words
    dangerous_keywords = [
      "INSERT", "UPDATE", "DELETE", "DROP", "CREATE", "ALTER", "TRUNCATE",
      "EXEC", "EXECUTE", "GRANT", "REVOKE", "COPY", "LOAD"
    ]

    has_dangerous = Enum.any?(dangerous_keywords, fn kw ->
      String.match?(normalized, ~r/\b#{kw}\b/)
    end)

    # Must not contain semicolons (multi-statement injection)
    has_semicolon = String.contains?(sql, ";")

    # Must not contain comments that could hide injection
    has_comments = String.match?(sql, ~r/--|\/\*/)
    
    # Must not query postgres system tables
    has_system_tables = String.match?(normalized, ~r/\b(INFORMATION_SCHEMA|PG_CATALOG|PG_)\b/)

    starts_with_select and not has_dangerous and not has_semicolon and not has_comments and not has_system_tables
  end

  @doc """
  Recommends a chart type based on the query pattern.
  Returns one of: "bar", "line", "pie", "table", "number"
  """
  def recommend_chart_type(user_query, sql) do
    query_lower = String.downcase(user_query)
    sql_upper = String.upcase(sql)

    cond do
      # Time-series queries → line chart
      String.contains?(sql_upper, "DATE_TRUNC") and String.contains?(sql_upper, "GROUP BY") ->
        "line"

      # Product type distribution → pie chart
      String.contains?(query_lower, "by type") or String.contains?(query_lower, "distribution") or
      (String.contains?(sql_upper, "PRODUCT_TYPE") and String.contains?(sql_upper, "GROUP BY")) ->
        "pie"

      # Ranked/comparison queries → bar chart
      String.contains?(sql_upper, "GROUP BY") and String.contains?(sql_upper, "ORDER BY") ->
        "bar"

      # Simple aggregation (single number result) → number display
      String.match?(sql_upper, ~r/^SELECT\s+(COALESCE\()?SUM|COUNT|AVG/) and
      not String.contains?(sql_upper, "GROUP BY") ->
        "number"

      # Default → table
      true ->
        "table"
    end
  end

  defp generate_summary(user_query) do
    query_lower = String.downcase(user_query)

    cond do
      String.contains?(query_lower, "revenue") or String.contains?(query_lower, "how much") ->
        "Revenue analysis"
      String.contains?(query_lower, "how many") or String.contains?(query_lower, "count") ->
        "Count analysis"
      String.contains?(query_lower, "top") or String.contains?(query_lower, "best") ->
        "Top performers"
      String.contains?(query_lower, "week") ->
        "Weekly breakdown"
      String.contains?(query_lower, "month") ->
        "Monthly breakdown"
      String.contains?(query_lower, "product") ->
        "Product analysis"
      true ->
        "Query results"
    end
  end
end
