import Config

# Use explicit URL - this takes precedence over individual params
config :creator_pulse, CreatorPulse.Repo,
  url: "ecto://postgres:postgres@db:5432/creator_pulse_test#{System.get_env("MIX_TEST_PARTITION")}",
  pool: Ecto.Adapters.SQL.Sandbox,
  pool_size: 10

config :creator_pulse, CreatorPulseWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "creator_pulse_secret_key_base_test_min_64_chars_long_abc123_extra_padding",
  server: false

config :creator_pulse, :gemini_req_options, plug: {Req.Test, CreatorPulse.AI.TextToSQL}
