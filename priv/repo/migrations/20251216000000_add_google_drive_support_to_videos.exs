defmodule WatchTogether.Repo.Migrations.AddGoogleDriveSupportToVideos do
  use Ecto.Migration

  def change do
    alter table(:videos) do
      add :storage_type, :string, default: "local", null: false
      add :google_drive_file_id, :string
      add :google_drive_url, :string
    end

    create index(:videos, [:storage_type])
    create index(:videos, [:google_drive_file_id])
  end
end
