defmodule Mix.Tasks.Biblia.Eval do
  @shortdoc "Mede a qualidade da busca: mix biblia.eval [ARQUIVO] [K]"
  @moduledoc """
      mix biblia.eval priv/eval/perguntas.json 5

  Imprime as métricas e as perguntas que erraram, para você ajustar a busca
  e o `:min_rank` olhando casos reais.
  """
  use Mix.Task
  alias BibliaRag.{Search, Answer, Eval}

  @impl true
  def run(args) do
    Mix.Task.run("app.start")
    path = Enum.at(args, 0, "priv/eval/perguntas.json")
    k = args |> Enum.at(1, "5") |> String.to_integer()

    cases =
      path
      |> File.read!()
      |> Jason.decode!()
      |> Enum.map(fn %{"pergunta" => q, "esperado" => exp} ->
        hits = Search.run(q, k)

        %{
          pergunta: q,
          expected: exp,
          returned: Enum.map(hits, & &1.ref),
          supported: Answer.build(hits).supported
        }
      end)

    for c <- cases, wrong?(c) do
      Mix.shell().info(
        "ERROU: #{c.pergunta}\n  esperado #{inspect(c.expected)}\n  veio     #{inspect(c.returned)} (supported=#{c.supported})"
      )
    end

    Mix.shell().info(inspect(Eval.score(cases), pretty: true))
  end

  defp wrong?(%{expected: [], supported: s}), do: s
  defp wrong?(c), do: not Eval.hit?(c) or not c.supported
end
