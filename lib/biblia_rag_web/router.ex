defmodule BibliaRagWeb.Router do
  use Phoenix.Router

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/api", BibliaRagWeb do
    pipe_through :api

    get "/search", SearchController, :search
    get "/answer", SearchController, :answer
  end
end
