defmodule ElixirTodoListWeb.TodoLiveTest do
  use ElixirTodoListWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  test "renderiza a tela inicial do TodoLive", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/")

    assert has_element?(view, "#todo-app")
    assert has_element?(view, "#todo-title")
  end
end
