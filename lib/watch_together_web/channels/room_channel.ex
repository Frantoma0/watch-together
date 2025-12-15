# lib/watch_together_web/channels/room_channel.ex

defmodule WatchTogetherWeb.RoomChannel do
  use WatchTogetherWeb, :channel
  alias WatchTogether.Rooms

  # Тази функция се извиква, когато клиент се опита да се присъедини към конкретна стая.
  def join("room:" <> room_id, %{"user_id" => user_id}, socket) do
    # Store room_id and user_id in socket assigns
    socket = socket
      |> assign(:room_id, room_id)
      |> assign(:user_id, user_id)

    # Check if user is the host
    is_host = Rooms.is_host?(room_id, user_id)
    socket = assign(socket, :is_host, is_host)

    # Add user to room members
    Rooms.add_member_to_room(room_id, user_id)

    # Schedule broadcast after join completes
    send(self(), :after_join)

    # Get current member count
    member_count = Rooms.count_room_members(room_id)

    {:ok, %{is_host: is_host, member_count: member_count}, socket}
  end

  # Fallback if no user_id is provided
  def join("room:" <> _room_id, _payload, _socket) do
    {:error, %{reason: "user_id is required"}}
  end

  # Called after join completes to broadcast user_joined event
  def handle_info(:after_join, socket) do
    user_id = socket.assigns[:user_id]
    broadcast!(socket, "user_joined", %{user_id: user_id})
    {:noreply, socket}
  end

  # Обработва събитие "play", изпратено от хоста
  def handle_in("play", payload, socket) do
    if socket.assigns[:is_host] do
      broadcast_from!(socket, "play", payload)
      {:noreply, socket}
    else
      {:reply, {:error, %{reason: "Only the host can control playback"}}, socket}
    end
  end

  # Обработва събитие "pause"
  def handle_in("pause", payload, socket) do
    if socket.assigns[:is_host] do
      broadcast_from!(socket, "pause", payload)
      {:noreply, socket}
    else
      {:reply, {:error, %{reason: "Only the host can control playback"}}, socket}
    end
  end

  # Обработва събитие "seek"
  def handle_in("seek", payload, socket) do
    if socket.assigns[:is_host] do
      broadcast_from!(socket, "seek", payload)
      {:noreply, socket}
    else
      {:reply, {:error, %{reason: "Only the host can control playback"}}, socket}
    end
  end

  # Handle kick event - only host can kick users
  def handle_in("kick_user", %{"user_id" => target_user_id}, socket) do
    if socket.assigns[:is_host] do
      room_id = socket.assigns[:room_id]
      # Remove user from room members
      Rooms.remove_member_from_room(room_id, target_user_id)
      # Broadcast kick event to the specific user
      broadcast!(socket, "user_kicked", %{user_id: target_user_id})
      {:reply, :ok, socket}
    else
      {:reply, {:error, %{reason: "Only the host can kick users"}}, socket}
    end
  end

  # Called when a user disconnects from the channel
  def terminate(_reason, socket) do
    room_id = socket.assigns[:room_id]
    user_id = socket.assigns[:user_id]

    # Remove user from room members
    Rooms.remove_member_from_room(room_id, user_id)

    # Broadcast user left event
    broadcast!(socket, "user_left", %{user_id: user_id})

    :ok
  end
end
