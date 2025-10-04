defmodule WatchTogether.Media.Transcode do
  use Ecto.Schema
  import Ecto.Changeset

  schema "transcodes" do
    field :preset, :string
    field :status, :string
    field :manifest_path, :string
    field :logs, :map
    field :attempts, :integer
    field :video_id, :id

    timestamps(type: :utc_datetime_usec)
  end

  @doc false
  def changeset(transcode, attrs) do
    transcode
    |> cast(attrs, [:preset, :status, :manifest_path, :logs, :attempts])
    |> validate_required([:preset, :status, :manifest_path, :attempts])
  end
end
