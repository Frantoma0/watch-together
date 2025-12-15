defmodule WatchTogether.Accounts.User do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "users" do
    field :email, :string
    field :password, :string, virtual: true
    field :password_hash, :string
    field :role, :string, default: "user"
    field :storage_quota_bytes, :integer, default: 5_000_000_000  # 5GB default
    field :storage_used_bytes, :integer, default: 0

    has_many :videos, WatchTogether.Media.Video, foreign_key: :uploaded_by_id
    has_many :room_memberships, WatchTogether.Rooms.RoomMember
    has_many :hosted_rooms, WatchTogether.Rooms.Room, foreign_key: :host_user_id

    timestamps(type: :utc_datetime_usec)
  end

  @doc """
  Changeset for user registration with password hashing.
  """
  def registration_changeset(user, attrs) do
    user
    |> cast(attrs, [:email, :password])
    |> validate_required([:email, :password])
    |> validate_email()
    |> validate_password()
    |> hash_password()
  end

  @doc """
  Changeset for updating user data (without password).
  """
  def changeset(user, attrs) do
    user
    |> cast(attrs, [:email, :role, :storage_quota_bytes, :storage_used_bytes])
    |> validate_email()
  end

  defp validate_email(changeset) do
    changeset
    |> validate_required([:email])
    |> validate_format(:email, ~r/^[^\s]+@[^\s]+\.[^\s]+$/, message: "must be a valid email")
    |> validate_length(:email, max: 160)
    |> unsafe_validate_unique(:email, WatchTogether.Repo)
    |> unique_constraint(:email)
  end

  defp validate_password(changeset) do
    changeset
    |> validate_required([:password])
    |> validate_length(:password, min: 6, max: 80)
  end

  defp hash_password(changeset) do
    case changeset do
      %Ecto.Changeset{valid?: true, changes: %{password: password}} ->
        put_change(changeset, :password_hash, Pbkdf2.hash_pwd_salt(password))

      _ ->
        changeset
    end
  end
end
