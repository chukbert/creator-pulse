defmodule CreatorPulse.PageView do
  use Ecto.Schema
  import Ecto.Changeset
  import Ecto.Query

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "page_views" do
    field :visitor_id, :string
    field :viewed_at, :utc_datetime

    belongs_to :product, CreatorPulse.Product

    timestamps(type: :utc_datetime)
  end

  def changeset(page_view, attrs) do
    page_view
    |> cast(attrs, [:visitor_id, :product_id, :viewed_at])
    |> validate_required([:visitor_id, :product_id, :viewed_at])
  end

  def by_product(query \\ __MODULE__, product_id) do
    from pv in query, where: pv.product_id == ^product_id
  end

  def date_range(query \\ __MODULE__, start_date, end_date) do
    from pv in query,
      where: pv.viewed_at >= ^start_date and pv.viewed_at <= ^end_date
  end

  def unique_visitors(query \\ __MODULE__) do
    from pv in query, select: count(fragment("DISTINCT ?", pv.visitor_id))
  end
end
