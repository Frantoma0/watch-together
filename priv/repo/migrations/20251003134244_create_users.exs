defmodule WatchTogether.Repo.Migrations.CreateUsers do
  use Ecto.Migration

  def change do
    create table(:users, primary_key: false) do
      add :id, :uuid, primary_key: true, default: fragment("gen_random_uuid()")
      add :email, :string, null: false
      add :password_hash, :string
      add :role, :string, default: "user"
      add :storage_quota_bytes, :bigint, default: 0
      add :storage_used_bytes, :bigint, default: 0
      timestamps(type: :utc_datetime_usec)
    end

    create unique_index(:users, [:email])
  end
end
