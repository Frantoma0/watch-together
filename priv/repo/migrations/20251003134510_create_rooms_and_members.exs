defmodule WatchTogether.Repo.Migrations.CreateRoomsAndMembers do
  use Ecto.Migration

  def change do
    create table(:rooms, primary_key: false) do
      add :id, :uuid, primary_key: true, default: fragment("gen_random_uuid()")
      add :video_id, references(:videos, on_delete: :nilify_all, type: :bigint)
      add :host_user_id, references(:users, on_delete: :nilify_all, type: :uuid)
      add :is_live, :boolean, default: false
      add :mode, :string, default: "host-driven"
      add :metadata, :jsonb, default: fragment("'{}'::jsonb")
      timestamps(type: :utc_datetime_usec)
    end

    create table(:room_members) do
      add :room_id, references(:rooms, on_delete: :delete_all, type: :uuid)
      add :user_id, references(:users, on_delete: :delete_all, type: :uuid)
      add :role, :string, default: "participant"
      add :joined_at, :utc_datetime_usec
    end

    create index(:rooms, [:host_user_id])
    create index(:room_members, [:room_id])
    create index(:room_members, [:user_id])
  end
end
