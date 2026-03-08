defmodule CreatorPulse.Repo.Migrations.CreateCreators do
  use Ecto.Migration

  def change do
    create table(:creators, primary_key: false) do
      add :id, :uuid, primary_key: true, default: fragment("gen_random_uuid()")
      add :name, :text
      add :email, :string

      timestamps(type: :utc_datetime)
    end

    create unique_index(:creators, [:email])
  end
end
