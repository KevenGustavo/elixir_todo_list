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
    assert has_element?(view, "#tasks-count-badge", "0 tarefas")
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
    assert has_element?(view, "#tasks-count-badge", "1 tarefa")
    assert has_element?(view, "#flash-info", "Tarefa salva com sucesso!")

    # Simula recarregamento completo da página (novo mount lendo do SQLite)
    {:ok, reloaded_view, _html} = live(conn, ~p"/")
    assert has_element?(reloaded_view, "#tasks-list li span", "Estudar Phoenix LiveView")
    assert has_element?(reloaded_view, "#tasks-count-badge", "1 tarefa")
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

  test "marca e desmarca tarefa como concluída persistindo o estado no SQLite", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/")

    view
    |> form("#task-form", task: %{title: "Revisar Changesets e Migrations"})
    |> render_submit()

    view
    |> form("form[phx-change='toggle_complete']", task: %{completed: "true"})
    |> render_change()

    assert has_element?(
             view,
             "#tasks-list li span.line-through",
             "Revisar Changesets e Migrations"
           )

    assert has_element?(view, "#tasks-completed-badge", "1/1 concluída")

    # Confirma que o estado concluído permanece salvo após novo mount
    {:ok, reloaded_view, _html} = live(conn, ~p"/")

    assert has_element?(
             reloaded_view,
             "#tasks-list li span.line-through",
             "Revisar Changesets e Migrations"
           )

    # Desmarca a tarefa e confirma persistência do retorno para false
    reloaded_view
    |> form("form[phx-change='toggle_complete']", task: %{completed: "false"})
    |> render_change()

    refute has_element?(reloaded_view, "#tasks-list li span.line-through")
    assert has_element?(reloaded_view, "#tasks-completed-badge", "0/1 concluídas")

    {:ok, reloaded_again, _html} = live(conn, ~p"/")
    refute has_element?(reloaded_again, "#tasks-list li span.line-through")
  end

  test "exclui tarefa persistida no banco e exibe notificação flash", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/")

    view
    |> form("#task-form", task: %{title: "Finalizar entrega no SIGAA"})
    |> render_submit()

    assert has_element?(view, "#tasks-list li span", "Finalizar entrega no SIGAA")

    view
    |> element("button[phx-click='delete']")
    |> render_click()

    refute has_element?(view, "#tasks-list li:not(#tasks-empty-state)")
    assert has_element?(view, "#tasks-count-badge", "0 tarefas")
    assert has_element?(view, "#flash-info", "Tarefa removida com sucesso!")

    # Confirma que a exclusão foi persistida no SQLite
    {:ok, reloaded_view, _html} = live(conn, ~p"/")
    refute has_element?(reloaded_view, "#tasks-list li:not(#tasks-empty-state)")
  end
end
