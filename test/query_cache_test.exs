defmodule CreatorPulse.AI.QueryCacheTest do
  use ExUnit.Case, async: false

  alias CreatorPulse.AI.QueryCache

  setup do
    QueryCache.clear()
    :ok
  end

  describe "QueryCache" do
    test "put and get" do
      QueryCache.put("test-hash", %{data: "test"})
      result = QueryCache.get("test-hash")
      assert result == %{data: "test"}
    end

    test "get returns nil for non-existent key" do
      result = QueryCache.get("non-existent")
      assert result == nil
    end

    test "tracks hits and misses" do
      QueryCache.put("key1", "value1")

      _ = QueryCache.get("key1")
      _ = QueryCache.get("key2")

      stats = QueryCache.stats()
      assert stats.hits == 1
      assert stats.misses == 1
    end

    test "clear resets cache" do
      QueryCache.put("key", "value")
      QueryCache.clear()

      result = QueryCache.get("key")
      assert result == nil
    end

    test "cache size is tracked" do
      QueryCache.put("key1", "value1")
      QueryCache.put("key2", "value2")

      stats = QueryCache.stats()
      assert stats.cache_size == 2
    end

    test "hit rate is calculated correctly" do
      QueryCache.put("key1", "value1")

      # 2 hits, 1 miss
      _ = QueryCache.get("key1")
      _ = QueryCache.get("key1")
      _ = QueryCache.get("missing")

      stats = QueryCache.stats()
      assert stats.hits == 2
      assert stats.misses == 1
      assert stats.hit_rate == 66.67
    end

    test "stats include ttl_seconds" do
      stats = QueryCache.stats()
      assert Map.has_key?(stats, :ttl_seconds)
      assert stats.ttl_seconds == 15 * 60
    end

    test "overwriting a key updates the value" do
      QueryCache.put("key", "old")
      QueryCache.put("key", "new")

      result = QueryCache.get("key")
      assert result == "new"
    end

    test "getting an expired item returns nil" do
      # We need to simulate an expired item by setting it with an old timestamp
      # Since we can't easily manipulate the timestamp via the public API,
      # we'll send a direct manual message to the GenServer
      current_time = DateTime.utc_now()
      expired_time = DateTime.add(current_time, -16 * 60, :second) # 16 minutes ago

      :sys.replace_state(QueryCache, fn state ->
        new_cache = Map.put(state.cache, "expired-key", {"expired-data", expired_time})
        %{state | cache: new_cache}
      end)

      # Attempt to get the expired key
      result = QueryCache.get("expired-key")
      
      # It should return nil because it's expired
      assert result == nil
      
      # The state should update to track the miss and remove the key
      stats = QueryCache.stats()
      assert stats.misses == 1
      assert stats.cache_size == 0
    end

    test "cleanup removes expired items" do
      current_time = DateTime.utc_now()
      expired_time = DateTime.add(current_time, -16 * 60, :second) # 16 minutes ago
      valid_time = DateTime.add(current_time, -5 * 60, :second)    # 5 minutes ago

      :sys.replace_state(QueryCache, fn state ->
        new_cache = state.cache
          |> Map.put("expired-key", {"expired", expired_time})
          |> Map.put("valid-key", {"valid", valid_time})
        %{state | cache: new_cache}
      end)

      # Trigger cleanup manually
      send(QueryCache, :cleanup)

      # Allow a tiny bit of time for the message to be processed
      :timer.sleep(10)

      stats = QueryCache.stats()
      # Only the valid key should remain
      assert stats.cache_size == 1
      
      # Verify which key remains
      assert QueryCache.get("valid-key") == "valid"
      assert QueryCache.get("expired-key") == nil
    end
  end
end
