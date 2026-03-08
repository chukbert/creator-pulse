defmodule CreatorPulseWeb.Plugs.RateLimiterTest do
  use CreatorPulseWeb.ConnCase, async: false

  alias CreatorPulseWeb.Plugs.RateLimiter

  setup do
    if :ets.whereis(:rate_limiter) != :undefined do
      :ets.delete_all_objects(:rate_limiter)
    end
    :ok
  end

  test "allows requests within limit", %{conn: conn} do
    opts = RateLimiter.init(limit: 2)
    conn = %{conn | request_path: "/test"}
    
    conn = RateLimiter.call(conn, opts)
    assert get_resp_header(conn, "x-ratelimit-remaining") == ["1"]
    refute conn.halted

    conn = RateLimiter.call(conn, opts)
    assert get_resp_header(conn, "x-ratelimit-remaining") == ["0"]
    refute conn.halted
  end

  test "denies requests over limit", %{conn: conn} do
    opts = RateLimiter.init(limit: 1)
    conn = %{conn | request_path: "/limit"}
    
    # First request OK
    conn = RateLimiter.call(conn, opts)
    
    # Second request denied
    conn = RateLimiter.call(conn, opts)
    assert conn.status == 429
    assert conn.halted
    assert get_resp_header(conn, "x-ratelimit-remaining") == ["0"]
    assert get_resp_header(conn, "retry-after") != []
  end
end
