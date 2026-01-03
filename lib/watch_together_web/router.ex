# lib/watch_together_web/router.ex
# ТОВА Е ТЕСТОВ КОМЕНТАР ЗА ИЗЧИСТВАНЕ НА КЕША
defmodule WatchTogetherWeb.Router do
  use WatchTogetherWeb, :router

  # Import auth plugs BEFORE using them in pipelines
  import WatchTogetherWeb.Plugs.Auth, only: [load_current_user: 2, require_authenticated_user: 2]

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
    plug :load_current_user
  end

  pipeline :api_authenticated do
    plug :require_authenticated_user
  end

  scope "/", WatchTogetherWeb do
    pipe_through :browser
    # ТОЗИ БЛОК ВЕЧЕ Е ПРАЗЕН. Phoenix няма да обработва заявки към "/".
  end

  # Public API routes (no authentication required)
  scope "/api", WatchTogetherWeb do
    pipe_through :api

    # Authentication routes
    post "/users/register", UserController, :register
    post "/sessions/login", SessionController, :login
    delete "/sessions/logout", SessionController, :logout
    get "/sessions/me", SessionController, :me

    # Public video listing
    get "/videos", VideoController, :index

    # Public room viewing (for guests)
    get "/rooms/:id", RoomController, :show
  end

  # Protected API routes (authentication required)
  scope "/api", WatchTogetherWeb do
    pipe_through [:api, :api_authenticated]

    # Protected video operations
    post "/videos", VideoController, :create
    post "/videos/from-google-drive", VideoController, :create_from_google_drive
    delete "/videos/:id", VideoController, :delete

    resources "/videos", VideoController, only: [] do
      post "/room", RoomController, :create
      # Subtitle routes
      get "/subtitles", SubtitleController, :index
      post "/subtitles", SubtitleController, :create
    end

    # Room member management routes
    get "/rooms/:room_id/members", RoomController, :list_members
    delete "/rooms/:room_id/members/:user_id", RoomController, :kick_member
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
