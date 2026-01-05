defmodule WatchTogether.Media do
  @moduledoc """
  The Media context.
  """
  import Ecto.Query, warn: false
  alias WatchTogether.Repo
  alias WatchTogether.Media.Video
  alias WatchTogether.Media.Subtitle
  alias WatchTogether.Workers.TranscodeWorker

  defp uploads_dir do
    Application.get_env(:watch_together, :uploads_dir, Path.join(["priv", "static", "uploads"]))
  end

  defp subtitles_dir do
    Path.join([uploads_dir(), "subtitles"])
  end

  defp thumbnails_dir do
    Path.join([uploads_dir(), "thumbnails"])
  end

  def list_videos do
    Repo.all(Video)
  end

  def get_video!(id) do
    Repo.get!(Video, id)
  end

  @doc """
  Deletes a video and its associated files (video file, thumbnail, manifest, subtitles).
  """
  def delete_video(%Video{} = video) do
    # Delete physical files
    delete_video_files(video)

    # Delete from database
    Repo.delete(video)
  end

  def delete_video(id) when is_binary(id) do
    video = get_video!(id)
    delete_video(video)
  end

  defp delete_video_files(%Video{} = video) do
    base_dir = Application.get_env(:watch_together, :uploads_dir, Path.join(["priv", "static"]))

    # Delete main video file (for local storage)
    if video.storage_type == "local" && video.storage_path do
      video_path = Path.join([base_dir, String.trim_leading(video.storage_path, "/")])
      File.rm(video_path)
    end

    # Delete thumbnail
    if video.thumbnail_path do
      thumbnail_path = Path.join([base_dir, String.trim_leading(video.thumbnail_path, "/")])
      File.rm(thumbnail_path)
    end

    # Delete HLS manifest and segments
    if video.manifest_path do
      manifest_path = Path.join([base_dir, String.trim_leading(video.manifest_path, "/")])
      manifest_dir = Path.dirname(manifest_path)
      File.rm_rf(manifest_dir)
    end

    # Delete subtitles directory
    subtitles_video_dir = Path.join(subtitles_dir(), to_string(video.id))
    File.rm_rf(subtitles_video_dir)

    :ok
  end

  # Improved upload function
  def create_video_with_upload(uploader, %Plug.Upload{} = upload, attrs) do
    ext = Path.extname(upload.filename || "")
    unique_filename = "video_#{System.unique_integer([:positive])}#{ext}"
    upload_dir = uploads_dir()
    save_path = Path.join(upload_dir, unique_filename)
    public_path = "/uploads/#{unique_filename}"

    # Ensure upload directory exists
    case File.mkdir_p(upload_dir) do
      :ok -> :ok
      {:error, reason} -> {:error, "Failed to create upload dir: #{inspect(reason)}"}
    end

    # Determine file size (in bytes). If File.stat fails, return an error.
    size_bytes =
      case File.stat(upload.path) do
        {:ok, %File.Stat{size: size}} -> size
        {:error, reason} ->
          # You can choose to handle this differently; here we abort.
          {:error, {:file_stat_failed, reason}}
      end

    # If we failed to get size, short-circuit with error
    if match?({:error, _}, size_bytes) do
      {:error, elem(size_bytes, 1)}
    else
      with {:ok, metadata} <- extract_video_metadata(upload.path),
           video_attrs =
             attrs
             |> Map.put("storage_path", public_path)
             |> Map.put("size_bytes", size_bytes)
             |> Map.put("mime_type", upload.content_type)
             |> Map.put("uploaded_by_id", uploader.id)
             |> Map.merge(metadata) do
        Ecto.Multi.new()
        |> Ecto.Multi.run(:copy_file, fn _, _ ->
          case File.cp(upload.path, save_path) do
            :ok -> {:ok, nil}
            {:error, reason} -> {:error, "Failed to copy file: #{inspect(reason)}"}
          end
        end)
        |> Ecto.Multi.insert(:video, Video.changeset(%Video{}, video_attrs))
      |> Ecto.Multi.run(:generate_thumbnail, fn _, %{video: video} ->
          # Generate thumbnail from the saved video file
          case generate_thumbnail(save_path, video.id) do
            {:ok, thumbnail_path} ->
              # Update video with thumbnail path
              video
              |> Ecto.Changeset.change(%{thumbnail_path: thumbnail_path})
              |> Repo.update()

            {:error, _reason} ->
              # Thumbnail generation failed, but don't fail the whole transaction
              # Just log it and continue without thumbnail
              IO.puts("Warning: Thumbnail generation failed for video #{video.id}")
              {:ok, video}
          end
        end)
        |> Repo.transaction()
        |> case do
          {:ok, %{generate_thumbnail: video}} -> {:ok, video}
          {:error, :copy_file, error_reason, _} -> {:error, error_reason}
          {:error, :video, changeset, _} -> {:error, changeset}
          {:error, :generate_thumbnail, error_reason, _} -> {:error, error_reason}
        end
      end
    end
  end

  defp extract_video_metadata(file_path) do
    args = ["-v", "quiet", "-print_format", "json", "-show_format", "-show_streams", file_path]

    case System.cmd("ffprobe", args, stderr_to_stdout: true) do
      {output, 0} ->
        with {:ok, data} <- Jason.decode(output),
             %{"format" => format, "streams" => [video_stream | _]} <- data do
          duration_float =
            case format["duration"] do
              nil -> 0.0
              s when is_binary(s) -> String.to_float(s)
              s when is_number(s) -> s
            end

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

  @doc """
  Creates a video entry from a Google Drive share link.
   Downloads the video locally for full sync support, thumbnails, and transcoding.

  """

  def create_video_from_google_drive(uploader, google_drive_url, attrs) do

    alias WatchTogether.Storage.GoogleDriveHelper

 

    with {:ok, file_id} <- GoogleDriveHelper.extract_file_id(google_drive_url),

         {:ok, temp_file_path} <- download_from_google_drive(file_id, attrs["title"]) do

      # Process the downloaded file like a regular upload

      # Create a unique filename

      ext = Path.extname(temp_file_path)

      unique_filename = "gdrive_#{System.unique_integer([:positive])}#{ext}"

      upload_dir = uploads_dir()

      save_path = Path.join(upload_dir, unique_filename)

      public_path = "/uploads/#{unique_filename}"

 

      # Ensure upload directory exists

      File.mkdir_p(upload_dir)

 

      # Get file size

      size_bytes =

        case File.stat(temp_file_path) do

          {:ok, %File.Stat{size: size}} -> size

          {:error, _} -> 0

        end

 

      # Extract metadata and process like regular upload

      with {:ok, metadata} <- extract_video_metadata(temp_file_path),

           video_attrs =

             attrs

             |> Map.put("storage_path", public_path)

             |> Map.put("storage_type", "local")

             |> Map.put("size_bytes", size_bytes)

             |> Map.put("google_drive_file_id", file_id)

             |> Map.put("google_drive_url", GoogleDriveHelper.get_embed_url(file_id))

             |> Map.put("uploaded_by_id", uploader.id)

             |> Map.merge(metadata) do

        Ecto.Multi.new()

        |> Ecto.Multi.run(:copy_file, fn _, _ ->

          case File.cp(temp_file_path, save_path) do

            :ok ->

              File.rm(temp_file_path)

              {:ok, nil}

 

            {:error, reason} ->

              {:error, "Failed to copy file: #{inspect(reason)}"}

          end

        end)

        |> Ecto.Multi.insert(:video, Video.changeset(%Video{}, video_attrs))

        |> Ecto.Multi.run(:generate_thumbnail, fn _, %{video: video} ->

          case generate_thumbnail(save_path, video.id) do

            {:ok, thumbnail_path} ->

              video

              |> Ecto.Changeset.change(%{thumbnail_path: thumbnail_path})

              |> Repo.update()

 

            {:error, _reason} ->

              IO.puts("Warning: Thumbnail generation failed for video #{video.id}")

              {:ok, video}

          end

        end)

        |> Repo.transaction()

        |> case do

          {:ok, %{generate_thumbnail: video}} -> {:ok, video}

          {:error, :copy_file, error_reason, _} -> {:error, error_reason}

          {:error, :video, changeset, _} -> {:error, changeset}

          {:error, :generate_thumbnail, error_reason, _} -> {:error, error_reason}

        end

      end

    else

      {:error, reason} -> {:error, reason}

    end

  end
  @doc """
  Downloads a video file from Google Drive to a temporary location.
  Returns {:ok, temp_file_path} or {:error, reason}.
  """
  defp download_from_google_drive(file_id, title) do
    # Construct Google Drive direct download URL
    download_url = "https://drive.google.com/uc?export=download&id=#{file_id}"
    # Create temp file path
    temp_dir = System.tmp_dir!()
    safe_title = String.replace(title || "video", ~r/[^a-zA-Z0-9_-]/, "_")

    temp_filename = "gdrive_download_#{safe_title}_#{System.unique_integer([:positive])}.mp4"
    temp_file_path = Path.join(temp_dir, temp_filename)

    # Download using wget or curl
    case System.cmd("curl", ["-L", "-o", temp_file_path, download_url], stderr_to_stdout: true) do
      {_output, 0} ->
        {:ok, temp_file_path}

      {output, _} ->
        {:error, "Failed to download from Google Drive: #{output}"}
    end
  rescue
    e -> {:error, "Download failed: #{inspect(e)}"}
  end

  # ===================================
  # SUBTITLE FUNCTIONS
  # ===================================

  @doc """
  Returns the list of subtitles for a given video.
  """
  def list_subtitles_for_video(video_id) do
    Subtitle
    |> where([s], s.video_id == ^video_id)
    |> Repo.all()
  end

  @doc """
  Creates a subtitle with file upload.
  Automatically converts non-VTT formats (.srt, .ass, .ssa, .sub) to .vtt using FFmpeg.
  """
  def create_subtitle_with_upload(video_id, %Plug.Upload{} = upload, language, label) do
    # Verify video exists
    case Repo.get(Video, video_id) do
      nil ->
        {:error, "Video not found"}

      _video ->
        # Get the original file extension
        original_ext = Path.extname(upload.filename) |> String.downcase()

        # Determine if conversion is needed
        needs_conversion = original_ext != ".vtt"

        # Create unique filename (always .vtt)
        unique_filename = "subtitle_#{System.unique_integer([:positive])}.vtt"

        # Create directory structure: subtitles/<video_id>/
        video_subtitles_dir = Path.join(subtitles_dir(), to_string(video_id))
        final_save_path = Path.join(video_subtitles_dir, unique_filename)
        public_path = "/uploads/subtitles/#{video_id}/#{unique_filename}"

        # Ensure directory exists
        case File.mkdir_p(video_subtitles_dir) do
          :ok -> :ok
          {:error, reason} -> {:error, "Failed to create subtitles dir: #{inspect(reason)}"}
        end

        # Convert subtitle if needed
        with :ok <- (if needs_conversion do
                       convert_subtitle_to_vtt(upload.path, final_save_path)
                     else
                       :ok
                     end) do
          # Get file size
          size_bytes =
            case File.stat(if needs_conversion, do: final_save_path, else: upload.path) do
              {:ok, %File.Stat{size: size}} -> size
              {:error, _} -> 0
            end

          subtitle_attrs = %{
            "video_id" => video_id,
            "language" => language,
            "label" => label,
            "storage_path" => public_path,
            "size_bytes" => size_bytes
          }

          # Copy file and create DB record
          Ecto.Multi.new()
          |> Ecto.Multi.run(:copy_file, fn _, _ ->
            # Skip copy if already converted (already at final_save_path)
            if needs_conversion do
              {:ok, nil}
            else
              case File.cp(upload.path, final_save_path) do
                :ok -> {:ok, nil}
                {:error, reason} -> {:error, "Failed to copy file: #{inspect(reason)}"}
              end
            end
          end)
          |> Ecto.Multi.insert(:subtitle, Subtitle.changeset(%Subtitle{}, subtitle_attrs))
          |> Repo.transaction()
          |> case do
            {:ok, %{subtitle: subtitle}} -> {:ok, subtitle}
            {:error, :copy_file, error_reason, _} -> {:error, error_reason}
            {:error, :subtitle, changeset, _} -> {:error, changeset}
          end
        else
          {:error, reason} -> {:error, "Subtitle conversion failed: #{reason}"}
        end
    end
  end

  # Converts various subtitle formats (.srt, .ass, .ssa, .sub) to .vtt using FFmpeg.
  defp convert_subtitle_to_vtt(input_path, output_path) do
    # Use FFmpeg to convert subtitle
    args = [
      "-i", input_path,
      "-f", "webvtt",
      "-y",  # Overwrite output file if exists
      output_path
    ]

    case System.cmd("ffmpeg", args, stderr_to_stdout: true) do
      {_output, 0} ->
        :ok
      {output, _exit_code} ->
        {:error, "FFmpeg conversion failed: #{output}"}
    end
  rescue
    e in ErlangError ->
      {:error, "FFmpeg not found. Please install FFmpeg: #{inspect(e)}"}
  end

   @doc """
  Generates a thumbnail from a video file at the 2-second mark.
  Returns {:ok, thumbnail_public_path} or {:error, reason}.
  """
  def generate_thumbnail(video_path, video_id) do
    # Create unique filename for thumbnail
    unique_filename = "thumb_#{System.unique_integer([:positive])}.jpg"
    thumbnail_dir = thumbnails_dir()
    thumbnail_path = Path.join(thumbnail_dir, unique_filename)
    public_path = "/uploads/thumbnails/#{unique_filename}"

    # Ensure thumbnail directory exists
    case File.mkdir_p(thumbnail_dir) do
      :ok -> :ok
      {:error, reason} -> {:error, "Failed to create thumbnails dir: #{inspect(reason)}"}
    end

    # Use FFmpeg to extract frame at 2 seconds (or 10% of video duration)
    # -ss 2: seek to 2 seconds
    # -i: input file
    # -vframes 1: extract 1 frame
    # -q:v 2: high quality (1-31, lower is better)
    # -vf scale=320:-1: scale to 320px width, maintain aspect ratio
    args = [
      "-ss", "2",
      "-i", video_path,
      "-vframes", "1",
      "-q:v", "2",
      "-vf", "scale=320:-1",
      "-y",  # Overwrite output file if exists
      thumbnail_path
    ]

    case System.cmd("ffmpeg", args, stderr_to_stdout: true) do
      {_output, 0} ->
        {:ok, public_path}
      {output, _exit_code} ->
        {:error, "FFmpeg thumbnail generation failed: #{output}"}
    end
  rescue
    e in ErlangError ->
      {:error, "FFmpeg not found. Please install FFmpeg: #{inspect(e)}"}
  end

  # ===================================
  # TRANSCODE FUNCTIONS
  # ===================================

  @doc """
  Queues a background transcode job for a video.
  """
  def queue_transcode(video_id) do
    %{video_id: video_id}
    |> TranscodeWorker.new()
    |> Oban.insert()
  end
end
