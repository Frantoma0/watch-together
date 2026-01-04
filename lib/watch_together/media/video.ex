defmodule WatchTogether.Media.Video do
  use Ecto.Schema
  import Ecto.Changeset
  @derive {Jason.Encoder, only: [:id, :title, :status, :storage_type, :storage_path, :manifest_path, :thumbnail_path, :google_drive_file_id, :google_drive_url, :duration_seconds, :inserted_at]}

  alias WatchTogether.Accounts.User
  alias WatchTogether.Media.Subtitle

  @foreign_key_type :binary_id

  schema "videos" do
    # Основни полета
    field :uuid, Ecto.UUID
    field :title, :string
    field :status, :string, default: "uploaded"
    field :visibility, :string, default: "private"

    # Storage type and Google Drive support
    field :storage_type, :string, default: "local"
    field :google_drive_file_id, :string
    field :google_drive_url, :string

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
      :storage_type,
      :storage_path,
      :manifest_path,
      :google_drive_file_id,
      :google_drive_url,
      :status,
      :visibility,
      :duration_seconds,
      :size_bytes,
      :uploaded_by_id
    ])
    |> validate_required([:title, :status, :uploaded_by_id])
    |> validate_inclusion(:status, ["uploaded", "transcoding", "ready", "failed"])
    |> validate_inclusion(:visibility, ["private", "public", "unlisted"])
    |> validate_inclusion(:storage_type, ["local", "google_drive"])
    |> validate_storage_requirements()
  end

  def google_drive_changeset(video, attrs) do
    video
    |> cast(attrs, [
      :title,
      :storage_type,
      :google_drive_file_id,
      :google_drive_url,
      :status,
      :visibility,
      :uploaded_by_id
    ])
    |> put_change(:storage_type, "google_drive")
    |> put_change(:status, "ready")
    |> validate_required([:title, :google_drive_file_id, :google_drive_url, :uploaded_by_id])
  end

  defp validate_storage_requirements(changeset) do
    storage_type = get_field(changeset, :storage_type)

    case storage_type do
      "local" ->
        validate_required(changeset, [:storage_path])

      "google_drive" ->
        validate_required(changeset, [:google_drive_file_id, :google_drive_url])

      _ ->
        changeset
    end
  end
end
