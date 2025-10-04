defmodule WatchTogether.Rooms.Room do
  use Ecto.Schema
  import Ecto.Changeset

  # Тези два реда са перфектни, оставяме ги.
  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "rooms" do
    field :is_live, :boolean, default: false
    field :mode, :string, default: "host-driven" # <-- ДОБАВЕНО: default стойност
    field :metadata, :map, default: %{}

    # ПРОМЯНА: Използваме асоциации вместо ръчни полета.
    # Ecto автоматично ще създаде поле `video_id` от тип `bigint`.
    belongs_to :video, WatchTogether.Media.Video

    # Ecto автоматично ще създаде поле `host_user_id` от тип `binary_id` (uuid).
    belongs_to :host_user, WatchTogether.Accounts.User

    # Това ни дава достъп до всички членове на стаята.
    has_many :members, WatchTogether.Rooms.RoomMember

    timestamps() # Променихме типа обратно, за да съвпада с DB.
  end

  @doc """
  Промени, които се прилагат при създаване на нова стая.
  """
  def creation_changeset(room, attrs) do
    room
    |> cast(attrs, [:mode]) # Позволяваме `mode` да се задава при създаване
    |> validate_required([:video_id, :host_user_id]) # <-- ВАЖНО: Валидираме, че имаме видео и хост
    |> assoc_constraint(:video) # Проверява дали video_id съществува в 'videos' таблицата
    |> assoc_constraint(:host_user) # Проверява дали host_user_id съществува в 'users' таблицата
  end
end
