
defmodule ElixirTodoList.Todos do
  @moduledoc """
  Contexto de dominio responsavel pelas
  operacoes CRUD de tarefas usando Ecto.
  """

  alias ElixirTodoList.Repo
  alias ElixirTodoList.Task

  # Lista todas as tarefas cadastradas
  def list_tasks do
    Repo.all(Task)
  end

  # Gera um changeset para uma tarefa
  def change_task(%Task{} = task, attrs \\ %{}) do
    Task.changeset(task, attrs)
  end

  # Cria uma nova tarefa no banco
  def create_task(attrs) do
    %Task{}
    |> Task.changeset(attrs)
    |> Repo.insert()
  end

  # Exclui uma tarefa pelo ID
  def delete_task(id) do
    case Repo.get(Task, id) do
      nil ->
        {:error, :not_found}

      task ->
        Repo.delete(task)
    end
  end

  # Marca ou desmarca uma tarefa como concluida
  def toggle_task(id, completed_status)
      when is_boolean(completed_status) do
    task = Repo.get!(Task, id)

    task
    |> Task.changeset(%{completed: completed_status})
    |> Repo.update()
  end
end
