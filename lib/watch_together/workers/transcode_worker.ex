defmodule WatchTogether.Workers.TranscodeWorker do
  @moduledoc """
  Background worker for transcoding videos to HLS format with multiple quality levels.
  """
  use Oban.Worker, queue: :transcoding, max_attempts: 3

  alias WatchTogether.Repo
  alias WatchTogether.Media.Video
  alias WatchTogether.Media.Transcode
  require Logger

  defp uploads_dir do
    Application.get_env(:watch_together, :uploads_dir, Path.join(["priv", "static", "uploads"]))
  end

  defp videos_dir do
    Path.join([uploads_dir(), "videos"])
  end

  @impl Oban.Worker
  def perform(%Oban.Job{args: %{"video_id" => video_id}}) do
    video = Repo.get!(Video, video_id)
    Logger.info("Starting transcode for video #{video_id}")

    # Update video status to transcoding
    video
    |> Ecto.Changeset.change(%{status: "transcoding"})
    |> Repo.update!()

    # Create transcode record
    {:ok, transcode} =
      %Transcode{}
      |> Transcode.changeset(%{
        video_id: video_id,
        status: "processing",
        logs: "Transcoding started"
      })
      |> Repo.insert()

    # Build video directory structure
    video_dir = Path.join(videos_dir(), to_string(video_id))
    File.mkdir_p!(video_dir)

    # Get original video path
    original_path = Path.join(uploads_dir(), String.trim_leading(video.storage_path, "/uploads/"))

    # Transcode to multiple quality levels
    case transcode_to_hls(original_path, video_dir, video_id) do
      {:ok, manifest_path} ->
        # Update video status to ready
        video
        |> Ecto.Changeset.change(%{
          status: "ready",
          manifest_path: manifest_path
        })
        |> Repo.update!()

        # Update transcode record
        transcode
        |> Transcode.changeset(%{
          status: "completed",
          manifest_path: manifest_path,
          logs: "Transcoding completed successfully"
        })
        |> Repo.update!()

        Logger.info("Transcode completed for video #{video_id}")
        :ok

      {:error, reason} ->
        error_msg = "Transcoding failed: #{inspect(reason)}"
        Logger.error(error_msg)

        # Update video status to failed
        video
        |> Ecto.Changeset.change(%{status: "failed"})
        |> Repo.update!()

        # Update transcode record
        transcode
        |> Transcode.changeset(%{
          status: "failed",
          logs: error_msg
        })
        |> Repo.update!()

        {:error, reason}
    end
  end

  defp transcode_to_hls(input_path, output_dir, video_id) do
    # Create quality directories
    qualities = [
      %{name: "720p", width: 1280, height: 720, bitrate: "2500k", audio_bitrate: "128k"},
      %{name: "1080p", width: 1920, height: 1080, bitrate: "5000k", audio_bitrate: "192k"}
    ]

    # Check if 4K is needed (only if source is 4K)
    qualities =
      if video_is_4k?(input_path) do
        qualities ++
          [%{name: "4k", width: 3840, height: 2160, bitrate: "12000k", audio_bitrate: "256k"}]
      else
        qualities
      end

    # Transcode each quality level
    results =
      Enum.map(qualities, fn quality ->
        quality_dir = Path.join(output_dir, quality.name)
        File.mkdir_p!(quality_dir)
        transcode_quality(input_path, quality_dir, quality)
      end)

    # Check if all succeeded
    if Enum.all?(results, fn {status, _} -> status == :ok end) do
      # Generate master playlist
      master_path = generate_master_playlist(output_dir, qualities, video_id)
      {:ok, master_path}
    else
      failed = Enum.find(results, fn {status, _} -> status == :error end)
      failed
    end
  end

  defp video_is_4k?(input_path) do
    # Use ffprobe to check video resolution
    args = ["-v", "quiet", "-print_format", "json", "-show_streams", input_path]

    case System.cmd("ffprobe", args, stderr_to_stdout: true) do
      {output, 0} ->
        case Jason.decode(output) do
          {:ok, %{"streams" => streams}} ->
            video_stream = Enum.find(streams, fn s -> s["codec_type"] == "video" end)

            case video_stream do
              %{"width" => width} when width >= 3840 -> true
              _ -> false
            end

          _ ->
            false
        end

      _ ->
        false
    end
  end

  defp transcode_quality(input_path, output_dir, quality) do
    playlist_path = Path.join(output_dir, "playlist.m3u8")

    # ffmpeg command for HLS transcoding
    args = [
      "-i",
      input_path,
      "-vf",
      "scale=#{quality.width}:#{quality.height}",
      "-c:v",
      "libx264",
      "-b:v",
      quality.bitrate,
      "-c:a",
      "aac",
      "-b:a",
      quality.audio_bitrate,
      "-f",
      "hls",
      "-hls_time",
      "6",
      "-hls_playlist_type",
      "vod",
      "-hls_segment_filename",
      Path.join(output_dir, "segment%03d.ts"),
      playlist_path
    ]

    Logger.info("Transcoding #{quality.name}: ffmpeg #{Enum.join(args, " ")}")

    case System.cmd("ffmpeg", args, stderr_to_stdout: true) do
      {_output, 0} ->
        {:ok, playlist_path}

      {output, exit_code} ->
        {:error, "ffmpeg failed with exit code #{exit_code}: #{output}"}
    end
  end

  defp generate_master_playlist(output_dir, qualities, video_id) do
    master_path = Path.join(output_dir, "master.m3u8")
    public_path = "/uploads/videos/#{video_id}/master.m3u8"

    # Build master playlist content
    content =
      """
      #EXTM3U
      #EXT-X-VERSION:3
      """ <>
        Enum.map_join(qualities, "\n", fn quality ->
          bandwidth = bandwidth_from_bitrate(quality.bitrate)

          """
          #EXT-X-STREAM-INF:BANDWIDTH=#{bandwidth},RESOLUTION=#{quality.width}x#{quality.height}
          #{quality.name}/playlist.m3u8
          """
        end)

    File.write!(master_path, content)
    public_path
  end

  defp bandwidth_from_bitrate(bitrate) do
    # Convert bitrate like "2500k" to bandwidth in bits per second
    bitrate
    |> String.trim_trailing("k")
    |> String.to_integer()
    |> Kernel.*(1000)
  end
end
