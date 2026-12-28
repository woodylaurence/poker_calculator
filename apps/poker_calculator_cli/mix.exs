defmodule PokerCalculatorCLI.MixProject do
  use Mix.Project

  def project do
    [
      app: :poker_calculator_cli,
      version: "0.1.0",
      elixir: "~> 1.20",
      build_path: "../../_build",
      deps_path: "../../deps",
      lockfile: "../../mix.lock",
      start_permanent: Mix.env() == :prod,
      escript: [main_module: PokerCalculatorCLI],
      deps: deps()
    ]
  end

  def application do
    [
      extra_applications: [:logger],

    ]
  end

  defp deps do
    [
      {:poker_calculator, in_umbrella: true},
      {:table_rex, "~> 4.1"}
    ]
  end
end
