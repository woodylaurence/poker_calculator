defmodule Mix.Tasks.Benchmark do
  @shortdoc "Benchmarks Pokercalculator modules using Benchee"
  @moduledoc """
  Runs performance benchmarks for the poker calculator.

      mix benchmark
  """

  use Mix.Task

  alias PokerCalculator.HandRankCalculator
  alias PokerCalculator.Models.{Deck, Hand}

  @requirements ["app.start"]
  @number_iterations 100_000

  @impl Mix.Task
  def run(_args) do
    hands = Enum.map(1..@number_iterations, fn _ -> random_hand() end) |> List.to_tuple()

    Benchee.run(%{
      "calculate_hand_rank" => &HandRankCalculator.calculate_hand_rank/1},
      before_each: fn _input -> pick_random_hand(hands) end,
      warmup: 1,
      time: 30,
      memory_time: 1,
      max_sample_size: 10_000_000
    )
  end

  defp random_hand() do
    {:ok, cards, _} = Deck.new() |> Deck.take_random_cards(7)
    {:ok, hand} = Hand.new(cards)
    hand
  end

  defp pick_random_hand(hands) do
    index = :rand.uniform(tuple_size(hands)) - 1
    elem(hands, index)
  end
end
