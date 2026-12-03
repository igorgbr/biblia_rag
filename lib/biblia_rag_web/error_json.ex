defmodule BibliaRagWeb.ErrorJSON do
  # Sem o parâmetro `q`, Phoenix devolve 400 e cai aqui.
  def render(template, _assigns) do
    %{erro: Phoenix.Controller.status_message_from_template(template)}
  end
end
