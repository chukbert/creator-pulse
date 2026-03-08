defmodule CreatorPulse.EdgeCasesTest do
  use CreatorPulse.DataCase, async: true

  alias CreatorPulse.{Creator, Product, Transaction, PageView, Repo}

  describe "Edge Cases" do
    test "handles empty database" do
      Repo.delete_all(Transaction)
      Repo.delete_all(PageView)
      Repo.delete_all(Product)
      Repo.delete_all(Creator)

      creators = Repo.all(Creator)
      assert creators == []
    end

    test "handles nil values in optional fields" do
      creator = Repo.insert!(%Creator{name: "Test", email: "test@test.com"})

      product = Repo.insert!(%Product{
        title: "Test Product",
        product_type: "ebook",
        price_idr: 100_000,
        creator_id: creator.id,
        is_active: true
      })

      assert product.id != nil
    end

    test "handles very large numbers" do
      creator = Repo.insert!(%Creator{name: "Test", email: "test@test.com"})

      product = Repo.insert!(%Product{
        title: "Expensive Product",
        product_type: "software",
        price_idr: 999_999_999_999,
        creator_id: creator.id,
        is_active: true
      })

      assert product.price_idr == 999_999_999_999
    end

    test "handles unicode in text fields" do
      creator = Repo.insert!(%Creator{name: "Тест", email: "test@test.com"})

      product = Repo.insert!(%Product{
        title: "Продукт",
        product_type: "ebook",
        price_idr: 100_000,
        creator_id: creator.id,
        is_active: true
      })

      assert product.title == "Продукт"
    end

    test "handles very long strings" do
      long_name = String.duplicate("a", 1000)

      assert %Creator{} = Repo.insert!(%Creator{
        name: long_name,
        email: "test@test.com"
      })
    end
  end
end
