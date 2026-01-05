defmodule WatchTogetherWeb.RoomController do
  use WatchTogetherWeb, :controller

  # Създаваме прякори за по-чист код
  alias WatchTogether.Rooms
  alias WatchTogether.Media
  alias WatchTogether.Accounts

  # Тази клауза ще се изпълни, когато имаме `video_id` в параметрите
  def create(conn, %{"video_id" => video_id}) do
    # Use the authenticated user from conn.assigns.current_user
    host_user = conn.assigns.current_user
    video = Media.get_video!(video_id)

    # Извикваме контекста, който току-що създаде
    case Rooms.create_room(host_user, video) do
      {:ok, room} ->
        conn
        |> put_status(:created)
        # Връщаме ID-то на новата стая и host_user_id
        |> json(%{data: %{room_id: room.id, host_user_id: room.host_user_id}})
      {:error, changeset} ->
        conn
        |> put_status(:unprocessable_entity)
        |> json(%{errors: changeset})
    end
  end
  def show(conn, %{"id" => room_id}) do
    # Трябва да създадем Rooms.get_room_with_video!/1
    case Rooms.get_room_with_video!(room_id) do
      nil ->
        conn |> put_status(:not_found) |> json(%{error: "Room not found"})
      room ->
        json(conn, %{data: room})
    end
  end

  @doc """
  GET /api/rooms/:room_id/members
  Returns the list of members in a room.
  """
  def list_members(conn, %{"room_id" => room_id}) do
    members = Rooms.list_room_members(room_id)

    # Transform members to include only necessary user data
    members_data = Enum.map(members, fn member ->
      %{
        user_id: member.user_id,
        email: member.user.email,
        role: member.role,
        joined_at: member.joined_at
      }
    end)

    json(conn, %{data: members_data})
  end

  @doc """
  DELETE /api/rooms/:room_id/members/:user_id
  Kicks a user from a room (only host can do this).
  """
  def kick_member(conn, %{"room_id" => room_id, "user_id" => user_id}) do
    current_user = conn.assigns.current_user

    # Check if current user is the host
    if Rooms.is_host?(room_id, current_user.id) do
      case Rooms.remove_member_from_room(room_id, user_id) do
        {:ok, _member} ->
          json(conn, %{message: "User kicked successfully"})
        {:error, :not_found} ->
          conn
          |> put_status(:not_found)
          |> json(%{error: "User is not a member of this room"})
      end
    else
      conn
      |> put_status(:forbidden)
      |> json(%{error: "Only the host can kick users"})
    end
  end
end
