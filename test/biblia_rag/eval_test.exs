defmodule BibliaRag.EvalTest do
  use ExUnit.Case, async: true
  alias BibliaRag.Eval

  test "calcula hit rate, MRR e falso suporte" do
    cases = [
      %{expected: ["Gn 1:1"], returned: ["Gn 1:1", "Jo 1:1"], supported: true},
      %{expected: ["Sl 23:1"], returned: ["Jo 1:1", "Sl 23:1"], supported: true},
      %{expected: ["Jo 1:5"], returned: ["Gn 1:3"], supported: false},
      %{expected: [], returned: ["Gn 1:1"], supported: true}
    ]

    assert Eval.score(cases) == %{
             perguntas: 4,
             hit_rate: 0.667,
             mrr: 0.5,
             falso_suporte: 1.0,
             abstencao_indevida: 0.333
           }
  end
end
