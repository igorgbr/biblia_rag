defmodule BibliaRag.AnswerTest do
  use ExUnit.Case, async: true
  alias BibliaRag.Answer

  test "cita só o que passa do limiar" do
    hits = [%{ref: "Gn 1:1", rank: 0.09}, %{ref: "Jo 1:1", rank: 0.01}]
    assert %{supported: true, citations: ["Gn 1:1"], message: nil} = Answer.build(hits, 0.05)
  end

  test "sem fonte suficiente, avisa em vez de responder" do
    assert %{supported: false, citations: [], message: msg} =
             Answer.build([%{ref: "Jo 1:1", rank: 0.01}], 0.05)

    assert msg =~ "não sustentam"
    assert %{supported: false} = Answer.build([], 0.05)
  end
end
