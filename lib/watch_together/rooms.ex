# lib/watch_together/rooms.ex

defmodule WatchTogether.Rooms do
  alias WatchTogether.Repo
  alias WatchTogether.Rooms.Room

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
end
