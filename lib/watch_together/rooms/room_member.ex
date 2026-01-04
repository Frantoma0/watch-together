defmodule WatchTogether.Rooms.RoomMember do
  use Ecto.Schema
  import Ecto.Changeset # <-- ДОБАВЕНО: import Ecto.Changeset

  alias WatchTogether.Rooms.Room
  alias WatchTogether.Accounts.User

  # Тази схема има `id` от тип bigint, така че НЕ слагаме @primary_key.
  # Базата данни ще се грижи за генерирането на ID.

  @foreign_key_type :binary_id
  schema "room_members" do
    field :role, :string, default: "participant" # <-- ДОБАВЕНО: default стойност

    # ПРОМЯНА: Базата данни има `joined_at` от тип `timestamptz`,
    # което в Ecto се превежда като :utc_datetime.
    field :joined_at, :utc_datetime

    # Асоциациите са дефинирани правилно, браво!
    belongs_to :room, Room
    belongs_to :user, User

    # timestamps() # Правилно си забелязал, че ги няма в DB, затова ги няма и тук.
  end

  # ДОБАВЕНО: Changeset функция, която ще ни трябва по-късно
  def changeset(room_member, attrs) do
    room_member
    |> cast(attrs, [:user_id, :room_id, :role, :joined_at])
    |> validate_required([:user_id, :room_id])
    |> assoc_constraint(:user)
    |> assoc_constraint(:room)
  end
end
