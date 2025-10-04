defmodule WatchTogether.Rooms.Room do
  use Ecto.Schema
  import Ecto.Changeset
  @derive {Jason.Encoder,
  only: [
    :id,
    :is_live,
    :mode,
    :metadata,
    :video_id,
    :host_user_id,
    :inserted_at,
    :updated_at,
    :video
    ]
  }
  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id # Всички връзки по подразбиране са UUID

  schema "rooms" do
    # Полета на самата таблица
    field :is_live, :boolean, default: false
    field :mode, :string, default: "host-driven"
    field :metadata, :map, default: %{}

    # Асоциации (Връзки към други таблици)
    # ИЗКЛЮЧЕНИЕТО: Тази връзка е към `bigint` ID
    belongs_to :video, WatchTogether.Media.Video, type: :id

    # Тази връзка следва правилото по подразбиране (`:binary_id`)
    belongs_to :host_user, WatchTogether.Accounts.User

    has_many :members, WatchTogether.Rooms.RoomMember

    timestamps(type: :utc_datetime_usec)
  end

  # Changeset функцията остава същата, както я дефинирахме преди
  def creation_changeset(room, attrs) do
    room
    |> cast(attrs, [:mode])
    |> validate_required([:video_id, :host_user_id])
    |> assoc_constraint(:video)
    |> assoc_constraint(:host_user)
  end
end
