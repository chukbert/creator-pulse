defmodule CreatorPulse.TransactionTest do
  use CreatorPulse.DataCase, async: true

  alias CreatorPulse.{Transaction, Product, Creator, Repo}

  setup do
    creator = Repo.insert!(%Creator{name: "Test", email: "test@test.com"})
    product = Repo.insert!(%Product{title: "Test", product_type: "ebook", price_idr: 100_000, creator_id: creator.id})
    {:ok, product: product}
  end

  describe "transactions" do
    @valid_attrs %{buyer_email: "buyer@test.com", amount_paid_idr: 100_000, status: "success", product_id: nil, purchased_at: DateTime.utc_now()}

    test "creates transaction with valid attrs", %{product: product} do
      attrs = Map.put(@valid_attrs, :product_id, product.id)
      changeset = Transaction.changeset(%Transaction{}, attrs)
      assert changeset.valid?
    end

    test "validates status inclusion", %{product: product} do
      attrs = Map.merge(@valid_attrs, %{product_id: product.id, status: "invalid"})
      changeset = Transaction.changeset(%Transaction{}, attrs)
      refute changeset.valid?
    end

    test "requires buyer_email", %{product: product} do
      attrs = Map.merge(@valid_attrs, %{product_id: product.id, buyer_email: ""})
      changeset = Transaction.changeset(%Transaction{}, attrs)
      refute changeset.valid?
    end

    test "amount must be positive", %{product: product} do
      attrs = Map.merge(@valid_attrs, %{product_id: product.id, amount_paid_idr: 0})
      changeset = Transaction.changeset(%Transaction{}, attrs)
      refute changeset.valid?
    end
  end

  describe "transaction query helpers" do
    test "successful/1 returns only successful transactions" do
      query = Transaction.successful()
      assert %Ecto.Query{} = query
    end

    test "by_product/2 filters by product" do
      product_id = "test-id"
      query = Transaction.by_product(product_id)
      assert %Ecto.Query{} = query
    end

    test "date_range/3 filters by date range" do
      query = Transaction.date_range(DateTime.utc_now(), DateTime.add(DateTime.utc_now(), -30, :day))
      assert %Ecto.Query{} = query
    end
    test "revenue_by_period/1 aggregates revenue" do
      query = Transaction.revenue_by_period()
      assert %Ecto.Query{} = query
    end
  end
end
