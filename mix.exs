defmodule PokerCalculator.MixProject do
  use Mix.Project

  def project do
    [
      app: :application,
      version: "0.1.0",
      elixir: "~> 1.20",
      start_permanent: Mix.env() == :prod,
      elixirc_paths: elixirc_paths(Mix.env()),
      deps: deps()
    ]
  end

  def application do
    [
      extra_applications: [:logger],
      mod: {PokerCalculator.Application, []}
    ]
  end

  defp elixirc_paths(env) when env in [:dev, :test], do: ["lib", "bench", "support"]
    defp elixirc_paths(_), do: ["lib"]

  defp deps do
    [
      {:stream_data, "~> 1.4", only: [:dev, :test]},
      {:benchee, "~> 1.5", only: [:dev, :test]},
      {:benchee_html, "~> 1.0", only: [:dev, :test]},
      {:statistex, "~> 1.1", only: [:dev, :test]},
      {:table_rex, "~> 4.1"}
    ]
  end
end
