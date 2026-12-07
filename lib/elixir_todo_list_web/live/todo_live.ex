defmodule ElixirTodoListWeb.TodoLive do
  @moduledoc """
  LiveView principal da aplicação Todo List.

  Mantém o estado reativo da lista de tarefas no servidor (dentro do `socket`),
  recebe eventos do navegador via WebSocket e envia apenas as diferenças (diffs)
  de HTML para a interface.
  """

  use ElixirTodoListWeb, :live_view

  # Inicializa o estado imutável do socket com a coleção em stream e o formulário vazio.
  # Nesta etapa em memória, mantemos `tasks_by_id` no socket para suportar toggle e delete.
  @impl true
  def mount(_params, _session, socket) do
    socket =
      socket
      |> assign(:page_title, "Minha Lista de Tarefas")
      |> assign(:new_task_title, "")
      |> assign(:tasks_by_id, %{})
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
  # Valida se o título não está em branco antes de criar a tarefa e exibir o flash.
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
        |> update(:tasks_by_id, &Map.put(&1, new_task.id, new_task))
        |> stream_insert(:tasks, new_task)
        |> assign(:new_task_title, "")
        |> assign(:form, to_form(%{"title" => ""}))
        |> put_flash(:info, "Tarefa salva com sucesso!")

      {:noreply, socket}
    end
  end

  # Alterna o status de conclusão da tarefa.
  # O <.input type="checkbox"> gera um input hidden com value="false", então a chave
  # "completed" sempre chega nos parâmetros; comparamos explicitamente com "true".
  @impl true
  def handle_event("toggle_complete", %{"task_id" => id_str, "task" => task_params}, socket) do
    completed? = task_params["completed"] == "true"

    with {id, ""} <- Integer.parse(id_str),
         %{} = task <- Map.get(socket.assigns.tasks_by_id, id) do
      updated_task = %{task | completed: completed?}

      socket =
        socket
        |> update(:tasks_by_id, &Map.put(&1, id, updated_task))
        |> stream_insert(:tasks, updated_task)

      {:noreply, socket}
    else
      _ ->
        {:noreply, put_flash(socket, :error, "Não foi possível atualizar a tarefa.")}
    end
  end

  # Remove uma tarefa da lista em memória de forma defensiva e exibe confirmação flash.
  @impl true
  def handle_event("delete", %{"id" => id_str}, socket) do
    with {id, ""} <- Integer.parse(id_str),
         {task, remaining_tasks} when not is_nil(task) <-
           Map.pop(socket.assigns.tasks_by_id, id) do
      socket =
        socket
        |> assign(:tasks_by_id, remaining_tasks)
        |> stream_delete(:tasks, task)
        |> put_flash(:info, "Tarefa removida com sucesso!")

      {:noreply, socket}
    else
      _ ->
        {:noreply, put_flash(socket, :error, "Tarefa não encontrada.")}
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
            class="flex items-center justify-between gap-3 p-3 bg-base-200 rounded-lg"
          >
            <.form
              for={task_form(task)}
              id={"task-#{task.id}"}
              phx-change="toggle_complete"
              class="flex items-center gap-3 flex-1 min-w-0"
            >
              <input type="hidden" name="task_id" value={task.id} />
              <.input
                type="checkbox"
                field={task_form(task)[:completed]}
                id={"task-checkbox-#{task.id}"}
              />
              <span class={[
                "text-base truncate",
                task.completed && "line-through text-gray-400 italic"
              ]}>
                {task.title}
              </span>
            </.form>

            <.button
              id={"delete-task-#{task.id}"}
              type="button"
              phx-click="delete"
              phx-value-id={task.id}
              aria-label="Excluir tarefa"
            >
              &times;
            </.button>
          </li>
        </ul>
      </div>
    </Layouts.app>
    """
  end

  # Gera um formulário individual com ID único para o checkbox de cada item da lista,
  # evitando colisão de IDs no DOM e padronizando a chave :task nos parâmetros.
  defp task_form(task) do
    to_form(%{"completed" => task.completed}, as: :task, id: "task-#{task.id}")
  end
end
