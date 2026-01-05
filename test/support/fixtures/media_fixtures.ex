defmodule WatchTogether.MediaFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `WatchTogether.Media` context.
  """

  @doc """
  Generate a video.
  """
  def video_fixture(attrs \\ %{}) do
    {:ok, video} =
      attrs
      |> Enum.into(%{
        filename: "some filename",
        path: "some path",
        title: "some title"
      })
      |> WatchTogether.Media.create_video()

    video
  end
end
