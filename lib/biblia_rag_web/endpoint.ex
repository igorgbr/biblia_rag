defmodule BibliaRagWeb.Endpoint do
  use Phoenix.Endpoint, otp_app: :biblia_rag

  plug Plug.RequestId
  plug Plug.Logger

  # Antes do router: o que ainda não foi migrado sai daqui direto para a API antiga.
  plug BibliaRagWeb.LegacyProxy

  plug Plug.Parsers,
    parsers: [:json],
    pass: ["application/json"],
    json_decoder: Phoenix.json_library()

  plug BibliaRagWeb.Router
end
