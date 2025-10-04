defmodule WatchTogether.Accounts.User do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "users" do
    field :email, :string
    field :password_hash, :string
    field :role, :string
    field :storage_quota_bytes, :integer
    field :storage_used_bytes, :integer

    timestamps(type: :utc_datetime_usec)
  end

  @doc false
  def changeset(user, attrs) do
    user
    |> cast(attrs, [:email, :password_hash, :role, :storage_quota_bytes, :storage_used_bytes])
    |> validate_required([:email, :password_hash, :role, :storage_quota_bytes, :storage_used_bytes])
  end
end
