# Dificuldades Técnicas e Aprendizados — Todo List (Elixir + Phoenix LiveView)

Registro das principais dificuldades encontradas pela dupla (**Keven Gomes** e **Leonardo Ferreira**) ao longo do desenvolvimento do projeto na disciplina de Programação Funcional (Unidade 3).

---

## 1. Ambiente, Setup e Configuração Inicial

### 1.1. Compatibilidade de versões (OTP, Elixir e Phoenix 1.8)

**Problema:** Diferenças entre guias antigos (Phoenix 1.7) e o ecossistema atual do Phoenix 1.8 geram divergências de estrutura de layout, formulários e configuração do Tailwind.

**Solução:** Padronizamos o ambiente da dupla com **Erlang/OTP 26.2.2**, **Elixir 1.17.2** e gerador **`phx_new 1.8.1`** usando o instalador oficial da linguagem.

**Aprendizado:** Fixar as versões de runtime e framework desde a Fase 0 evita erros de compilação e diferenças entre as máquinas da dupla.

### 1.2. Higiene do `.gitignore` após `mix phx.new` e arquivos WAL do SQLite

**Problema:** Ao gerar o esqueleto com `mix phx.new . --no-ecto`, o gerador sobrescreve o `.gitignore` inicial. Além disso, o adaptador `ecto_sqlite3` cria arquivos auxiliares `*.db-shm` e `*.db-wal` além do `.db` principal.

**Solução:** Reaplicamos imediatamente os três padrões do SQLite (`*.db`, `*.db-shm`, `*.db-wal`) no `.gitignore` antes de commitar o esqueleto, garantindo que o banco local nunca seja versionado.

**Aprendizado:** Conferir `git status` após geradores automáticos e conhecer os arquivos temporários do driver SQLite evita poluir o histórico do repositório.

### 1.3. Isolamento do banco de dados na suíte de testes

**Problema:** Ao integrar o Ecto aos testes do `TodoLive`, os testes inicialmente compartilhavam o mesmo banco de desenvolvimento e chegaram a registrar erro de `database is locked` no SQLite logo após as migrations.

**Solução:** Configuramos `elixir_todo_list_test.db` com `Ecto.Adapters.SQL.Sandbox` e `pool_size: 5` em `config/test.exs`, além dos aliases `ecto.setup` e `test` no `mix.exs`.

**Aprendizado:** Isolar o banco de testes via Sandbox do Ecto mantém os testes rápidos, determinísticos e sem interferir nos dados salvos durante o uso local da aplicação.

---


## 2. Camada de Dados, Ecto e Persistência SQLite (Leonardo)

### 2.1. Instalação das dependências do SQLite

**Problema:** Durante a execução de `mix deps.get`, ocorreu um timeout no download do pacote `exqlite`, responsável pela integração com SQLite.

**Solução:** Reexecutamos o comando aumentando o timeout e reduzindo a concorrência das requisições. Posteriormente, o projeto compilou corretamente com `mix compile`.

**Aprendizado:** O gerenciador Hex depende da disponibilidade da rede para baixar os pacotes, e uma falha de download não significa necessariamente um erro no código.

### 2.2. Configuração do Ecto.Repo

**Problema:** Durante a preparação do primeiro commit, o Git informou que `lib/elixir_todo_list/repo.ex` não existia. Também identificamos que a configuração do banco ainda não havia sido adicionada ao `config/config.exs`.

**Solução:** Criamos o módulo `ElixirTodoList.Repo`, configuramos o adaptador `Ecto.Adapters.SQLite3` e registramos o Repo na árvore de supervisão da aplicação.

**Aprendizado:** O Repo precisa estar corretamente definido, configurado e supervisionado para disponibilizar o acesso ao banco de dados.

### 2.3. Migrations, Schema e Changesets

A implementação da persistência exigiu compreender a separação de responsabilidades do Ecto:

- **Migration:** cria e modifica a estrutura física da tabela `tasks`.
- **Schema:** representa os registros da tabela como estruturas Elixir.
- **Changeset:** converte e valida os dados antes da persistência.
- **Repo:** executa as operações no SQLite.

Utilizamos `cast/3` e `validate_required/2` para impedir a criação de tarefas sem título.

**Aprendizado:** Separar a estrutura do banco das regras de validação facilita a organização e a manutenção do projeto.

### 2.4. Implementação do CRUD no contexto Todos

Criamos o contexto `ElixirTodoList.Todos`, encapsulando as funções de listagem, criação, exclusão e alteração do estado de conclusão das tarefas.

Utilizamos o operador pipe (`|>`), pattern matching com `case` e retornos explícitos como `{:ok, task}` e `{:error, changeset}`.

Na exclusão, utilizamos `Repo.get/2` para tratar tarefas inexistentes com `{:error, :not_found}`.

**Aprendizado:** Centralizar as operações no contexto permite que o Phoenix LiveView utilize a camada de dados sem acessar diretamente os detalhes do banco.

### 2.5. Persistência após reinicialização

Validamos as operações pelo console interativo `iex -S mix`, criando, consultando, atualizando e excluindo tarefas.

Após reiniciar o console, verificamos que as tarefas não excluídas continuavam armazenadas no SQLite.

**Aprendizado:** Diferentemente do armazenamento temporário em memória, a persistência em banco mantém os dados mesmo após o encerramento da aplicação.


---

## 3. Camada Web, LiveView, Eventos e Estilização (Keven)

### 3.1. A pegadinha do checkbox HTML no LiveView (`toggle_complete`)

**Problema:** O componente `<.input type="checkbox">` do Phoenix gera automaticamente um `<input type="hidden" value="false">` com o mesmo `name` antes do checkbox real. Por isso, a chave `"completed"` sempre chega nos parâmetros do `handle_event/3` — verificar apenas `Map.has_key?/2` impediria desmarcar tarefas concluídas.

**Solução:** Comparamos explicitamente o valor recebido (`task_params["completed"] == "true"`) e passamos esse booleano para `Todos.toggle_task/2`, garantindo funcionamento nos dois sentidos (marcar e desmarcar).

**Aprendizado:** Entender o HTML gerado pelos componentes do `CoreComponents` evita bugs sutis de estado em eventos `phx-change`.

### 3.2. IDs únicos por item e conflito de `name="id"` em formulários

**Problema:** Dentro da listagem de tarefas, cada item precisa de seu próprio formulário de checkbox; sem IDs distintos, o LiveView perde o rastreamento dos elementos no DOM. Além disso, ao incluir um campo oculto `<input type="hidden" name="id" ...>`, o compilador do LiveView emitiu aviso porque `name="id"` sobrescreve o atributo `id` do elemento `<form>` no navegador.

**Solução:** Criamos um formulário individual por tarefa com `Todos.change_task(task) |> to_form(id: "task-#{task.id}")` e renomeamos o campo oculto para `name="task_id"`.

**Aprendizado:** Manter o compilador com `--warning-as-errors` (`mix precommit`) captura problemas de DOM do LiveView antes mesmo de irem para o navegador.

### 3.3. Imutabilidade do `socket`, LiveView Streams e `<Layouts.app>`

**Problema:** No modelo funcional do Elixir, o `socket` é imutável — esquecer de retornar o `socket` transformado em qualquer ramo do `case` faz a tela não refletir a alteração. Além disso, coleções renderizadas com `stream/3` não são enumeráveis para contagem direta, e no Phoenix 1.8 as mensagens de `put_flash/3` só aparecem quando o template está envolvido por `<Layouts.app flash={@flash}>`.

**Solução:** Estruturamos cada `handle_event/3` com `case` retornando o novo `socket` atualizado via pipe (`|>`), mantivemos os contadores (`:tasks_count` e `:completed_count`) em assigns dedicados e padronizamos o envelope `<Layouts.app flash={@flash}>` desde o início.

**Aprendizado:** Respeitar a imutabilidade e o ciclo de vida do LiveView torna o fluxo de dados previsível e elimina a necessidade de estado duplicado no cliente.

### 3.4. Shadowing do módulo `Task` do Elixir

**Problema:** Ao fazer `alias ElixirTodoList.Task` dentro do `TodoLive` e do contexto `Todos`, o nome curto `Task` passa a referenciar o nosso schema Ecto, ocultando o módulo nativo `Elixir.Task` (usado para concorrência assíncrona).

**Solução:** Documentamos explicitamente o comportamento no módulo e mantemos claro que, caso precisemos da biblioteca padrão no mesmo arquivo, devemos usar `Elixir.Task`.

**Aprendizado:** Compreender regras de `alias` e escopo léxico em Elixir previne conflitos silenciosos com módulos da biblioteca padrão.

### 3.5. Phoenix 1.8, Tailwind CSS v4 e contraste do tema DaisyUI

**Problema:** Diferente do Phoenix 1.7, o Phoenix 1.8 não utiliza `assets/tailwind.config.js`, centralizando Tailwind v4 e temas DaisyUI em `assets/css/app.css`. Além disso, quando o sistema operacional estava em modo escuro, o tema automático criava contraste ruim com o cartão principal (`bg-white`).

**Solução:** Definimos `<body data-theme="light">` em `lib/elixir_todo_list_web/components/layouts/root.html.heex` e aplicamos as classes utilitárias do Tailwind v4 com componentes DaisyUI (`card`, `badge`, `checkbox`, `btn`) e destaque riscado/itálico (`line-through text-gray-400 italic`) nas tarefas concluídas.

**Aprendizado:** Alinhar o tema ativo do DaisyUI com as cores escolhidas para os cartões garante consistência visual em qualquer sistema operacional.
