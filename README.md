# Todo List — Elixir & Phoenix LiveView

> **Vídeo de Apresentação:** [Inserir link do vídeo (YouTube / Google Drive) após a gravação]

Aplicação web de lista de tarefas (**Todo List**) desenvolvida para a disciplina de **Programação Funcional (Unidade 3)** utilizando **Elixir**, **Phoenix LiveView**, **Ecto**, **SQLite** e **Tailwind CSS v4 + DaisyUI**.

---

## Integrantes

- **Keven Gomes**
- **Leonardo Ferreira**

---

## Referência do Tutorial

Este projeto segue a construção incremental proposta no tutorial oficial:

- [Elixir e Phoenix LiveView: Construindo uma Aplicação Todo List do Zero (LambdaGEO)](https://lambdageo-edu.github.io/lambdageo-tutorials/elixir/)

---

## Sobre a Aplicação

A aplicação implementa um gerenciador de tarefas interativo com atualização em tempo real usando o modelo de **estado no servidor** do **Phoenix LiveView**. Em vez de manter um backend REST separado de um frontend SPA em JavaScript, toda a interface é renderizada via templates **HEEx** e sincronizada por **WebSocket** com envio apenas das diferenças (*diffs*) de HTML.

### Principais Funcionalidades

- **Listagem reativa** de tarefas com estado vazio e contador dinâmico.
- **Criação de tarefas** via formulário controlado (`to_form/1`) com validação contra títulos em branco (`can't be blank`) e notificação *flash*.
- **Conclusão de tarefas (Toggle)** por meio de checkbox individual por item, aplicando estilo riscado e itálico às tarefas concluídas.
- **Exclusão de tarefas** com atualização imediata da lista e confirmação *flash*.
- **Interface estilizada** em tema claro (`data-theme="light"`) com **Tailwind CSS v4** e **DaisyUI**.
- **Persistência em disco** com **Ecto** e **SQLite** (`elixir_todo_list.db`), preservando tarefas e estados entre reinicializações do servidor.

### Tecnologias Utilizadas

- **Elixir 1.17+** / **Erlang/OTP 26+** (BEAM VM)
- **Phoenix 1.8** e **Phoenix LiveView 1.1**
- **Ecto** + **ecto_sqlite3** (SQLite)
- **Tailwind CSS v4** e **DaisyUI** (configurados em `assets/css/app.css`)

---

## Estrutura do Projeto

- `lib/elixir_todo_list/`: camada de domínio e persistência (árvore de supervisão OTP em `application.ex`, `Repo`, schema `Task` com `changeset/2` e contexto `Todos`).
- `lib/elixir_todo_list_web/`: camada web (`router.ex`, `live/todo_live.ex`, layouts e componentes reutilizáveis).
- `priv/repo/migrations/`: migrations SQLite gerenciadas pelo Ecto.
- `assets/css/app.css`: configuração do Tailwind CSS v4 e temas do DaisyUI.
- `test/`: testes automatizados da aplicação e do LiveView.
- `DIFICULDADES.md`: registro das principais dificuldades técnicas enfrentadas durante o desenvolvimento.

---

## Pré-requisitos

Antes de rodar o projeto localmente, certifique-se de ter instalado:

- **Erlang/OTP 26+** (recomendado `26.2.2`)
- **Elixir 1.17+** (recomendado `1.17.2`)
- **Hex** (`mix local.hex`)
- **Git**
- **Linux (opcional, recomendado para live-reload):** `inotify-tools` (`sudo apt install -y inotify-tools`)
- **Node.js:** opcional no Phoenix 1.8 (os binários standalone do Tailwind e esbuild são gerenciados automaticamente pelo Mix)

---

## Como Executar Localmente

### 1. Clonar o repositório

```bash
git clone https://github.com/KevenGustavo/elixir_todo_list.git
cd elixir_todo_list
```

### 2. Instalar dependências e preparar os assets

```bash
mix deps.get
mix assets.setup
```

*(Alternativamente, você pode usar `mix setup` para baixar dependências, configurar e compilar os assets.)*

### 3. Criar e migrar o banco de dados SQLite

```bash
mix ecto.create
mix ecto.migrate
```

*(Caso o alias `ecto.setup` esteja configurado, `mix ecto.setup` executa criação e migrations em um único passo.)*

### 4. Iniciar o servidor Phoenix

```bash
mix phx.server
```

Ou, se preferir iniciar junto com o console interativo do Elixir (IEx):

```bash
iex -S mix phx.server
```

Acesse a aplicação no navegador em:

- **http://localhost:4000**

---

## Executando os Testes

Para rodar a suíte de testes automatizados:

```bash
mix test
```

Para rodar todas as verificações do projeto (compilação sem avisos, formatação e testes):

```bash
mix precommit
```
