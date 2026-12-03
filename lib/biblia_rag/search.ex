defmodule BibliaRag.Search do
  @moduledoc """
  Recuperação com full-text search do Postgres (dicionário 'portuguese').

  A pergunta vira uma consulta com OU entre os termos (o padrão do Postgres é E,
  que zera os resultados em perguntas naturais) e os versículos são ordenados por ts_rank.

  ponytail: busca léxica, sem embeddings. Teto: não acha sinônimos
  ("pastor" não encontra "apascentar"). Próximo passo: coluna pgvector + busca híbrida.
  """
  import Ecto.Query
  alias BibliaRag.{Repo, Bible.Verse, Bible.Parser}

  def run(question, k \\ 5) do
    from(v in Verse,
      where:
        fragment(
          "search @@ replace(plainto_tsquery('portuguese', ?)::text, '&', '|')::tsquery",
          ^question
        ),
      order_by: [
        desc:
          fragment(
            "ts_rank(search, replace(plainto_tsquery('portuguese', ?)::text, '&', '|')::tsquery)",
            ^question
          ),
        asc: v.book_order,
        asc: v.chapter,
        asc: v.verse
      ],
      limit: ^k,
      select: %{
        edition: v.edition,
        book_abbrev: v.book_abbrev,
        book_name: v.book_name,
        chapter: v.chapter,
        verse: v.verse,
        text: v.text,
        rank:
          fragment(
            "ts_rank(search, replace(plainto_tsquery('portuguese', ?)::text, '&', '|')::tsquery)",
            ^question
          )
      }
    )
    |> Repo.all()
    |> Enum.map(&Map.put(&1, :ref, Parser.ref(&1)))
  end
end
