defmodule WatchTogether.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      WatchTogetherWeb.Telemetry,
      WatchTogether.Repo,
      {DNSCluster, query: Application.get_env(:watch_together, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: WatchTogether.PubSub},
      # Oban background job processor
      {Oban, Application.fetch_env!(:watch_together, Oban)},
      # Start a worker by calling: WatchTogether.Worker.start_link(arg)
      # {WatchTogether.Worker, arg},
      # Start to serve requests, typically the last entry
      WatchTogetherWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: WatchTogether.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    WatchTogetherWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
