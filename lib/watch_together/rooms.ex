# lib/watch_together/rooms.ex

defmodule WatchTogether.Rooms do
  alias WatchTogether.Repo
  alias WatchTogether.Rooms.Room
  alias WatchTogether.Rooms.RoomMember
  alias WatchTogether.Accounts.User
  import Ecto.Query

  @doc """
  Създава нова стая, като директно свързва потребителя и видеото.
  """
  def create_room(host_user, video) do
    %Room{}
    # Ecto.Changeset.change() създава празен changeset, без валидации.
    |> Ecto.Changeset.change()
    # Директно "закачаме" целите обекти host_user и video.
    # Ecto е достатъчно умен, за да вземе техните ID-та и да ги сложи
    # в `host_user_id` и `video_id` полетата при записа в базата данни.
    |> Ecto.Changeset.put_assoc(:host_user, host_user)
    |> Ecto.Changeset.put_assoc(:video, video)
    # Изпълняваме записа в базата данни.
    |> Repo.insert()
  end
  def get_room_with_video!(id) do
    Repo.get!(Room, id)
    |> Repo.preload([:video, :host_user])
  end

  @doc """
  Checks if a user is the host of a room.
  """
  def is_host?(room_id, user_id) do
    case Repo.get(Room, room_id) do
      nil -> false
      room -> room.host_user_id == user_id
    end
  end

  @doc """
  Gets a room by ID.
  """
  def get_room(room_id) do
    Repo.get(Room, room_id)
  end

  @doc """
  Adds a user to a room as a participant.
  """
  def add_member_to_room(room_id, user_id) do
    # Check if user is already a member
    existing = Repo.get_by(RoomMember, room_id: room_id, user_id: user_id)

    if existing do
      {:ok, existing}
    else
      %RoomMember{}
      |> RoomMember.changeset(%{
        room_id: room_id,
        user_id: user_id,
        role: "participant",
        joined_at: DateTime.utc_now()
      })
      |> Repo.insert()
    end
  end

  @doc """
  Removes a user from a room.
  """
  def remove_member_from_room(room_id, user_id) do
    case Repo.get_by(RoomMember, room_id: room_id, user_id: user_id) do
      nil -> {:error, :not_found}
      member -> Repo.delete(member)
    end
  end

  @doc """
  Lists all members of a room with their user data.
  """
  def list_room_members(room_id) do
    RoomMember
    |> where([m], m.room_id == ^room_id)
    |> preload(:user)
    |> Repo.all()
  end

  @doc """
  Gets count of members in a room.
  """
  def count_room_members(room_id) do
    RoomMember
    |> where([m], m.room_id == ^room_id)
    |> Repo.aggregate(:count, :id)
  end
end
