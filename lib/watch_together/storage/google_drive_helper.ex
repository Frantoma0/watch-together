defmodule WatchTogether.Storage.GoogleDriveHelper do
  @moduledoc """
  Simple helper for working with Google Drive share links.
  No API keys or authentication required!
  """

  @doc """
  Extracts Google Drive file ID from various share link formats.

  ## Examples

      iex> extract_file_id("https://drive.google.com/file/d/1ABC123/view")
      {:ok, "1ABC123"}

      iex> extract_file_id("https://drive.google.com/open?id=1ABC123")
      {:ok, "1ABC123"}
  """
  def extract_file_id(url) when is_binary(url) do
    cond do
      # Format: https://drive.google.com/file/d/FILE_ID/view
      String.contains?(url, "/file/d/") ->
        case Regex.run(~r{/file/d/([a-zA-Z0-9_-]+)}, url) do
          [_, file_id] -> {:ok, file_id}
          _ -> {:error, "Could not extract file ID"}
        end

      # Format: https://drive.google.com/open?id=FILE_ID
      String.contains?(url, "open?id=") ->
        case Regex.run(~r{open\?id=([a-zA-Z0-9_-]+)}, url) do
          [_, file_id] -> {:ok, file_id}
          _ -> {:error, "Could not extract file ID"}
        end

      # Format: https://drive.google.com/uc?id=FILE_ID
      String.contains?(url, "uc?id=") ->
        case Regex.run(~r{uc\?id=([a-zA-Z0-9_-]+)}, url) do
          [_, file_id] -> {:ok, file_id}
          _ -> {:error, "Could not extract file ID"}
        end

      # Direct file ID
      String.match?(url, ~r{^[a-zA-Z0-9_-]+$}) ->
        {:ok, url}

      true ->
        {:error, "Unrecognized Google Drive link format"}
    end
  end

  @doc """
  Generates a streaming URL for Google Drive video.
  This URL can be used directly in HTML5 video player.
  """
  def get_streaming_url(file_id) do
    "https://drive.google.com/uc?export=download&id=#{file_id}"
  end

  @doc """
  Generates an embed URL for Google Drive video (with player controls).
  """
  def get_embed_url(file_id) do
    "https://drive.google.com/file/d/#{file_id}/preview"
  end

  @doc """
  Validates if a Google Drive link is accessible.
  Returns true if the file appears to be publicly accessible.
  """
  def validate_link(file_id) do
    url = "https://drive.google.com/uc?export=download&id=#{file_id}"

    case Req.head(url, redirect: true) do
      {:ok, %{status: code}} when code in 200..299 -> {:ok, :accessible}
      {:ok, %{status: 403}} -> {:error, "File is not publicly accessible. Please set sharing to 'Anyone with the link'"}
      {:ok, %{status: 404}} -> {:error, "File not found. Check if the link is correct"}
      {:error, reason} -> {:error, "Could not validate link: #{inspect(reason)}"}
    end
  end
end
