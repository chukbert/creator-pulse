defmodule CreatorPulseWeb.Plugs.RateLimiter do
  @moduledoc """
  Simple token bucket rate limiter using ETS.
  Limits AI endpoints to a configurable number of requests per minute per IP.
  """
  import Plug.Conn

  @default_limit 10
  @window_ms 60_000

  def init(opts) do
    Keyword.merge([limit: @default_limit, window_ms: @window_ms], opts)
  end

  def call(conn, opts) do
    ensure_table_exists()
    limit = Keyword.get(opts, :limit, @default_limit)
    window_ms = Keyword.get(opts, :window_ms, @window_ms)
    key = client_key(conn)
    now = System.monotonic_time(:millisecond)

    case check_rate(key, now, limit, window_ms) do
      {:allow, remaining} ->
        conn
        |> put_resp_header("x-ratelimit-limit", to_string(limit))
        |> put_resp_header("x-ratelimit-remaining", to_string(remaining))

      {:deny, retry_after_ms} ->
        retry_after = max(div(retry_after_ms, 1000), 1)

        conn
        |> put_resp_header("x-ratelimit-limit", to_string(limit))
        |> put_resp_header("x-ratelimit-remaining", "0")
        |> put_resp_header("retry-after", to_string(retry_after))
        |> put_resp_header("content-type", "application/json")
        |> send_resp(429, Jason.encode!(%{
          error: "rate_limit_exceeded",
          message: "Too many requests. Please try again in #{retry_after} seconds.",
          retry_after: retry_after
        }))
        |> halt()
    end
  end

  defp check_rate(key, now, limit, window_ms) do
    case :ets.lookup(:rate_limiter, key) do
      [{^key, count, window_start}] when now - window_start < window_ms ->
        if count < limit do
          :ets.update_counter(:rate_limiter, key, {2, 1})
          {:allow, limit - count - 1}
        else
          {:deny, window_ms - (now - window_start)}
        end

      _ ->
        :ets.insert(:rate_limiter, {key, 1, now})
        {:allow, limit - 1}
    end
  end

  defp client_key(conn) do
    ip =
      conn.remote_ip
      |> :inet.ntoa()
      |> to_string()

    "rate:#{ip}:#{conn.request_path}"
  end

  defp ensure_table_exists do
    case :ets.whereis(:rate_limiter) do
      :undefined -> :ets.new(:rate_limiter, [:named_table, :public, :set])
      _ -> :ok
    end
  end
end
