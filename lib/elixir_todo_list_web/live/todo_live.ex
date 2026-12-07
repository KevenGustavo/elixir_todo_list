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
      <div
        id="todo-app"
        class="card max-w-xl mx-auto mt-6 bg-white border border-base-300 shadow-lg rounded-2xl"
      >
        <div class="card-body p-6 sm:p-8">
          <div class="flex items-center justify-between gap-3 mb-6">
            <div>
              <h1 id="todo-title" class="text-2xl sm:text-3xl font-bold text-gray-800 tracking-tight">
                Minha Lista de Tarefas
              </h1>
              <p class="text-sm text-gray-500 mt-1">
                Organize suas atividades em tempo real com Phoenix LiveView
              </p>
            </div>
            <span class="badge badge-primary badge-outline font-medium">
              {map_size(@tasks_by_id)} {if map_size(@tasks_by_id) == 1, do: "tarefa", else: "tarefas"}
            </span>
          </div>

          <.form
            for={@form}
            id="task-form"
            phx-change="update_form"
            phx-submit="save_task"
            class="flex flex-col sm:flex-row gap-2 items-stretch sm:items-start mb-6"
          >
            <div class="flex-1">
              <.input
                field={@form[:title]}
                type="text"
                placeholder="O que precisa ser feito?"
                autocomplete="off"
                class="input input-bordered w-full bg-base-100 focus:input-primary transition-colors"
              />
            </div>
            <.button
              id="save-task-btn"
              type="submit"
              variant="primary"
              class="btn btn-primary sm:mt-0.5 shadow-sm hover:shadow transition-all"
            >
              <.icon name="hero-plus" class="size-4" /> Adicionar Tarefa
            </.button>
          </.form>

          <ul id="tasks-list" phx-update="stream" class="space-y-2.5">
            <li
              id="tasks-empty-state"
              class="hidden only:flex flex-col items-center justify-center text-center py-10 px-4 border border-dashed border-base-300 rounded-xl bg-base-200/40"
            >
              <.icon name="hero-clipboard-document-check" class="size-8 text-gray-400 mb-2" />
              <p class="text-sm font-medium text-gray-500">Nenhuma tarefa cadastrada ainda.</p>
              <p class="text-xs text-gray-400 mt-0.5">
                Adicione sua primeira tarefa acima para começar.
              </p>
            </li>

            <li
              :for={{dom_id, task} <- @streams.tasks}
              id={dom_id}
              class="group flex items-center justify-between gap-3 px-4 py-3 bg-base-100 border border-base-200 rounded-xl shadow-xs hover:border-primary/30 hover:shadow-sm transition-all"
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
                  class="checkbox checkbox-primary checkbox-sm transition-transform active:scale-95"
                />
                <span class={[
                  "text-base transition-colors truncate",
                  if(task.completed,
                    do: "line-through text-gray-400 italic",
                    else: "text-gray-700 font-medium"
                  )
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
                class="btn btn-ghost btn-sm btn-circle text-error/70 hover:text-error hover:bg-error/10 transition-colors"
              >
                &times;
              </.button>
            </li>
          </ul>
        </div>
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
