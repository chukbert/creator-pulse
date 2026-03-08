defmodule CreatorPulse.Application do
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      CreatorPulse.Repo,
      CreatorPulse.Telemetry,
      {DNSCluster, query: Application.get_env(:creator_pulse, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: CreatorPulse.PubSub},
      {Finch, name: CreatorPulse.Finch},
      {Registry, keys: :unique, name: CreatorPulse.AgentRegistry},
      {DynamicSupervisor, strategy: :one_for_one, name: CreatorPulse.AgentSupervisor},
      CreatorPulseWeb.Endpoint,
      {CreatorPulse.AI.QueryCache, []}
    ]

    opts = [strategy: :one_for_one, name: CreatorPulse.Supervisor]
    Supervisor.start_link(children, opts)
  end

  @impl true
  def config_change(changed, _new, removed) do
    CreatorPulseWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
