defmodule WatchTogether.Repo.Migrations.CreateVideos do
  use Ecto.Migration

  def change do
    create table(:videos) do
      add :title, :string
      add :filename, :string
      add :path, :string

      timestamps(type: :utc_datetime)
    end
  end
end
