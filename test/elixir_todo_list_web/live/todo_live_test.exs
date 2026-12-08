defmodule ElixirTodoListWeb.TodoLiveTest do
  use ElixirTodoListWeb.ConnCase, async: false

  import Phoenix.LiveViewTest

  test "renderiza a tela inicial do TodoLive com tema light e lista vazia", %{conn: conn} do
    {:ok, view, html} = live(conn, ~p"/")

    assert html =~ ~s(data-theme="light")
    assert has_element?(view, "#todo-app")
    assert has_element?(view, "#todo-title")
    assert has_element?(view, "#task-form")
    assert has_element?(view, "#tasks-empty-state")
    assert has_element?(view, "#todo-app .badge", "0 tarefas")
  end

  test "persiste nova tarefa no banco SQLite, exibe flash e mantém após recarregar", %{
    conn: conn
  } do
    {:ok, view, _html} = live(conn, ~p"/")

    view
    |> form("#task-form", task: %{title: "Estudar Phoenix LiveView"})
    |> render_change()

    view
    |> form("#task-form", task: %{title: "Estudar Phoenix LiveView"})
    |> render_submit()

    assert has_element?(view, "#tasks-list li span", "Estudar Phoenix LiveView")
    assert has_element?(view, "#todo-app .badge", "1 tarefa")
    assert has_element?(view, "#flash-info", "Tarefa salva com sucesso!")

    # Simula recarregamento completo da página (novo mount lendo do SQLite)
    {:ok, reloaded_view, _html} = live(conn, ~p"/")
    assert has_element?(reloaded_view, "#tasks-list li span", "Estudar Phoenix LiveView")
    assert has_element?(reloaded_view, "#todo-app .badge", "1 tarefa")
  end

  test "valida título em branco via Ecto.Changeset sem inserir registro", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/")

    view
    |> form("#task-form", task: %{title: ""})
    |> render_submit()

    assert has_element?(view, "#task-form", "can't be blank")
    assert has_element?(view, "#tasks-empty-state")
    refute has_element?(view, "#tasks-list li:not(#tasks-empty-state)")
  end
end
