defmodule CreatorPulse.ChaosTest do
  use CreatorPulse.DataCase, async: false

  alias CreatorPulse.AI.QueryCache
  alias CreatorPulse.Repo
  alias CreatorPulse.Creator

  describe "Chaos Tests - Query Cache" do
    test "handles rapid concurrent writes" do
      QueryCache.clear()

      tasks = for i <- 1..100 do
        Task.async(fn ->
          QueryCache.put("key-#{i}", %{data: i})
        end)
      end

      Enum.each(tasks, &Task.await/1)

      stats = QueryCache.stats()
      assert stats.cache_size == 100
    end

    test "handles rapid concurrent reads" do
      QueryCache.clear()

      # Pre-populate
      for i <- 1..50 do
        QueryCache.put("key-#{i}", %{data: i})
      end

      # Concurrent reads
      tasks = for i <- 1..50 do
        Task.async(fn ->
          for _ <- 1..10 do
            QueryCache.get("key-#{i}")
          end
        end)
      end

      Enum.each(tasks, &Task.await/1)

      stats = QueryCache.stats()
      assert stats.hits > 0
    end

    test "recovers from invalid input" do
      assert QueryCache.get("") == nil
      assert QueryCache.get(nil) == nil
    end
  end

  describe "Chaos Tests - Database" do
    test "handles rapid transaction inserts" do
      creator = Repo.insert!(%Creator{name: "Test", email: "test@test.com"})

      # This tests database connection pool handling
      for i <- 1..50 do
        Repo.insert!(%Creator{
          name: "Creator #{i}",
          email: "creator#{i}@test.com"
        })
      end

      count = Repo.aggregate(Creator, :count)
      assert count >= 50
    end
  end
end
