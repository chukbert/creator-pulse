# Use official Elixir image
FROM elixir:1.16-otp-25

# Install PostgreSQL client
RUN apt-get update && apt-get install -y postgresql-client && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copy mix files first for caching dependencies
COPY mix.exs ./
COPY config ./config

# Install dependencies
RUN mix local.hex --force
RUN mix local.rebar --force
RUN mix deps.get

# Copy the rest of the application
COPY . .

# Compile
RUN mix compile

# Setup database and run migrations
RUN mix ecto.create || true
RUN mix ecto.migrate || true

EXPOSE 4000

CMD ["mix", "phx.server"]
