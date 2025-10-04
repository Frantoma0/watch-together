# lib/watch_together_web/channels/room_channel.ex

defmodule WatchTogetherWeb.RoomChannel do
  use WatchTogetherWeb, :channel

  # Тази функция се извиква, когато клиент се опита да се присъедини към конкретна стая.
  def join("room:" <> room_id, _payload, socket) do
    # Засега просто позволяваме присъединяването.
    {:ok, "Успешно се присъединихте към стая #{room_id}", socket}
  end

  # Обработва събитие "play", изпратено от хоста
  def handle_in("play", payload, socket) do
    # Просто го излъчваме (broadcast) до всички останали в същата стая.
    broadcast_from!(socket, "play", payload)
    {:noreply, socket}
  end

  # Обработва събитие "pause"
  def handle_in("pause", payload, socket) do
    broadcast_from!(socket, "pause", payload)
    {:noreply, socket}
  end

  # Обработва събитие "seek"
  def handle_in("seek", payload, socket) do
    broadcast_from!(socket, "seek", payload)
    {:noreply, socket}
  end
end
