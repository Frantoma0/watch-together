defmodule WatchTogether.Media.Video do
  use Ecto.Schema
  import Ecto.Changeset
  @derive {Jason.Encoder, only: [:id, :title, :status, :storage_path, :manifest_path, :duration_seconds, :inserted_at]}

  alias WatchTogether.Accounts.User
  alias WatchTogether.Media.Subtitle

  @foreign_key_type :binary_id

  schema "videos" do
    # Основни полета
    field :uuid, Ecto.UUID
    field :title, :string
    field :status, :string, default: "uploaded"
    field :visibility, :string, default: "private"

    # Технически метаданни
    field :storage_path, :string
    field :manifest_path, :string
    field :thumbnail_path, :string
    field :mime_type, :string
    field :duration_seconds, :integer
    field :duration_ms, :integer
    field :size_bytes, :integer
    field :width, :integer
    field :height, :integer
    field :fps, :decimal
    field :checksum, :string
    field :etag, :string
    field :metadata, :map, default: %{}

    # Soft-delete поле
    field :deleted_at, :utc_datetime_usec

    # Връзки
    belongs_to :uploader, User, foreign_key: :uploaded_by_id
    has_many :subtitles, Subtitle

    timestamps(type: :utc_datetime_usec)
  end

  def changeset(video, attrs) do
    video
    |> cast(attrs, [
      :title,
      :storage_path,
      :manifest_path,
      :status,
      :visibility,
      :duration_seconds,
      :size_bytes,
      :uploaded_by_id
      # ... и всички други полета, които искате да можете да променяте
    ])
    |> validate_required([:title, :storage_path, :status, :uploaded_by_id])
    |> validate_inclusion(:status, ["uploaded", "transcoding", "ready", "failed"])
    |> validate_inclusion(:visibility, ["private", "public", "unlisted"])
  end
end
