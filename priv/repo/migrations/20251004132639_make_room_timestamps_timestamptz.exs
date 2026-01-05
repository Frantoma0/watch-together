defmodule WatchTogether.Repo.Migrations.MakeRoomTimestampsTimestamptz do
  use Ecto.Migration

  def up do
    execute("""
    ALTER TABLE rooms
    ALTER COLUMN inserted_at TYPE timestamptz
      USING (inserted_at AT TIME ZONE 'UTC'),
    ALTER COLUMN updated_at TYPE timestamptz
      USING (updated_at AT TIME ZONE 'UTC');
    """)
  end

  def down do
    execute("""
    ALTER TABLE rooms
    ALTER COLUMN inserted_at TYPE timestamp
      USING (inserted_at AT TIME ZONE 'UTC'),
    ALTER COLUMN updated_at TYPE timestamp
      USING (updated_at AT TIME ZONE 'UTC');
    """)
  end
end
