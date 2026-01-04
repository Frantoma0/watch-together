defmodule WatchTogetherWeb.Endpoint do
  use Phoenix.Endpoint, otp_app: :watch_together

  @session_options [
    store: :cookie,
    key: "_watch_together_key",
    signing_salt: "R2ogcJev",
    same_site: "Lax"
  ]

  # --- SOCKET DEFINITIONS ---
  socket "/live", Phoenix.LiveView.Socket,
    websocket: [connect_info: [session: @session_options]],
    longpoll: [connect_info: [session: @session_options]]

  socket "/socket", WatchTogetherWeb.UserSocket,
    websocket: true,
    longpoll: false

  # --- PLUG PIPELINE ---
  # Apply CORS early so static files (uploads) are served with CORS headers.
  # Allow localhost for development and Cloudflare tunnel for public access
  plug CORSPlug, origin: [
    "http://localhost:5173",
    "https://officers-bosnia-mechanisms-budget.trycloudflare.com",
    ~r/https:\/\/.*\.trycloudflare\.com$/  # Allow any trycloudflare.com subdomain
  ]

  # Serve uploaded files from priv/static/uploads
  plug Plug.Static,
  at: "/",
  from: :watch_together,
  gzip: false,
  only: ~w(assets fonts images uploads favicon.ico robots.txt)

  if code_reloading? do
    socket "/phoenix/live_reload/socket", Phoenix.LiveReloader.Socket
    plug Phoenix.LiveReloader
    plug Phoenix.CodeReloader
    plug Phoenix.Ecto.CheckRepoStatus, otp_app: :watch_together
  end

  plug Phoenix.LiveDashboard.RequestLogger,
    param_key: "request_logger",
    cookie_key: "request_logger"

  plug Plug.RequestId
  plug Plug.Telemetry, event_prefix: [:phoenix, :endpoint]

  plug Plug.Parsers,
    parsers: [:urlencoded, :multipart, :json],
    pass: ["*/*"],
    json_decoder: Phoenix.json_library(),
    length: 17_000_000_000  # 17GB upload limit

  plug Plug.MethodOverride
  plug Plug.Head
  plug Plug.Session, @session_options

  plug WatchTogetherWeb.Router
end
