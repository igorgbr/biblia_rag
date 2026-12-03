defmodule BibliaRag.Application do
  use Application

  @impl true
  def start(_type, _args) do
    children = [BibliaRag.Repo, BibliaRagWeb.Endpoint]
    Supervisor.start_link(children, strategy: :one_for_one, name: BibliaRag.Supervisor)
  end
end
