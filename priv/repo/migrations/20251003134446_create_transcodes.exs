defmodule WatchTogether.Repo.Migrations.CreateTranscodes do
  use Ecto.Migration

  def change do
    create table(:transcodes) do
      add :video_id, references(:videos, on_delete: :delete_all, type: :bigint)
      add :preset, :string
      add :status, :string, default: "queued"
      add :manifest_path, :string
      add :logs, :jsonb, default: fragment("'{}'::jsonb")
      add :attempts, :integer, default: 0
      timestamps(type: :utc_datetime_usec)
    end

    create index(:transcodes, [:video_id])
    create index(:transcodes, [:status])
  end
end
