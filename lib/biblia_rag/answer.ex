defmodule BibliaRag.Answer do
  @moduledoc """
  Monta a resposta a partir dos versículos recuperados: só cita o que passou do
  limiar de relevância e avisa quando nada sustenta a resposta.

  ponytail: resposta extrativa (devolve os trechos). Quando entrar um LLM para
  redigir a resposta, ele recebe só `passages` e cada frase precisa apontar para
  uma `citation` daqui. É essa lista que impede a resposta de inventar fonte.
  """

  @unsupported "As fontes indexadas não sustentam uma resposta para essa pergunta."

  def build(hits, min_rank \\ Application.get_env(:biblia_rag, :min_rank, 0.03)) do
    supporting = Enum.filter(hits, &(&1.rank >= min_rank))

    %{
      supported: supporting != [],
      message: if(supporting == [], do: @unsupported),
      citations: Enum.map(supporting, & &1.ref),
      passages: supporting
    }
  end
end
