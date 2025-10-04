# lib/watch_together_web/channels/user_socket.ex

defmodule WatchTogetherWeb.UserSocket do
  use Phoenix.Socket

  # Този ред е най-важният! Той казва на Phoenix:
  # "Всички заявки за присъединяване към канал, който започва с "room:",
  # трябва да се обработват от RoomChannel."
  channel "room:*", WatchTogetherWeb.RoomChannel

  @doc """
  Тази функция се извиква, когато frontend-ът се опита да се свърже.
  В бъдеще тук ще добавим автентикация. Засега просто позволяваме на всички да се свържат.
  """
  def connect(_params, socket, _connect_info) do
    # Засега просто връщаме :ok и празен сокет.
    {:ok, socket}
  end

  # Този идентификатор се използва за проследяване на сокета.
  # Засега просто връщаме nil.
  def id(_socket), do: nil
end
