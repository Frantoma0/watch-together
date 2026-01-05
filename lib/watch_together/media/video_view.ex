defmodule WatchTogether.Media.VideoView do
  use Ecto.Schema
  import Ecto.Changeset

  alias WatchTogether.Media.Video
  alias WatchTogether.Accounts.User

  # Казваме на Ecto, че ако има външен ключ към UUID,
  # той трябва да се третира като :binary_id.
  # Нужно е заради връзката към `users`.
  @foreign_key_type :binary_id

  # Тази таблица има стандартен bigint primary key,
  # затова НЕ слагаме @primary_key тук.

  schema "video_views" do
    field :session_id, Ecto.UUID
    field :started_at, :utc_datetime_usec
    field :ended_at, :utc_datetime_usec
    field :watch_seconds, :integer
    field :user_agent, :string
    field :ip, :string # Ecto няма :inet тип, :string е подходящ

    # Връзки към другите таблици
    belongs_to :video, Video
    belongs_to :user, User

    timestamps(type: :utc_datetime_usec)
  end

  @doc false
  def changeset(video_view, attrs) do
    video_view
    |> cast(attrs, [:session_id, :started_at, :ended_at, :watch_seconds, :user_agent, :ip, :video_id, :user_id])
    |> validate_required([:video_id, :started_at])
    # Асоциациите също трябва да се валидират
    |> assoc_constraint(:video)
    |> assoc_constraint(:user)
  end
end
