defmodule BibliaRag.Repo.Migrations.CreateVerses do
  use Ecto.Migration

  def change do
    create table(:verses) do
      add :edition, :string, null: false
      add :book_abbrev, :string, null: false
      add :book_name, :string, null: false
      add :book_order, :integer, null: false
      add :chapter, :integer, null: false
      add :verse, :integer, null: false
      add :text, :text, null: false
    end

    # Uma referência é única dentro de cada edição: é o que garante citação estável.
    create unique_index(:verses, [:edition, :book_abbrev, :chapter, :verse])

    # Índice de busca mantido pelo próprio Postgres a cada insert/update.
    execute(
      "ALTER TABLE verses ADD COLUMN search tsvector GENERATED ALWAYS AS (to_tsvector('portuguese', text)) STORED",
      "ALTER TABLE verses DROP COLUMN search"
    )

    execute(
      "CREATE INDEX verses_search_idx ON verses USING GIN (search)",
      "DROP INDEX verses_search_idx"
    )
  end
end
