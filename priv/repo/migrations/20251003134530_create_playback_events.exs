defmodule WatchTogether.Repo.Migrations.CreatePlaybackEvents do
  use Ecto.Migration

  def change do
    create table(:playback_events) do
      add :room_id, references(:rooms, on_delete: :delete_all, type: :uuid)
      add :user_id, references(:users, on_delete: :nilify_all, type: :uuid)
      add :event_type, :string
      add :event_payload, :jsonb, default: fragment("'{}'::jsonb")
      add :occurred_at, :utc_datetime_usec
    end

    create index(:playback_events, [:room_id])
    create index(:playback_events, [:user_id])
    create index(:playback_events, [:occurred_at])
  end
end
