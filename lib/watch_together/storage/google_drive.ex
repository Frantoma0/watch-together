defmodule WatchTogether.Storage.GoogleDrive do
  @moduledoc """
  Handles Google Drive storage operations for videos and subtitles.
  """
  alias GoogleApi.Drive.V3.Api
  alias GoogleApi.Drive.V3.Model
  require Logger

  @folder_name "WatchTogether Videos"

  @doc """
  Uploads a file to Google Drive and returns the file ID and streaming URL.
  """
  def upload_file(file_path, filename, mime_type \\ "video/mp4") do
    with {:ok, conn} <- get_connection(),
         {:ok, folder_id} <- ensure_folder(conn),
         {:ok, file} <- upload_to_drive(conn, folder_id, file_path, filename, mime_type) do
      streaming_url = "https://drive.google.com/file/d/#{file.id}/preview"
      direct_url = "https://drive.google.com/uc?id=#{file.id}&export=download"

      {:ok, %{
        id: file.id,
        name: file.name,
        streaming_url: streaming_url,
        direct_url: direct_url,
        size: file.size
      }}
    else
      {:error, reason} -> {:error, reason}
    end
  end

  @doc """
  Deletes a file from Google Drive.
  """
  def delete_file(file_id) do
    with {:ok, conn} <- get_connection(),
         {:ok, _} <- Api.Files.drive_files_delete(conn, file_id) do
      {:ok, :deleted}
    else
      {:error, reason} -> {:error, reason}
    end
  end

  @doc """
  Gets a streamable URL for a file.
  """
  def get_streaming_url(file_id) do
    "https://drive.google.com/file/d/#{file_id}/preview"
  end

  # Private functions

  defp get_connection do
    # Get credentials from application config
    credentials = Application.get_env(:watch_together, :google_drive_credentials)

    if credentials do
      token = Goth.Token.fetch!()
      conn = GoogleApi.Drive.V3.Connection.new(token.token)
      {:ok, conn}
    else
      {:error, "Google Drive credentials not configured"}
    end
  rescue
    e -> {:error, "Failed to get Google Drive connection: #{inspect(e)}"}
  end

  defp ensure_folder(conn) do
    # Search for existing folder
    query = "name='#{@folder_name}' and mimeType='application/vnd.google-apps.folder' and trashed=false"

    case Api.Files.drive_files_list(conn, q: query, fields: "files(id, name)") do
      {:ok, %{files: [folder | _]}} ->
        {:ok, folder.id}

      {:ok, %{files: []}} ->
        # Create folder if it doesn't exist
        create_folder(conn)

      {:error, reason} ->
        {:error, reason}
    end
  end

  defp create_folder(conn) do
    metadata = %Model.File{
      name: @folder_name,
      mimeType: "application/vnd.google-apps.folder"
    }

    case Api.Files.drive_files_create(conn, [body: metadata]) do
      {:ok, folder} -> {:ok, folder.id}
      {:error, reason} -> {:error, reason}
    end
  end

  defp upload_to_drive(conn, folder_id, file_path, filename, mime_type) do
    metadata = %Model.File{
      name: filename,
      parents: [folder_id]
    }

    # Upload file
    case Api.Files.drive_files_create(
      conn,
      [body: metadata],
      multipart: [
        %{
          "Content-Type" => mime_type,
          filename: file_path
        }
      ]
    ) do
      {:ok, file} ->
        # Make file publicly accessible for streaming
        make_file_public(conn, file.id)
        {:ok, file}

      {:error, reason} ->
        {:error, reason}
    end
  end

  defp make_file_public(conn, file_id) do
    permission = %Model.Permission{
      type: "anyone",
      role: "reader"
    }

    Api.Permissions.drive_permissions_create(conn, file_id, [body: permission])
  end
end
