defmodule CreatorPulseWeb.Plugs.CORSTest do
  use CreatorPulseWeb.ConnCase, async: true

  alias CreatorPulseWeb.Plugs.CORS

  test "init/1 returns options unchanged" do
    assert CORS.init([param: 1]) == [param: 1]
  end

  test "adds CORS headers for allowed origins", %{conn: conn} do
    conn = conn
    |> put_req_header("origin", "http://localhost:3000")
    |> CORS.call([])

    assert get_resp_header(conn, "access-control-allow-origin") == ["http://localhost:3000"]
    assert get_resp_header(conn, "access-control-allow-credentials") == ["true"]
  end

  test "does not add headers for disallowed origins", %{conn: conn} do
    conn = conn
    |> put_req_header("origin", "http://hacker.com")
    |> CORS.call([])

    assert get_resp_header(conn, "access-control-allow-origin") == []
  end

  test "handles OPTIONS preflight", %{conn: conn} do
    conn = %{conn | method: "OPTIONS"}
    conn = conn
    |> put_req_header("origin", "http://localhost:3000")
    |> CORS.call([])

    assert conn.status == 204
    assert conn.halted
    assert get_resp_header(conn, "access-control-allow-methods") != []
  end
end
