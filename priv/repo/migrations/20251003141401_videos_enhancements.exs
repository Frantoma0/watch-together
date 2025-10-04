defmodule WatchTogether.Repo.Migrations.VideosEnhancements do
  use Ecto.Migration

  def change do
    alter table(:videos) do
      add :deleted_at, :utc_datetime_usec
      add :thumbnail_path, :string, size: 1024
      add :duration_ms, :bigint
      add :width, :integer
      add :height, :integer
      add :fps, :numeric
      add :etag, :string
      add :visibility, :string, default: "private" # private|public|unlisted
    end

    # GIN index on metadata for fast jsonb queries
    execute "CREATE INDEX IF NOT EXISTS videos_metadata_gin_index ON videos USING gin (metadata);"

    # Partial index for ready videos (optional but useful)
    execute "CREATE INDEX IF NOT EXISTS videos_ready_idx ON videos (inserted_at) WHERE status = 'ready';"

    # Check constraint for status column (allowed values)
    execute """
    ALTER TABLE videos
    ADD CONSTRAINT videos_status_check
    CHECK (status IN ('uploaded', 'transcoding', 'ready', 'failed'));
    """
  end
end
