defmodule CreatorPulse.Product do
  use Ecto.Schema
  import Ecto.Changeset
  import Ecto.Query

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "products" do
    field :title, :string
    field :product_type, :string
    field :price_idr, :integer
    field :is_active, :boolean, default: true

    belongs_to :creator, CreatorPulse.Creator
    has_many :transactions, CreatorPulse.Transaction

    timestamps(type: :utc_datetime)
  end

  def product_types, do: ~w(ebook course template software)

  def changeset(product, attrs) do
    product
    |> cast(attrs, [:title, :product_type, :price_idr, :is_active, :creator_id])
    |> validate_required([:title, :product_type, :price_idr, :creator_id])
    |> validate_inclusion(:product_type, product_types())
    |> validate_number(:price_idr, greater_than_or_equal_to: 0)
  end

  def active(query \\ __MODULE__) do
    from p in query, where: p.is_active == true
  end

  def by_type(query \\ __MODULE__, type) do
    from p in query, where: p.product_type == ^type
  end

  def by_creator(query \\ __MODULE__, creator_id) do
    from p in query, where: p.creator_id == ^creator_id
  end
end
