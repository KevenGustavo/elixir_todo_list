defmodule ElixirTodoListWeb.TodoLiveTest do
  use ElixirTodoListWeb.ConnCase, async: true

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

  test "adiciona uma nova tarefa em memória, exibe flash e limpa o campo", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/")

    view
    |> form("#task-form", %{title: "Estudar Phoenix LiveView"})
    |> render_change()

    view
    |> form("#task-form", %{title: "Estudar Phoenix LiveView"})
    |> render_submit()

    assert has_element?(view, "#tasks-list li span", "Estudar Phoenix LiveView")
    assert has_element?(view, "#todo-app .badge", "1 tarefa")
    assert has_element?(view, "#flash-info", "Tarefa salva com sucesso!")
    assert element(view, "#task-form input[name='title']") |> render() =~ ~s(value="")
  end

  test "impede criação de tarefa com título em branco", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/")

    view
    |> form("#task-form", %{title: "   "})
    |> render_submit()

    assert has_element?(view, "#task-form", "can't be blank")
    assert has_element?(view, "#tasks-empty-state")
    refute has_element?(view, "#tasks-list li:not(#tasks-empty-state)")
  end

  test "marca e desmarca uma tarefa como concluída via checkbox", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/")

    view
    |> form("#task-form", %{title: "Revisar Changesets"})
    |> render_submit()

    view
    |> form("form[phx-change='toggle_complete']", %{task: %{completed: "true"}})
    |> render_change()

    assert has_element?(view, "#tasks-list li span.line-through", "Revisar Changesets")

    view
    |> form("form[phx-change='toggle_complete']", %{task: %{completed: "false"}})
    |> render_change()

    refute has_element?(view, "#tasks-list li span.line-through")
    assert has_element?(view, "#tasks-list li span", "Revisar Changesets")
  end

  test "exclui uma tarefa da lista e exibe confirmação flash", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/")

    view
    |> form("#task-form", %{title: "Tarefa temporária"})
    |> render_submit()

    assert has_element?(view, "#tasks-list li span", "Tarefa temporária")

    view
    |> element("button[phx-click='delete']")
    |> render_click()

    refute has_element?(view, "#tasks-list li:not(#tasks-empty-state)")
    assert has_element?(view, "#todo-app .badge", "0 tarefas")
    assert has_element?(view, "#flash-info", "Tarefa removida com sucesso!")
  end
end
