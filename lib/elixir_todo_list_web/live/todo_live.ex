defmodule ElixirTodoListWeb.TodoLive do
  @moduledoc """
  LiveView principal da aplicação Todo List.

  Mantém o estado reativo da lista de tarefas no servidor (dentro do `socket`),
  recebe eventos do navegador via WebSocket e envia apenas as diferenças (diffs)
  de HTML para a interface.
  """

  use ElixirTodoListWeb, :live_view

  # Inicializa o estado imutável do socket com a coleção em stream e o formulário vazio.
  # Nesta etapa (Fase 2), as tarefas vivem apenas em memória durante a sessão do LiveView.
  @impl true
  def mount(_params, _session, socket) do
    socket =
      socket
      |> assign(:page_title, "Minha Lista de Tarefas")
      |> assign(:new_task_title, "")
      |> assign(:form, to_form(%{"title" => ""}))
      |> stream(:tasks, [])

    {:ok, socket}
  end

  # Atualiza o valor digitado no formulário a cada evento phx-change,
  # mantendo o estado sincronizado no servidor.
  @impl true
  def handle_event("update_form", %{"title" => title}, socket) do
    socket =
      socket
      |> assign(:new_task_title, title)
      |> assign(:form, to_form(%{"title" => title}))

    {:noreply, socket}
  end

  # Processa a submissão do formulário (phx-submit).
  # Usa pattern matching para validar se o título não está em branco antes de criar a tarefa.
  @impl true
  def handle_event("save_task", %{"title" => title}, socket) do
    trimmed_title = String.trim(title)

    if trimmed_title == "" do
      form_with_error =
        to_form(%{"title" => title}, errors: [title: {"can't be blank", []}])

      {:noreply, assign(socket, :form, form_with_error)}
    else
      new_task = %{
        id: System.unique_integer([:positive]),
        title: trimmed_title,
        completed: false
      }

      socket =
        socket
        |> stream_insert(:tasks, new_task)
        |> assign(:new_task_title, "")
        |> assign(:form, to_form(%{"title" => ""}))

      {:noreply, socket}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div id="todo-app" class="max-w-lg mx-auto mt-10 p-6 bg-base-100 rounded-xl shadow-md">
        <h1 id="todo-title" class="text-2xl font-bold mb-4">Minha Lista de Tarefas</h1>

        <.form
          for={@form}
          id="task-form"
          phx-change="update_form"
          phx-submit="save_task"
          class="flex gap-2 items-start mb-6"
        >
          <div class="flex-1">
            <.input
              field={@form[:title]}
              type="text"
              placeholder="O que precisa ser feito?"
              autocomplete="off"
            />
          </div>
          <.button id="save-task-btn" type="submit" variant="primary">
            Adicionar Tarefa
          </.button>
        </.form>

        <ul id="tasks-list" phx-update="stream" class="space-y-2">
          <li
            id="tasks-empty-state"
            class="hidden only:block text-center text-sm text-base-content/60 py-6"
          >
            Nenhuma tarefa cadastrada ainda.
          </li>
          <li
            :for={{dom_id, task} <- @streams.tasks}
            id={dom_id}
            class="flex items-center justify-between p-3 bg-base-200 rounded-lg"
          >
            <span>{task.title}</span>
          </li>
        </ul>
      </div>
    </Layouts.app>
    """
  end
end
