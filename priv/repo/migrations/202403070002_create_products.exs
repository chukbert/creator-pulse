defmodule CreatorPulse.Repo.Migrations.CreateProducts do
  use Ecto.Migration

  def change do
    create table(:products, primary_key: false) do
      add :id, :uuid, primary_key: true, default: fragment("gen_random_uuid()")
      add :creator_id, references(:creators, type: :uuid, on_delete: :delete_all), null: false
      add :title, :string
      add :product_type, :string
      add :price_idr, :bigint
      add :is_active, :boolean, default: true

      timestamps(type: :utc_datetime)
    end

    create index(:products, [:creator_id])
    create index(:products, [:product_type])
  end
end
