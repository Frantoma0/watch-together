# lib/watch_together_web/router.ex
# ТОВА Е ТЕСТОВ КОМЕНТАР ЗА ИЗЧИСТВАНЕ НА КЕША
defmodule WatchTogetherWeb.Router do
  use WatchTogetherWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {WatchTogetherWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", WatchTogetherWeb do
    pipe_through :browser
    # ТОЗИ БЛОК ВЕЧЕ Е ПРАЗЕН. Phoenix няма да обработва заявки към "/".
  end

  # API пътищата си остават същите
  scope "/api", WatchTogetherWeb do
    pipe_through :api

    # Добави този нов ред:
    get "/rooms/:id", RoomController, :show

    resources "/videos", VideoController, only: [:index, :create] do
      post "/room", RoomController, :create
      # Subtitle routes
      get "/subtitles", SubtitleController, :index
      post "/subtitles", SubtitleController, :create
    end
  end


  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:watch_together, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: WatchTogetherWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
