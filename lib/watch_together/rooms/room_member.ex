defmodule WatchTogether.Rooms.RoomMember do
  use Ecto.Schema

  alias WatchTogether.Rooms.Room
  alias WatchTogether.Accounts.User

  @foreign_key_type :binary_id
  schema "room_members" do
    field :role, :string
    field :joined_at, :utc_datetime_usec

    belongs_to :room, Room
    belongs_to :user, User

    # timestamps() # Миграцията не ги създаде, така че ги нямаме тук
  end
end
