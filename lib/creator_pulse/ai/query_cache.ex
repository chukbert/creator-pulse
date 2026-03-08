defmodule CreatorPulse.AI.QueryCache do
  @moduledoc """
  GenServer-based in-memory cache for AI query results.
  Uses OTP to manage cache state with TTL-based expiration.
  """
  use GenServer

  # TTL in seconds (15 minutes)
  @cache_ttl_seconds 15 * 60

  def start_link(opts \\ []) do
    GenServer.start_link(__MODULE__, opts, name: __MODULE__)
  end

  def get(query_hash) do
    GenServer.call(__MODULE__, {:get, query_hash})
  end

  def put(query_hash, result) do
    GenServer.call(__MODULE__, {:put, query_hash, result})
  end

  def clear do
    GenServer.call(__MODULE__, :clear)
  end

  def stats do
    GenServer.call(__MODULE__, :stats)
  end

  @impl true
  def init(_opts) do
    # Schedule periodic cleanup every 5 minutes
    schedule_cleanup()
    {:ok, %{cache: %{}, hits: 0, misses: 0}}
  end

  @impl true
  def handle_call({:get, query_hash}, _from, state) do
    case Map.get(state.cache, query_hash) do
      nil ->
        {:reply, nil, %{state | misses: state.misses + 1}}

      {result, timestamp} ->
        age = DateTime.diff(DateTime.utc_now(), timestamp, :second)

        if age < @cache_ttl_seconds do
          {:reply, result, %{state | hits: state.hits + 1}}
        else
          new_cache = Map.delete(state.cache, query_hash)
          {:reply, nil, %{state | cache: new_cache, misses: state.misses + 1}}
        end
    end
  end

  @impl true
  def handle_call({:put, query_hash, result}, _from, state) do
    new_cache = Map.put(state.cache, query_hash, {result, DateTime.utc_now()})
    {:reply, :ok, %{state | cache: new_cache}}
  end

  @impl true
  def handle_call(:clear, _from, _state) do
    {:reply, :ok, %{cache: %{}, hits: 0, misses: 0}}
  end

  @impl true
  def handle_call(:stats, _from, state) do
    total = state.hits + state.misses
    hit_rate = if total > 0, do: Float.round(state.hits / total * 100, 2), else: 0.0

    {:reply, %{
      hits: state.hits,
      misses: state.misses,
      hit_rate: hit_rate,
      cache_size: map_size(state.cache),
      ttl_seconds: @cache_ttl_seconds
    }, state}
  end

  @impl true
  def handle_info(:cleanup, state) do
    now = DateTime.utc_now()

    new_cache =
      state.cache
      |> Enum.reject(fn {_key, {_result, timestamp}} ->
        DateTime.diff(now, timestamp, :second) >= @cache_ttl_seconds
      end)
      |> Map.new()

    schedule_cleanup()
    {:noreply, %{state | cache: new_cache}}
  end

  defp schedule_cleanup do
    Process.send_after(self(), :cleanup, 5 * 60 * 1000)
  end
end
