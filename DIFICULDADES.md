# Dificuldades Técnicas e Aprendizados — Todo List (Elixir + Phoenix LiveView)

Registro das principais dificuldades encontradas pela dupla (**Keven Gomes** e **Leonardo Ferreira**) ao longo do desenvolvimento do projeto na disciplina de Programação Funcional (Unidade 3).

---

## 1. Ambiente, Setup e Configuração Inicial

- *(A preencher conforme o avanço das fases de setup, Phoenix 1.8 e controle de versão.)*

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

## 3. Camada Web, LiveView, Eventos e Estilização *(Keven)*

- *(Seção reservada para o registro das dificuldades com LiveView, `to_form/1`, checkboxes, flashes e Tailwind v4 / daisyUI.)*
