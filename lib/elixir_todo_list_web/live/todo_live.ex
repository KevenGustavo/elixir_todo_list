defmodule ElixirTodoListWeb.TodoLive do
  @moduledoc """
  LiveView principal da aplicação Todo List integrado à camada de persistência.

  Consome o contexto `ElixirTodoList.Todos` para listar, criar, concluir e excluir
  tarefas no SQLite via Ecto, mantendo a interface reativa sincronizada pelo `socket`
  e formulários orientados a `Ecto.Changeset` com `to_form/1`.
  """

  use ElixirTodoListWeb, :live_view

  # Nota: este alias sombreia o módulo nativo `Task` do Elixir dentro deste arquivo,
  # pois aqui trabalhamos diretamente com o schema Ecto `ElixirTodoList.Task`.
  alias ElixirTodoList.Task
  alias ElixirTodoList.Todos

  # Carrega todas as tarefas persistidas no banco SQLite e inicializa um changeset
  # vazio embrulhado por `to_form/1` para o formulário de criação.
  @impl true
  def mount(_params, _session, socket) do
    tasks = Todos.list_tasks()
    changeset = Todos.change_task(%Task{})

    socket =
      socket
      |> assign(:page_title, "Minha Lista de Tarefas")
      |> assign(:tasks_count, length(tasks))
      |> assign(:completed_count, Enum.count(tasks, & &1.completed))
      |> assign(:form, to_form(changeset))
      |> stream(:tasks, tasks)

    {:ok, socket}
  end

  # Executa validação reativa do changeset durante a digitação (phx-change),
  # definindo `:action` como `:validate` para que os erros sejam exibidos no input.
  @impl true
  def handle_event("validate", %{"task" => task_params}, socket) do
    changeset =
      %Task{}
      |> Todos.change_task(task_params)
      |> Map.put(:action, :validate)

    {:noreply, assign(socket, :form, to_form(changeset))}
  end

  # Persiste a nova tarefa via `Todos.create_task/1`.
  # Como o `socket` é imutável, o resultado do `case` retorna o novo socket
  # com a tarefa inserida no stream e o formulário limpo, ou o changeset com erros.
  @impl true
  def handle_event("save_task", %{"task" => task_params}, socket) do
    case Todos.create_task(task_params) do
      {:ok, new_task} ->
        empty_changeset = Todos.change_task(%Task{})

        socket =
          socket
          |> stream_insert(:tasks, new_task)
          |> update(:tasks_count, &(&1 + 1))
          |> assign(:form, to_form(empty_changeset))
          |> put_flash(:info, "Tarefa salva com sucesso!")

        {:noreply, socket}

      {:error, failed_changeset} ->
        {:noreply, assign(socket, :form, to_form(failed_changeset))}
    end
  end

  # Alterna o estado `completed` de uma tarefa no SQLite via `Todos.toggle_task/2`.
  # O `<.input type="checkbox">` injeta um `<input type="hidden" value="false">`,
  # fazendo com que a chave `"completed"` sempre chegue nos parâmetros; por isso
  # comparamos explicitamente `task_params["completed"] == "true"`.
  @impl true
  def handle_event("toggle_complete", %{"task_id" => id, "task" => task_params}, socket) do
    completed_status = task_params["completed"] == "true"

    case Todos.toggle_task(id, completed_status) do
      {:ok, updated_task} ->
        completed_count = Todos.list_tasks() |> Enum.count(& &1.completed)

        socket =
          socket
          |> stream_insert(:tasks, updated_task)
          |> assign(:completed_count, completed_count)

        {:noreply, socket}

      {:error, _changeset} ->
        {:noreply, put_flash(socket, :error, "Não foi possível atualizar a tarefa.")}
    end
  end

  # Remove uma tarefa do banco via `Todos.delete_task/1` (checagem defensiva com `Repo.get/2`).
  # Atualiza o stream, os contadores e exibe a notificação flash de confirmação.
  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    case Todos.delete_task(id) do
      {:ok, deleted_task} ->
        tasks = Todos.list_tasks()

        socket =
          socket
          |> stream_delete(:tasks, deleted_task)
          |> assign(:tasks_count, length(tasks))
          |> assign(:completed_count, Enum.count(tasks, & &1.completed))
          |> put_flash(:info, "Tarefa removida com sucesso!")

        {:noreply, socket}

      {:error, :not_found} ->
        {:noreply, put_flash(socket, :error, "Tarefa não encontrada.")}

      {:error, _changeset} ->
        {:noreply, put_flash(socket, :error, "Não foi possível remover a tarefa.")}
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
          <div class="flex flex-wrap items-center justify-between gap-3 mb-6">
            <div>
              <h1 id="todo-title" class="text-2xl sm:text-3xl font-bold text-gray-800 tracking-tight">
                Minha Lista de Tarefas
              </h1>
              <p class="text-sm text-gray-500 mt-1">
                Organize suas atividades em tempo real com Phoenix LiveView e SQLite
              </p>
            </div>
            <div class="flex items-center gap-2">
              <span id="tasks-count-badge" class="badge badge-primary badge-outline font-medium">
                {@tasks_count} {if @tasks_count == 1, do: "tarefa", else: "tarefas"}
              </span>
              <span
                :if={@tasks_count > 0}
                id="tasks-completed-badge"
                class="badge badge-success badge-soft font-medium"
              >
                {@completed_count}/{@tasks_count} {if @completed_count == 1,
                  do: "concluída",
                  else: "concluídas"}
              </span>
            </div>
          </div>

          <.form
            for={@form}
            id="task-form"
            phx-change="validate"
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

  # Gera um formulário Ecto individual com ID único por tarefa (`task-<id>`),
  # evitando colisão de IDs de formulário/checkbox dentro da listagem.
  defp task_form(task) do
    task
    |> Todos.change_task()
    |> to_form(id: "task-#{task.id}")
  end
end
