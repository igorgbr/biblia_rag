defmodule BibliaRag.SearchTest do
  # Precisa do Postgres rodando (config/test.exs)
  use ExUnit.Case, async: true
  alias BibliaRag.{Repo, Search, Answer}
  alias BibliaRag.Bible.{Parser, Ingest}

  setup do
    :ok = Ecto.Adapters.SQL.Sandbox.checkout(Repo)

    "priv/data/amostra.json"
    |> File.read!()
    |> Jason.decode!()
    |> Parser.parse("amostra")
    |> Ingest.run()

    :ok
  end

  test "pergunta natural acha o versículo certo em primeiro" do
    assert [%{ref: "Sl 23:1"} | _] = Search.run("Quem é o meu pastor?")
  end

  test "ingestão é idempotente" do
    rows = "priv/data/amostra.json" |> File.read!() |> Jason.decode!() |> Parser.parse("amostra")
    Ingest.run(rows)
    assert Repo.aggregate(BibliaRag.Bible.Verse, :count) == length(rows)
  end

  test "pergunta fora da base não tem fonte" do
    assert %{supported: false} = "Qual é a capital da França?" |> Search.run() |> Answer.build()
  end
end
