import Config

config :biblia_rag, ecto_repos: [BibliaRag.Repo]

config :biblia_rag, BibliaRagWeb.Endpoint,
  adapter: Bandit.PhoenixAdapter,
  render_errors: [formats: [json: BibliaRagWeb.ErrorJSON], layout: false]

# Relevância mínima (ts_rank) para considerar que um versículo sustenta a resposta.
# Calibre rodando `mix biblia.eval` com perguntas reais.
config :biblia_rag, :min_rank, 0.03

config :phoenix, :json_library, Jason

import_config "#{config_env()}.exs"
