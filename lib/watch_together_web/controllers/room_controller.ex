defmodule WatchTogetherWeb.RoomController do
  use WatchTogetherWeb, :controller

  # Създаваме прякори за по-чист код
  alias WatchTogether.Rooms
  alias WatchTogether.Media
  alias WatchTogether.Accounts

  # Тази клауза ще се изпълни, когато имаме `video_id` в параметрите
  def create(conn, %{"video_id" => video_id}) do
    # В бъдеще (v1.1) ще взимаме потребителя от `conn`, засега го намираме ръчно.
    # ВАЖНО: Увери се, че имаш такъв потребител в `priv/repo/seeds.exs`
    # и си изпълнил `docker-compose exec app mix run priv/repo/seeds.exs`
    host_user = Accounts.get_user_by_email!("test@example.com")
    video = Media.get_video!(video_id)

    # Извикваме контекста, който току-що създаде
    case Rooms.create_room(host_user, video) do
      {:ok, room} ->
        conn
        |> put_status(:created)
        # Връщаме ID-то на новата стая, за да може frontend-ът да се свърже с нея
        |> json(%{data: %{room_id: room.id}})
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
end
