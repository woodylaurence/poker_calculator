defmodule PokerCalculator.Application do
  alias PokerCalculator.CLI

  use Application

  @impl true
  def start(_start_type, _start_args) do
    cli_child = {Task, fn -> CLI.start() end}

    Supervisor.start_link([cli_child], strategy: :one_for_one)
  end
end
