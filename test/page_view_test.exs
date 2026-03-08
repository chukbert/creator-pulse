defmodule CreatorPulse.PageViewTest do
  use CreatorPulse.DataCase, async: true

  alias CreatorPulse.{PageView, Product, Creator, Repo}

  describe "page_views" do
    @valid_attrs %{visitor_id: "visitor-123", viewed_at: DateTime.utc_now()}

    setup do
      creator = Repo.insert!(%Creator{name: "Test", email: "test@test.com"})
      product = Repo.insert!(%Product{
        title: "Test Product",
        product_type: "ebook",
        price_idr: 100_000,
        creator_id: creator.id,
        is_active: true
      })
      %{product: product}
    end

    test "changeset with valid attributes", %{product: product} do
      attrs = Map.put(@valid_attrs, :product_id, product.id)
      changeset = PageView.changeset(%PageView{}, attrs)
      assert changeset.valid?
    end

    test "changeset with invalid attributes" do
      changeset = PageView.changeset(%PageView{}, %{})
      refute changeset.valid?
      assert %{visitor_id: ["can't be blank"], product_id: ["can't be blank"]} = errors_on(changeset)
    end

    test "by_product/2 query", %{product: product} do
      Repo.insert!(%PageView{
        visitor_id: "v1",
        product_id: product.id,
        viewed_at: DateTime.utc_now() |> DateTime.truncate(:second)
      })

      assert Repo.one(PageView.by_product(product.id) |> select([pv], count(pv.id))) == 1
    end

    test "date_range/3 query", %{product: product} do
      now = DateTime.utc_now() |> DateTime.truncate(:second)
      Repo.insert!(%PageView{
        visitor_id: "v1",
        product_id: product.id,
        viewed_at: now
      })

      start_date = DateTime.add(now, -1, :day)
      end_date = DateTime.add(now, 1, :day)

      assert Repo.one(PageView.date_range(start_date, end_date) |> select([pv], count(pv.id))) == 1
      assert Repo.one(PageView.date_range(end_date, DateTime.add(end_date, 1, :day)) |> select([pv], count(pv.id))) == 0
    end

    test "unique_visitors/1 query", %{product: product} do
      now = DateTime.utc_now() |> DateTime.truncate(:second)
      Repo.insert!(%PageView{visitor_id: "v1", product_id: product.id, viewed_at: now})
      Repo.insert!(%PageView{visitor_id: "v1", product_id: product.id, viewed_at: DateTime.add(now, 1, :second)})
      Repo.insert!(%PageView{visitor_id: "v2", product_id: product.id, viewed_at: now})

      assert Repo.one(PageView.unique_visitors()) == 2
    end
  end

  defp errors_on(changeset) do
    Ecto.Changeset.traverse_errors(changeset, fn {msg, opts} ->
      Regex.replace(~r"%{(\w+)}", msg, fn _, key ->
        opts |> Keyword.get(String.to_existing_atom(key), key) |> to_string()
      end)
    end)
  end
end
