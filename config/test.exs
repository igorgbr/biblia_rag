import Config

config :biblia_rag, BibliaRag.Repo,
  username: "postgres",
  password: "postgres",
  hostname: "localhost",
  database: "biblia_rag_test",
  pool: Ecto.Adapters.SQL.Sandbox

config :biblia_rag, BibliaRagWeb.Endpoint,
  http: [port: 4002],
  server: false,
  secret_key_base: "test-only-test-only-test-only-test-only-test-only-test-only-test-only"

config :logger, level: :warning
