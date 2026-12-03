defmodule BibliaRag.Bible.Parser do
  @moduledoc """
  Converte uma Bíblia em JSON (já decodificado) em linhas prontas para o banco.

  Formato de entrada (o mais comum nos repositórios abertos):

      [%{"abbrev" => "gn", "name" => "Gênesis", "chapters" => [["v1", "v2"], ["v1"]]}]

  A posição no array define capítulo e versículo (começando em 1).
  Função pura: sem banco, fácil de testar.
  """

  def parse(books, edition) when is_list(books) and is_binary(edition) do
    for {book, book_idx} <- Enum.with_index(books, 1),
        {verses, chapter} <- Enum.with_index(Map.fetch!(book, "chapters"), 1),
        {text, verse} <- Enum.with_index(verses, 1),
        text = String.trim(text),
        text != "" do
      %{
        edition: edition,
        book_abbrev: abbrev(book["abbrev"]),
        book_name: book["name"],
        book_order: book_idx,
        chapter: chapter,
        verse: verse,
        text: text
      }
    end
  end

  @doc "Referência legível: \"Jo 1:1\"."
  def ref(%{book_abbrev: b, chapter: c, verse: v}), do: "#{b} #{c}:#{v}"

  # "1jo" -> "1Jo", "gn" -> "Gn"
  defp abbrev(a),
    do: Regex.replace(~r/^(\d*)(\p{L})/u, a, fn _, n, l -> n <> String.upcase(l) end)
end
