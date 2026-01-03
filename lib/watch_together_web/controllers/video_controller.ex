# lib/watch_together_web/controllers/video_controller.ex

defmodule WatchTogetherWeb.VideoController do
  use WatchTogetherWeb, :controller

  # Прякорите остават същите
  alias WatchTogether.Media
  alias WatchTogether.Accounts.User
  alias WatchTogether.Repo

  # ПРОМЯНА #1: Функцията index вече връща JSON
  # Frontend-ът очаква списък с видеа в JSON формат.
  def index(conn, _params) do
    videos = Media.list_videos()
    json(conn, %{data: videos})
  end

  # ПРОМЯНА #2: Функцията new е ИЗТРИТА
  # Вече не ни е нужна, защото формата за качване е в статичния index.html файл,
  # а не в Phoenix темплейт. Това премахва една от грешките.

  # ПРОМЯНА #3: Функцията create е изцяло преработена, за да връща JSON
  def create(conn, %{"title" => title, "file" => %Plug.Upload{} = file}) do
    # Use the authenticated user from conn.assigns
    current_user = conn.assigns.current_user
    attrs = %{"title" => title}

    case Media.create_video_with_upload(current_user, file, attrs) do
      # При успех: връщаме статус 201 Created и данните за новото видео
      {:ok, video} ->
        # Queue transcode job in background
        Media.queue_transcode(video.id)

        conn
        |> put_status(:created)
        |> json(%{data: video})

      # При грешка с changeset: връщаме статус 422 и грешките
      {:error, %Ecto.Changeset{} = changeset} ->
        conn
        |> put_status(:unprocessable_entity)
        |> json(%{errors: changeset})

      # При друга грешка (напр. от файла): връщаме статус 400 Bad Request и съобщението
      {:error, error_message} when is_binary(error_message) ->
        conn
        |> put_status(:bad_request)
        |> json(%{error: error_message})
    end
  end

  @doc """
  Creates a video entry from a Google Drive share link.
  Downloads the video locally for full sync support.
  """
  def create_from_google_drive(conn, %{"title" => title, "google_drive_url" => google_drive_url}) do
    current_user = conn.assigns.current_user
    attrs = %{"title" => title}

    case Media.create_video_from_google_drive(current_user, google_drive_url, attrs) do
      {:ok, video} ->
        # Queue transcode job in background
        Media.queue_transcode(video.id)

        conn
        |> put_status(:created)
        |> json(%{data: video, message: "Video downloaded from Google Drive successfully!"})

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

  @doc """
  Deletes a video and all associated files.
  """
  def delete(conn, %{"id" => id}) do
    case Media.delete_video(id) do
      {:ok, _video} ->
        conn
        |> put_status(:ok)
        |> json(%{message: "Video deleted successfully"})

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
