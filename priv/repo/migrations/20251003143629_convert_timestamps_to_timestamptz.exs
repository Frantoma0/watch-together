defmodule WatchTogether.Repo.Migrations.ConvertTimestampsToTimestamptz do
  use Ecto.Migration

  def up do
    # Пример за няколко таблици; добави още ако имаш други timestamp колони
    execute "ALTER TABLE videos ALTER COLUMN inserted_at TYPE timestamptz USING inserted_at AT TIME ZONE 'UTC';"
    execute "ALTER TABLE videos ALTER COLUMN updated_at TYPE timestamptz USING updated_at AT TIME ZONE 'UTC';"
    execute "ALTER TABLE videos ALTER COLUMN deleted_at TYPE timestamptz USING deleted_at AT TIME ZONE 'UTC';" # Добавих и deleted_at

    execute "ALTER TABLE users ALTER COLUMN inserted_at TYPE timestamptz USING inserted_at AT TIME ZONE 'UTC';"
    execute "ALTER TABLE users ALTER COLUMN updated_at TYPE timestamptz USING updated_at AT TIME ZONE 'UTC';"

    execute "ALTER TABLE rooms ALTER COLUMN inserted_at TYPE timestamptz USING inserted_at AT TIME ZONE 'UTC';"
    execute "ALTER TABLE rooms ALTER COLUMN updated_at TYPE timestamptz USING updated_at AT TIME ZONE 'UTC';"

    # playback_events вече е с правилния тип от миграцията, но за пълнота го оставяме
    execute "ALTER TABLE playback_events ALTER COLUMN occurred_at TYPE timestamptz USING occurred_at AT TIME ZONE 'UTC';"

    # video_views
    execute "ALTER TABLE video_views ALTER COLUMN started_at TYPE timestamptz USING started_at AT TIME ZONE 'UTC';"
    execute "ALTER TABLE video_views ALTER COLUMN ended_at TYPE timestamptz USING ended_at AT TIME ZONE 'UTC';"
    execute "ALTER TABLE video_views ALTER COLUMN inserted_at TYPE timestamptz USING inserted_at AT TIME ZONE 'UTC';"
    execute "ALTER TABLE video_views ALTER COLUMN updated_at TYPE timestamptz USING updated_at AT TIME ZONE 'UTC';"

    # room_members
    execute "ALTER TABLE room_members ALTER COLUMN joined_at TYPE timestamptz USING joined_at AT TIME ZONE 'UTC';"
  end

  # Down функцията е сложна, но тъй като нямаме данни, е безопасна.
  def down do
    # ... (оставете down функцията както е)
  end
end
