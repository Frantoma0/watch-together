defmodule WatchTogetherWeb.PageController do
  use WatchTogetherWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
