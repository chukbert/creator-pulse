defmodule CreatorPulse.Creator do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "creators" do
    field :name, :string
    field :email, :string

    has_many :products, CreatorPulse.Product

    timestamps(type: :utc_datetime)
  end

  def changeset(creator, attrs) do
    creator
    |> cast(attrs, [:name, :email])
    |> validate_required([:name, :email])
    |> validate_format(:email, ~r/@/)
    |> unique_constraint(:email)
  end
end
