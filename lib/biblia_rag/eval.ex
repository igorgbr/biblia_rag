defmodule BibliaRag.Eval do
  @moduledoc """
  Métricas de qualidade da recuperação. Cada caso:

      %{expected: ["Gn 1:1"], returned: ["Gn 1:1", "Jo 1:1"], supported: true}

  `expected: []` marca uma pergunta que a base NÃO responde (a API deveria se abster).

  - hit_rate: fração das perguntas respondíveis com ao menos uma referência certa no top-k
  - mrr: média de 1/posição da primeira referência certa (1.0 = sempre em primeiro)
  - falso_suporte: fração das perguntas sem resposta em que a API disse que tinha fonte
  - abstencao_indevida: fração das respondíveis em que a API disse que não tinha fonte
  """

  def score(cases) do
    {answerable, unanswerable} = Enum.split_with(cases, &(&1.expected != []))

    %{
      perguntas: length(cases),
      hit_rate: avg(answerable, &if(hit?(&1), do: 1, else: 0)),
      mrr: avg(answerable, &reciprocal_rank/1),
      falso_suporte: avg(unanswerable, &if(&1.supported, do: 1, else: 0)),
      abstencao_indevida: avg(answerable, &if(&1.supported, do: 0, else: 1))
    }
  end

  def hit?(%{expected: exp, returned: ret}), do: Enum.any?(ret, &(&1 in exp))

  defp reciprocal_rank(%{expected: exp, returned: ret}) do
    case Enum.find_index(ret, &(&1 in exp)) do
      nil -> 0.0
      i -> 1 / (i + 1)
    end
  end

  defp avg([], _), do: nil
  defp avg(list, f), do: Float.round(Enum.sum(Enum.map(list, f)) / length(list), 3)
end
