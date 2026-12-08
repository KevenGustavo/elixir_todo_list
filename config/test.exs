import Config

# Banco SQLite isolado para a suíte de testes com Ecto Sandbox
config :elixir_todo_list, ElixirTodoList.Repo,
  database: "elixir_todo_list_test.db",
  pool: Ecto.Adapters.SQL.Sandbox,
  pool_size: 5

# We don't run a server during test. If one is required,
# you can enable the server option below.
config :elixir_todo_list, ElixirTodoListWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "W5I/QYlhJ3JJgSuqk0ku/Juv9AoHk9OkG7333Kl36X8Grn+obCMngHoo+Xzq541s",
  server: false

# In test we don't send emails
config :elixir_todo_list, ElixirTodoList.Mailer, adapter: Swoosh.Adapters.Test

# Disable swoosh api client as it is only required for production adapters
config :swoosh, :api_client, false

# Print only warnings and errors during test
config :logger, level: :warning

# Initialize plugs at runtime for faster test compilation
config :phoenix, :plug_init_mode, :runtime

# Enable helpful, but potentially expensive runtime checks
config :phoenix_live_view,
  enable_expensive_runtime_checks: true
