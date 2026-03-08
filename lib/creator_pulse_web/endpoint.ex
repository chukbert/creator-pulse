defmodule CreatorPulseWeb.Endpoint do
  use Phoenix.Endpoint, otp_app: :creator_pulse

  @session_options [
    store: :cookie,
    key: "_creator_pulse_key",
    signing_salt: "creator_pulse_signing_salt",
    same_site: "Lax"
  ]

  socket "/live", Phoenix.LiveView.Socket,
    websocket: [connect_info: [session: @session_options]],
    longpoll: false

  plug Plug.Static,
    at: "/",
    from: :creator_pulse,
    gzip: false,
    only: CreatorPulseWeb.static_paths()

  plug Plug.RequestId
  plug Plug.Telemetry, event_prefix: [:phoenix, :endpoint]

  plug Plug.Parsers,
    parsers: [:urlencoded, :multipart, :json],
    pass: ["*/*"],
    json_decoder: Phoenix.json_library()

  plug Plug.MethodOverride
  plug Plug.Head
  plug Plug.Session, @session_options
  plug CreatorPulseWeb.Router
end
