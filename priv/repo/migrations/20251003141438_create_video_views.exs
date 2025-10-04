defmodule WatchTogether.Repo.Migrations.CreateVideoViews do
  use Ecto.Migration

  def change do
    create table(:video_views) do
      # Използваме references(), което е по-идиоматично и създава външен ключ и индекс
      add :video_id, references(:videos, on_delete: :nothing, type: :bigint), null: false
      add :user_id, references(:users, on_delete: :nilify_all, type: :uuid)
      add :session_id, :uuid
      add :started_at, :utc_datetime_usec
      add :ended_at, :utc_datetime_usec
      add :watch_seconds, :integer
      add :user_agent, :string
      add :ip, :inet
      timestamps(type: :utc_datetime_usec)
    end

    create index(:video_views, [:video_id])
    create index(:video_views, [:user_id])
    create index(:video_views, [:started_at])
  end
end
