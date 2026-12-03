defmodule BibliaRagWeb.SearchController do
  use Phoenix.Controller, formats: [:json]

  alias BibliaRag.{Search, Answer}

  # GET /api/search?q=quem criou os céus&k=5
  def search(conn, %{"q" => q} = params) do
    json(conn, %{results: Search.run(q, k(params))})
  end

  # GET /api/answer?q=quem criou os céus
  def answer(conn, %{"q" => q} = params) do
    json(conn, q |> Search.run(k(params)) |> Answer.build())
  end

  # k entre 1 e 20; lixo vira 5
  defp k(params) do
    case Integer.parse(Map.get(params, "k", "5")) do
      {n, ""} -> n |> max(1) |> min(20)
      _ -> 5
    end
  end
end
