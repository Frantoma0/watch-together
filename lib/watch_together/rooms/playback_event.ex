defmodule WatchTogether.Rooms.PlaybackEvent do
  use Ecto.Schema
  import Ecto.Changeset

  schema "playback_events" do
    field :event_type, :string
    field :event_payload, :map
    field :occurred_at, :utc_datetime_usec
    field :room_id, :id
    field :user_id, :id

    timestamps(type: :utc_datetime_usec)
  end

  @doc false
  def changeset(playback_event, attrs) do
    playback_event
    |> cast(attrs, [:event_type, :event_payload, :occurred_at])
    |> validate_required([:event_type, :occurred_at])
  end
end
