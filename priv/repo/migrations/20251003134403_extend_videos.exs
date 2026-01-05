defmodule WatchTogether.Repo.Migrations.ExtendVideos do
  use Ecto.Migration

  def change do
    # Премахваме старите, прости колони
    alter table(:videos) do
      remove :title
      remove :filename
      remove :path
    end

    # Добавяме всички нови, по-добре дефинирани колони
    alter table(:videos) do
      add :uuid, :uuid, default: fragment("gen_random_uuid()")
      add :title, :string, size: 255
      add :storage_path, :string, size: 1024
      add :manifest_path, :string, size: 1024
      add :mime_type, :string
      add :duration_seconds, :integer
      add :size_bytes, :bigint

      # ТОВА Е НОВИЯТ, ПО-ДОБЪР НАЧИН:
      # Създава колона uploaded_by_id И веднага я свързва с users.id
      add :uploaded_by_id, references(:users, type: :uuid)

      add :status, :string, default: "uploaded"
      add :checksum, :string
      add :metadata, :jsonb, default: fragment("'{}'::jsonb")
      add :is_public, :boolean, default: false
    end

    # Вече не ни трябва create constraint, защото references() го направи за нас.
    # Оставяме само индексите.
    create index(:videos, [:uploaded_by_id])
    create index(:videos, [:status])
    create index(:videos, [:inserted_at])
    create unique_index(:videos, [:uuid])
  end
end
