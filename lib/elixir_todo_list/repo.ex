defmodule ElixirTodoList.Repo do
  @moduledoc """
  Repositorio Ecto responsavel pela comunicacao
  com o banco de dados SQLite.
  """

  use Ecto.Repo,
    otp_app: :elixir_todo_list,
    adapter: Ecto.Adapters.SQLite3
end

