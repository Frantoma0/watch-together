defmodule WatchTogether.Repo.Migrations.PlaybackEventsGinIndex do
  use Ecto.Migration

  def change do
    execute "CREATE INDEX IF NOT EXISTS playback_events_payload_gin_idx ON playback_events USING gin (event_payload);"
  end
end
