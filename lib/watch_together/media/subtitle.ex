defmodule WatchTogether.Media.Subtitle do
  use Ecto.Schema
  import Ecto.Changeset

  @derive {Jason.Encoder, only: [:id, :language, :label, :storage_path, :size_bytes, :video_id, :inserted_at]}
  @primary_key {:id, :binary_id, autogenerate: true}

  schema "subtitles" do
    field :language, :string
    field :label, :string
    field :storage_path, :string
    field :size_bytes, :integer
    field :video_id, :id

    timestamps(type: :utc_datetime_usec)
  end

  @doc false
  def changeset(subtitle, attrs) do
    subtitle
    |> cast(attrs, [:language, :label, :storage_path, :size_bytes, :video_id])
    |> validate_required([:language, :label, :storage_path, :size_bytes, :video_id])
  end
end
