defmodule WatchTogether.Repo.Migrations.CreateSubtitles do
  use Ecto.Migration

  def change do
    create table(:subtitles, primary_key: false) do
      add :id, :uuid, primary_key: true, default: fragment("gen_random_uuid()")
      add :video_id, references(:videos, on_delete: :delete_all, type: :bigint)
      add :language, :string, size: 16
      add :label, :string
      add :storage_path, :string
      add :size_bytes, :bigint
      timestamps(type: :utc_datetime_usec)
    end

    create index(:subtitles, [:video_id])
  end
end
