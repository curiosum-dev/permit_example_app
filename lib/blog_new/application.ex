defmodule BlogNew.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      BlogNewWeb.Telemetry,
      BlogNew.Repo,
      {DNSCluster, query: Application.get_env(:blog_new, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: BlogNew.PubSub},
      # Start a worker by calling: BlogNew.Worker.start_link(arg)
      # {BlogNew.Worker, arg},
      # Start to serve requests, typically the last entry
      BlogNewWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: BlogNew.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    BlogNewWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
