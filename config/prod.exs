import Config

config :creator_pulse, CreatorPulse.Repo,
  pool_size: String.to_integer(System.get_env("POOL_SIZE") || "10"),
  ssl: true,
  ssl_opts: [
    verify: :verify_peer,
    cacerts: :public_key.cacerts(),
    server_name_indication: ~c"creator-pulse",
    customize_hostname_check: [
      match_fun: :public_key.pkix_verify_hostname_match_fun(:https)
    ]
  ]

config :creator_pulse, CreatorPulseWeb.Endpoint,
  url: [host: "creator-pulse.com", port: 443],
  force_ssl: [hsts: true],
  secret_key_base: System.get_env("SECRET_KEY_BASE"),
  server: true
