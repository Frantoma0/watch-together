defmodule WatchTogether.Accounts.User do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "users" do
    field :email, :string
    field :password_hash, :string
    field :role, :string, default: "user"
    field :storage_quota_bytes, :integer, default: 0
    field :storage_used_bytes, :integer, default: 0

    has_many :videos, WatchTogether.Media.Video, foreign_key: :uploaded_by_id

    # Един потребител може да бъде член на много стаи.
    has_many :room_memberships, WatchTogether.Rooms.RoomMember

    # Един потребител може да бъде хост на много стаи.
    has_many :hosted_rooms, WatchTogether.Rooms.Room, foreign_key: :host_user_id


    timestamps(type: :utc_datetime_usec)
  end

  @doc false
  def changeset(user, attrs) do
    user
    |> cast(attrs, [:email, :password_hash, :role, :storage_quota_bytes, :storage_used_bytes])
    |> validate_required([:email, :password_hash, :role, :storage_quota_bytes, :storage_used_bytes])
  end
end
