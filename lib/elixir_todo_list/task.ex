defmodule ElixirTodoList.Task do
  @moduledoc """
  Schema Ecto que representa uma tarefa
  e define suas regras de validacao.
  """

  use Ecto.Schema
  import Ecto.Changeset

  schema "tasks" do
    field(:title, :string)
    field(:completed, :boolean, default: false)

    timestamps(type: :utc_datetime)
  end

  def changeset(task_struct, attrs) do
    task_struct
    |> cast(attrs, [:title, :completed])
    |> validate_required([:title])
  end
end
