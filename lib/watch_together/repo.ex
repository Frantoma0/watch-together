defmodule WatchTogether.Repo do
  use Ecto.Repo,
    otp_app: :watch_together,
    adapter: Ecto.Adapters.Postgres
end
