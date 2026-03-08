defmodule CreatorPulse.Repo.Migrations.CreatePageViews do
  use Ecto.Migration

  def change do
    create table(:page_views, primary_key: false) do
      add :id, :uuid, primary_key: true, default: fragment("gen_random_uuid()")
      add :product_id, references(:products, type: :uuid, on_delete: :delete_all), null: false
      add :visitor_id, :string
      add :viewed_at, :utc_datetime, null: false, default: fragment("NOW()")

      timestamps(type: :utc_datetime)
    end

    create index(:page_views, [:product_id])
    create index(:page_views, [:viewed_at])
  end
end
