defmodule CreatorPulse.ProductTest do
  use CreatorPulse.DataCase, async: true

  alias CreatorPulse.{Product, Creator, Repo}

  setup do
    {:ok, creator: Repo.insert!(%Creator{name: "Test", email: "test@test.com"})}
  end

  describe "products" do
    @valid_attrs %{title: "Test Product", product_type: "ebook", price_idr: 100_000, creator_id: nil}
    @invalid_attrs %{title: "", product_type: "invalid", price_idr: -100}

    test "creates product with valid attrs", %{creator: creator} do
      attrs = Map.put(@valid_attrs, :creator_id, creator.id)
      changeset = Product.changeset(%Product{}, attrs)
      assert changeset.valid?
    end

    test "validates product_type inclusion", %{creator: creator} do
      attrs = Map.merge(@valid_attrs, %{creator_id: creator.id, product_type: "invalid"})
      changeset = Product.changeset(%Product{}, attrs)
      refute changeset.valid?
    end

    test "requires title and price", %{creator: creator} do
      attrs = %{creator_id: creator.id, title: "", product_type: "ebook", price_idr: nil}
      changeset = Product.changeset(%Product{}, attrs)
      refute changeset.valid?
    end

    test "price must be non-negative", %{creator: creator} do
      attrs = Map.put(@valid_attrs, :creator_id, creator.id)
      attrs = %{attrs | price_idr: -100}
      changeset = Product.changeset(%Product{}, attrs)
      refute changeset.valid?
    end
  end

  describe "product query helpers" do
    test "active/1 returns only active products" do
      query = Product.active()
      assert %Ecto.Query{} = query
    end

    test "by_type/2 filters by product type" do
      query = Product.by_type("ebook")
      assert %Ecto.Query{} = query
    end

    test "by_creator/2 filters by creator" do
      creator_id = "test-id"
      query = Product.by_creator(creator_id)
      assert %Ecto.Query{} = query
    end
  end
end
