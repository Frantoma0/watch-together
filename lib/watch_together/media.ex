defmodule WatchTogether.Media do
  @moduledoc """
  The Media context.
  """
  import Ecto.Query, warn: false
  alias WatchTogether.Repo
  alias WatchTogether.Media.Video

  @upload_dir Path.join(["priv", "static", "uploads"])

  def list_videos do
    Repo.all(Video)
  end

  # НОВАТА, ПОДОБРЕНА ФУНКЦИЯ ЗА КАЧВАНЕ
  def create_video_with_upload(uploader, upload, attrs) do
    ext = Path.extname(upload.filename)
    unique_filename = "video_#{System.unique_integer([:positive])}#{ext}"
    save_path = Path.join(@upload_dir, unique_filename)
    public_path = "/uploads/#{unique_filename}"

    with {:ok, metadata} <- extract_video_metadata(upload.path),
         video_attrs =
           attrs
           |> Map.put("storage_path", public_path)
           |> Map.put("size_bytes", upload.size)
           |> Map.put("mime_type", upload.content_type)
           |> Map.put("uploaded_by_id", uploader.id)
           |> Map.merge(metadata) do
      Ecto.Multi.new()
      |> Ecto.Multi.run(:copy_file, fn _, _ ->
        case File.cp(upload.path, save_path) do
          :ok -> {:ok, nil}
          {:error, reason} -> {:error, "Failed to copy file: #{reason}"}
        end
      end)
      |> Ecto.Multi.insert(:video, Video.changeset(%Video{}, video_attrs))
      |> Repo.transaction()
      |> case do
        {:ok, %{video: video}} -> {:ok, video}
        {:error, :copy_file, error_reason, _} -> {:error, error_reason}
        {:error, :video, changeset, _} -> {:error, changeset}
      end
    end
  end

  defp extract_video_metadata(file_path) do
    args = ["-v", "quiet", "-print_format", "json", "-show_format", "-show_streams", file_path]
    case System.cmd("ffprobe", args, stderr_to_stdout: true) do
      {output, 0} ->
        with {:ok, data} <- Jason.decode(output),
             %{"format" => format, "streams" => [video_stream | _]} <- data do
          duration_float = String.to_float(format["duration"] || "0.0")
          metadata = %{
            "duration_seconds" => round(duration_float),
            "duration_ms" => round(duration_float * 1000),
            "width" => video_stream["width"],
            "height" => video_stream["height"],
            "metadata" => data
          }
          {:ok, metadata}
        else
          _ -> {:error, "Failed to parse ffprobe output"}
        end
      {output, _} ->
        {:error, "ffprobe command failed: #{output}"}
    end
  end
end
