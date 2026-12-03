defmodule BibliaRag.Bible.ParserTest do
  use ExUnit.Case, async: true
  alias BibliaRag.Bible.Parser

  @books [
    %{
      "abbrev" => "gn",
      "name" => "Gênesis",
      "chapters" => [["No princípio.", "  ", "Haja luz."]]
    },
    %{"abbrev" => "1jo", "name" => "1 João", "chapters" => [[], ["Filhinhos."]]}
  ]

  test "posição no array vira capítulo/versículo e preserva a edição" do
    [gn1, gn3, jo] = Parser.parse(@books, "amostra")

    assert %{edition: "amostra", book_abbrev: "Gn", chapter: 1, verse: 1, book_order: 1} = gn1
    # versículo em branco é pulado, mas a numeração não anda pra trás
    assert %{verse: 3, text: "Haja luz."} = gn3
    assert %{book_abbrev: "1Jo", chapter: 2, verse: 1, book_order: 2} = jo
  end

  test "ref/1 monta a citação" do
    assert Parser.ref(%{book_abbrev: "Jo", chapter: 1, verse: 1}) == "Jo 1:1"
  end
end
