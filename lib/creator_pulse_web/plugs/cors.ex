defmodule CreatorPulseWeb.Plugs.CORS do
  @moduledoc """
  Simple CORS plug for allowing cross-origin requests from
  development servers (Nuxt on :3000, Vite on :5173) and same-origin.
  """
  import Plug.Conn

  @allowed_origins [
    "http://localhost:3000",
    "http://localhost:5173",
    "http://127.0.0.1:3000",
    "http://127.0.0.1:5173"
  ]

  def init(opts), do: opts

  def call(conn, _opts) do
    origin = get_req_header(conn, "origin") |> List.first()

    conn =
      if origin in @allowed_origins do
        conn
        |> put_resp_header("access-control-allow-origin", origin)
        |> put_resp_header("access-control-allow-methods", "GET, POST, PUT, DELETE, OPTIONS")
        |> put_resp_header("access-control-allow-headers", "content-type, authorization, x-requested-with")
        |> put_resp_header("access-control-allow-credentials", "true")
        |> put_resp_header("access-control-max-age", "3600")
      else
        conn
      end

    # Handle preflight OPTIONS requests
    if conn.method == "OPTIONS" do
      conn
      |> send_resp(204, "")
      |> halt()
    else
      conn
    end
  end
end
