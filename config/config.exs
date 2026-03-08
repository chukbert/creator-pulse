import Config

config :creator_pulse, CreatorPulseWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [html: CreatorPulseWeb.ErrorHTML, json: CreatorPulseWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: CreatorPulse.PubSub,
  live_view: [signing_salt: "creator_pulse_secret"]

config :creator_pulse, ecto_repos: [CreatorPulse.Repo]

config :creator_pulse, CreatorPulse.Repo,
  url: System.get_env("DATABASE_URL", "ecto://postgres:postgres@localhost:5432/creator_pulse_dev"),
  pool_size: 10

config :creator_pulse, CreatorPulseWeb.Endpoint,
  secret_key_base: "creator_pulse_secret_key_base_development_min_64_chars_long_abc123",
  live_socket: "/live",
  http: [ip: {0, 0, 0, 0}, port: 4000]

config :logger, :console,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

config :phoenix, :json_library, Jason

config :tailwind, :version, "4.1.12"

# Gemini AI Configuration
config :creator_pulse, :gemini_api_key, System.get_env("GEMINI_API_KEY", "")

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"
