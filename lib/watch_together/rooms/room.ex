defmodule WatchTogether.Rooms.Room do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "rooms" do
    field :is_live, :boolean, default: false
    field :mode, :string
    field :metadata, :map
    field :video_id, :id
    field :host_user_id, :id

    timestamps(type: :utc_datetime_usec)
  end

  @doc false
  def changeset(room, attrs) do
    room
    |> cast(attrs, [:is_live, :mode, :metadata])
    |> validate_required([:is_live, :mode])
  end
end
