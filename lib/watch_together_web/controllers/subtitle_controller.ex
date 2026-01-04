defmodule WatchTogetherWeb.SubtitleController do
  use WatchTogetherWeb, :controller

  alias WatchTogether.Media

  # GET /api/videos/:video_id/subtitles
  # Returns all subtitles for a given video
  def index(conn, %{"video_id" => video_id}) do
    subtitles = Media.list_subtitles_for_video(video_id)
    json(conn, %{data: subtitles})
  end

  # POST /api/videos/:video_id/subtitles
  # Upload a subtitle file for a video
  # Supports: .vtt, .srt, .ass, .ssa, .sub (automatically converted to .vtt)
  def create(conn, %{
        "video_id" => video_id,
        "language" => language,
        "label" => label,
        "file" => %Plug.Upload{} = file
      }) do
    # Validate subtitle file format
    ext = Path.extname(file.filename) |> String.downcase()
    supported_formats = [".vtt", ".srt", ".ass", ".ssa", ".sub"]

    if ext not in supported_formats do
      conn
      |> put_status(:bad_request)
      |> json(%{error: "Unsupported subtitle format. Supported: #{Enum.join(supported_formats, ", ")}"})
    else
      case Media.create_subtitle_with_upload(video_id, file, language, label) do
        {:ok, subtitle} ->
          conn
          |> put_status(:created)
          |> json(%{data: subtitle})

        {:error, %Ecto.Changeset{} = changeset} ->
          conn
          |> put_status(:unprocessable_entity)
          |> json(%{errors: changeset})

        {:error, error_message} when is_binary(error_message) ->
          conn
          |> put_status(:bad_request)
          |> json(%{error: error_message})
      end
    end
  end

  # Handle missing parameters
  def create(conn, _params) do
    conn
    |> put_status(:bad_request)
    |> json(%{error: "Missing required parameters: language, label, and file"})
  end
end
