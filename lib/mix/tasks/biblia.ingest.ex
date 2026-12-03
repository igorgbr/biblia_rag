defmodule Mix.Tasks.Biblia.Ingest do
  @shortdoc "Indexa uma Bíblia em JSON: mix biblia.ingest ARQUIVO EDICAO"
  @moduledoc """
      mix biblia.ingest priv/data/amostra.json amostra
  """
  use Mix.Task
  alias BibliaRag.Bible.{Parser, Ingest}

  @impl true
  def run([path, edition]) do
    Mix.Task.run("app.start")

    n =
      path
      |> File.read!()
      # alguns arquivos públicos vêm com BOM no início
      |> String.trim_leading("﻿")
      |> Jason.decode!()
      |> Parser.parse(edition)
      |> Ingest.run()

    Mix.shell().info("#{n} versículos indexados na edição \"#{edition}\".")
  end

  def run(_), do: Mix.raise("uso: mix biblia.ingest ARQUIVO EDICAO")
end
