defmodule BibliaRag.Bible.Verse do
  @moduledoc """
  Um versículo de uma edição. A coluna `search` (tsvector) é gerada pelo Postgres
  e fica de fora do schema de propósito: ninguém escreve nela.
  """
  use Ecto.Schema

  schema "verses" do
    field :edition, :string
    field :book_abbrev, :string
    field :book_name, :string
    field :book_order, :integer
    field :chapter, :integer
    field :verse, :integer
    field :text, :string
  end
end
