import Config

# Migração gradual (strangler fig): rotas listadas aqui são atendidas pelo Elixir;
# o resto vai para a API antiga em LEGACY_API_URL.
# Rollback de uma rota = tirar ela de MIGRATED_ROUTES e reiniciar. Sem deploy de código.
config :biblia_rag, BibliaRagWeb.LegacyProxy,
  url: System.get_env("LEGACY_API_URL"),
  migrated:
    System.get_env("MIGRATED_ROUTES", "/api/search,/api/answer")
    |> String.split(",", trim: true)

if config_env() == :prod do
  config :biblia_rag, BibliaRag.Repo,
    url: System.fetch_env!("DATABASE_URL"),
    pool_size: String.to_integer(System.get_env("POOL_SIZE", "10"))

  config :biblia_rag, BibliaRagWeb.Endpoint,
    http: [ip: {0, 0, 0, 0}, port: String.to_integer(System.get_env("PORT", "4000"))],
    secret_key_base: System.fetch_env!("SECRET_KEY_BASE"),
    server: true
end
