defmodule CreatorPulse.Repo.Migrations.CreateTransactions do
  use Ecto.Migration

  def change do
    create table(:transactions, primary_key: false) do
      add :id, :uuid, primary_key: true, default: fragment("gen_random_uuid()")
      add :product_id, references(:products, type: :uuid, on_delete: :delete_all), null: false
      add :buyer_email, :string
      add :amount_paid_idr, :integer
      add :status, :string
      add :purchased_at, :utc_datetime, null: false, default: fragment("NOW()")

      timestamps(type: :utc_datetime)
    end

    create index(:transactions, [:product_id])
    create index(:transactions, [:status])
    create index(:transactions, [:purchased_at])
    create index(:transactions, [:product_id, :purchased_at])
  end
end
