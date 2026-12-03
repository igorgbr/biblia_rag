import Config

config :biblia_rag, BibliaRag.Repo,
  username: "postgres",
  password: "postgres",
  hostname: "localhost",
  database: "biblia_rag_dev",
  pool_size: 10

config :biblia_rag, BibliaRagWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4000],
  debug_errors: true,
  secret_key_base: "dev-only-dev-only-dev-only-dev-only-dev-only-dev-only-dev-only-dev"
