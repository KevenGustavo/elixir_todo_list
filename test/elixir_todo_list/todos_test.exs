defmodule ElixirTodoList.TodosTest do
  use ExUnit.Case, async: false

  alias ElixirTodoList.Repo
  alias ElixirTodoList.Task
  alias ElixirTodoList.Todos

  setup do
    pid = Ecto.Adapters.SQL.Sandbox.start_owner!(Repo, shared: true)
    on_exit(fn -> Ecto.Adapters.SQL.Sandbox.stop_owner(pid) end)
    :ok
  end

  test "executa CRUD completo no contexto Todos com validação de changeset" do
    assert Todos.list_tasks() == []

    assert {:error, changeset} = Todos.create_task(%{title: ""})
    refute changeset.valid?

    assert {:ok, %Task{id: id, title: "Estudar Ecto", completed: false}} =
             Todos.create_task(%{title: "Estudar Ecto"})

    assert [%Task{id: ^id}] = Todos.list_tasks()

    assert {:ok, %Task{id: ^id, completed: true}} = Todos.toggle_task(id, true)
    assert {:ok, %Task{id: ^id, completed: false}} = Todos.toggle_task(id, false)

    assert {:ok, %Task{id: ^id}} = Todos.delete_task(id)
    assert {:error, :not_found} = Todos.delete_task(id)
    assert Todos.list_tasks() == []
  end
end
