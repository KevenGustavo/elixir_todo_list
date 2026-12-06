defmodule ElixirTodoListWeb.TodoLiveTest do
  use ElixirTodoListWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  test "renderiza a tela inicial do TodoLive com formulário e lista vazia", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/")

    assert has_element?(view, "#todo-app")
    assert has_element?(view, "#todo-title")
    assert has_element?(view, "#task-form")
    assert has_element?(view, "#tasks-empty-state")
  end

  test "adiciona uma nova tarefa em memória e limpa o campo", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/")

    view
    |> form("#task-form", %{title: "Estudar Phoenix LiveView"})
    |> render_change()

    view
    |> form("#task-form", %{title: "Estudar Phoenix LiveView"})
    |> render_submit()

    assert has_element?(view, "#tasks-list li span", "Estudar Phoenix LiveView")
    assert element(view, "#task-form input[name='title']") |> render() =~ ~s(value="")
  end

  test "impede criação de tarefa com título em branco", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/")

    view
    |> form("#task-form", %{title: "   "})
    |> render_submit()

    assert has_element?(view, "#task-form", "can't be blank")
    refute has_element?(view, "#tasks-list li span")
  end
end
