defmodule CreatorPulse.Transaction do
  use Ecto.Schema
  import Ecto.Changeset
  import Ecto.Query

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "transactions" do
    field :buyer_email, :string
    field :amount_paid_idr, :integer
    field :status, :string
    field :purchased_at, :utc_datetime

    belongs_to :product, CreatorPulse.Product

    timestamps(type: :utc_datetime)
  end

  def statuses, do: ~w(pending success failed refunded)

  def changeset(transaction, attrs) do
    transaction
    |> cast(attrs, [:buyer_email, :amount_paid_idr, :status, :product_id, :purchased_at])
    |> validate_required([:buyer_email, :amount_paid_idr, :status, :product_id, :purchased_at])
    |> validate_inclusion(:status, statuses())
    |> validate_number(:amount_paid_idr, greater_than: 0)
  end

  def successful(query \\ __MODULE__) do
    from t in query, where: t.status == "success"
  end

  def by_product(query \\ __MODULE__, product_id) do
    from t in query, where: t.product_id == ^product_id
  end

  def date_range(query \\ __MODULE__, start_date, end_date) do
    from t in query,
      where: t.purchased_at >= ^start_date and t.purchased_at <= ^end_date
  end

  def revenue_by_period(query \\ __MODULE__) do
    from t in query,
      where: t.status == "success",
      select: {fragment("date_trunc('day', purchased_at)"), sum(t.amount_paid_idr)},
      group_by: fragment("date_trunc('day', purchased_at)")
  end
end
