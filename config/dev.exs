import Config

config :creator_pulse, CreatorPulse.Repo,
  url: System.get_env("DATABASE_URL") || "ecto://postgres:postgres@localhost:5432/creator_pulse_dev",
  pool_size: 10,
  stacktrace: true,
  show_sensitive_data_on_connection_error: true

config :creator_pulse, CreatorPulseWeb.Endpoint,
  http: [ip: {0, 0, 0, 0}, port: 4000],
  check_origin: false,
  secret_key_base: "creator_pulse_secret_key_base_development_min_64_chars_long_abc123"

config :creator_pulse, dev_routes: true
