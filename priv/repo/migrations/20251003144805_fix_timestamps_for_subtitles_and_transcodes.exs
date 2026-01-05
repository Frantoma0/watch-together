defmodule WatchTogether.Repo.Migrations.FixTimestampsForSubtitlesAndTranscodes do
  use Ecto.Migration

  def up do
    # Коригираме таблицата subtitles
    execute "ALTER TABLE subtitles ALTER COLUMN inserted_at TYPE timestamptz USING inserted_at AT TIME ZONE 'UTC';"
    execute "ALTER TABLE subtitles ALTER COLUMN updated_at TYPE timestamptz USING updated_at AT TIME ZONE 'UTC';"

    # Коригираме таблицата transcodes
    execute "ALTER TABLE transcodes ALTER COLUMN inserted_at TYPE timestamptz USING inserted_at AT TIME ZONE 'UTC';"
    execute "ALTER TABLE transcodes ALTER COLUMN updated_at TYPE timestamptz USING updated_at AT TIME ZONE 'UTC';"
  end

  def down do
    # Връщаме ги към стария тип, ако се наложи rollback
    execute "ALTER TABLE subtitles ALTER COLUMN inserted_at TYPE timestamp without time zone USING inserted_at AT TIME ZONE 'UTC';"
    execute "ALTER TABLE subtitles ALTER COLUMN updated_at TYPE timestamp without time zone USING updated_at AT TIME ZONE 'UTC';"

    execute "ALTER TABLE transcodes ALTER COLUMN inserted_at TYPE timestamp without time zone USING inserted_at AT TIME ZONE 'UTC';"
    execute "ALTER TABLE transcodes ALTER COLUMN updated_at TYPE timestamp without time zone USING updated_at AT TIME ZONE 'UTC';"
  end
end
