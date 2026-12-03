defmodule BibliaRagWeb.LegacyProxy do
  @moduledoc """
  Strangler fig: o Elixir fica na frente e atende só as rotas já migradas
  (config `migrated`). Todo o resto é repassado para a API antiga (`url`).

  Sem `LEGACY_API_URL` configurada, não faz nada (dev e testes).
  Usa :httpc do próprio OTP: zero dependência nova.
  """
  import Plug.Conn

  def init(opts), do: opts

  def call(conn, _opts) do
    cfg = Application.get_env(:biblia_rag, __MODULE__, [])

    if cfg[:url] && !migrated?(conn.request_path, cfg[:migrated] || []) do
      forward(conn, cfg[:url])
    else
      conn
    end
  end

  def migrated?(path, prefixes), do: Enum.any?(prefixes, &String.starts_with?(path, &1))

  # ponytail: só GET, sem repassar headers do cliente nem streaming.
  # Adicionar POST/headers quando a API antiga tiver rotas que precisem.
  defp forward(%{method: "GET"} = conn, base) do
    qs = if conn.query_string == "", do: "", else: "?" <> conn.query_string
    url = String.to_charlist(base <> conn.request_path <> qs)

    case :httpc.request(:get, {url, []}, [timeout: 10_000], body_format: :binary) do
      {:ok, {{_, status, _}, headers, body}} ->
        ct =
          Enum.find_value(headers, "application/json", fn {k, v} ->
            if String.downcase(to_string(k)) == "content-type", do: to_string(v)
          end)

        conn |> put_resp_header("content-type", ct) |> send_resp(status, body) |> halt()

      {:error, _} ->
        conn |> send_resp(502, ~s({"erro":"API antiga indisponível"})) |> halt()
    end
  end

  defp forward(conn, _base) do
    conn |> send_resp(501, ~s({"erro":"método ainda não suportado no proxy"})) |> halt()
  end
end
