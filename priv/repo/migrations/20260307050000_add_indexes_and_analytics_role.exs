defmodule CreatorPulse.Repo.Migrations.AddIndexesAndAnalyticsRole do
  use Ecto.Migration

  def up do
    # Add B-Tree indexes for AI analytics performance
    create_if_not_exists index(:transactions, [:purchased_at])
    create_if_not_exists index(:transactions, [:status])
    create_if_not_exists index(:transactions, [:product_id, :status])
    create_if_not_exists index(:transactions, [:purchased_at, :status])
    create_if_not_exists index(:products, [:creator_id])
    create_if_not_exists index(:products, [:product_type])
    create_if_not_exists index(:page_views, [:viewed_at])
    create_if_not_exists index(:page_views, [:product_id])

    # Create read-only analytics role for AI-generated query execution
    execute """
    DO $$
    BEGIN
      IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'analytics_reader') THEN
        CREATE ROLE analytics_reader LOGIN PASSWORD 'analytics_readonly_password';
      END IF;
    END
    $$;
    """

    execute "GRANT CONNECT ON DATABASE #{current_database()} TO analytics_reader;"
    execute "GRANT USAGE ON SCHEMA public TO analytics_reader;"
    execute "GRANT SELECT ON ALL TABLES IN SCHEMA public TO analytics_reader;"
    execute "ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT ON TABLES TO analytics_reader;"
  end

  def down do
    drop_if_exists index(:transactions, [:purchased_at])
    drop_if_exists index(:transactions, [:status])
    drop_if_exists index(:transactions, [:product_id, :status])
    drop_if_exists index(:transactions, [:purchased_at, :status])
    drop_if_exists index(:products, [:creator_id])
    drop_if_exists index(:products, [:product_type])
    drop_if_exists index(:page_views, [:viewed_at])
    drop_if_exists index(:page_views, [:product_id])

    execute "REVOKE ALL PRIVILEGES ON ALL TABLES IN SCHEMA public FROM analytics_reader;"
    execute "REVOKE ALL PRIVILEGES ON SCHEMA public FROM analytics_reader;"
    execute "DROP ROLE IF EXISTS analytics_reader;"
  end

  defp current_database do
    config = Application.get_env(:creator_pulse, CreatorPulse.Repo, [])
    url = config[:url] || ""
    # Extract database name from URL
    case URI.parse(url) do
      %{path: "/" <> db_name} -> db_name
      _ -> "creator_pulse_dev"
    end
  end
end
