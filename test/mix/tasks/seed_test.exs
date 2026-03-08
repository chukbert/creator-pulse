defmodule Mix.Tasks.SeedTest do
  use CreatorPulse.DataCase, async: false
  alias Mix.Tasks.Seed
  alias CreatorPulse.{Creator, Product, Transaction, PageView, Repo}

  test "seed script runs successfully and creates records" do
    # Run the seed script
    Seed.run([])

    # Verify that records were created
    assert Repo.aggregate(Creator, :count, :id) == 3
    assert Repo.aggregate(Product, :count, :id) == 24
    assert Repo.aggregate(Transaction, :count, :id) > 0
    assert Repo.aggregate(PageView, :count, :id) > 0
  end
end
