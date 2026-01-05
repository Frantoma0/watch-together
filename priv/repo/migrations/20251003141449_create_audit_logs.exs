defmodule WatchTogether.Repo.Migrations.CreateAuditLogs do
  use Ecto.Migration

  def change do
    create table(:audit_logs) do
      add :actor_id, :uuid
      add :action, :string
      add :resource_type, :string
      add :resource_id, :string
      add :payload, :jsonb, default: fragment("'{}'::jsonb")
      timestamps(type: :utc_datetime_usec)
    end

    create index(:audit_logs, [:actor_id])
    create index(:audit_logs, [:resource_type])
  end
end