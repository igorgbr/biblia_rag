defmodule BibliaRag.Bible.Ingest do
  @moduledoc """
  Grava as linhas do Parser em lotes. Idempotente: rodar de novo a mesma edição
  atualiza o texto em vez de duplicar (upsert pela chave edição+livro+cap+vers).
  """
  alias BibliaRag.{Repo, Bible.Verse}

  def run(rows) do
    rows
    |> Enum.chunk_every(1_000)
    |> Enum.each(fn chunk ->
      Repo.insert_all(Verse, chunk,
        on_conflict: {:replace, [:text, :book_name, :book_order]},
        conflict_target: [:edition, :book_abbrev, :chapter, :verse]
      )
    end)

    length(rows)
  end
end
