defmodule ElixirTodoListWeb.TodoLive do
  @moduledoc """
  LiveView principal da aplicação Todo List.

  Mantém o estado reativo da lista de tarefas no servidor (dentro do `socket`),
  recebe eventos do navegador via WebSocket e envia apenas as diferenças (diffs)
  de HTML para a interface.
  """

  use ElixirTodoListWeb, :live_view

  # Executado quando o usuário acessa a página (tanto na requisição HTTP inicial
  # quanto ao estabelecer a conexão WebSocket). Sempre retorna a tupla {:ok, socket}.
  @impl true
  def mount(_params, _session, socket) do
    {:ok, assign(socket, :page_title, "Minha Lista de Tarefas")}
  end

  # Renderiza o template HEEx reativo a partir dos assigns atuais do socket.
  # No Phoenix 1.8, o componente <Layouts.app> envolve o conteúdo e gerencia os flashes.
  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div id="todo-app" class="max-w-lg mx-auto mt-10 p-6 bg-base-100 rounded-xl shadow-md">
        <h1 id="todo-title" class="text-2xl font-bold mb-2">Minha Lista de Tarefas</h1>
        <p class="text-sm text-base-content/70">
          Phoenix LiveView conectado com sucesso na rota raiz.
        </p>
      </div>
    </Layouts.app>
    """
  end
end
