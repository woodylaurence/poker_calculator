defmodule Mix.Tasks.Benchmark do
  @shortdoc "Benchmarks Pokercalculator modules using Benchee"
  @moduledoc """
  Runs performance benchmarks for the poker calculator.

      mix benchmark
  """

  use Mix.Task

  alias PokerCalculator.HandRankCalculator
  alias PokerCalculator.Support.HandGenerator
  alias PokerCalculator.Models.{Deck, Hand}

  @requirements ["app.start"]
  @number_iterations 100_000

  @impl Mix.Task
  def run(_args) do
    all_hands = Enum.map(1..@number_iterations, fn _ -> random_hand() end) |> List.to_tuple()

    inputs = [
      {"all hands", all_hands},
      {"royal flush", hand_from_generator(HandGenerator.royal_flush(), 1000)},
      {"straight flush", hand_from_generator(HandGenerator.straight_flush(), 1000)},
      {"four of a kind", hand_from_generator(HandGenerator.four_of_a_kind(), 1000)},
      {"full house", hand_from_generator(HandGenerator.full_house(), 1000)},
      {"flush", hand_from_generator(HandGenerator.flush(), 1000)},
      {"straight", hand_from_generator(HandGenerator.straight(), 1000)},
      {"three of a kind", hand_from_generator(HandGenerator.three_of_a_kind(), 1000)},
      {"two pair", hand_from_generator(HandGenerator.two_pair(), 1000)},
      {"pair", hand_from_generator(HandGenerator.pair(), 1000)},
      {"high card", hand_from_generator(HandGenerator.high_card(), 1000)}
    ]

    config = [
      inputs: inputs,
      before_each: fn hands -> pick_random_hand(hands) end,
      warmup: 1,
      time: 10,
      memory_time: 1,
      max_sample_size: 1_000_000,
      print: [configuration: false, fast_warning: false],
      formatters: [PokerCalculator.Bench.SummaryTable]
    ]

    config
    |> Benchee.init()
    |> Benchee.system()
    |> Benchee.benchmark("calculate_hand_rank", &HandRankCalculator.calculate_hand_rank/1)
    |> Benchee.collect()
    |> trim_samples_above_percentile(99.9)
    |> Benchee.statistics()
    |> Benchee.relative_statistics()
    |> Benchee.Formatter.output()
  end

  defp trim_samples_above_percentile(suite, percentile) do
    scenarios = Enum.map(suite.scenarios, fn scenario -> update_in(scenario.run_time_data.samples, &samples_below_percentile(&1, percentile)) end)
    %{suite | scenarios: scenarios}
  end

  defp samples_below_percentile(samples, percentile) do
    %{^percentile => cutoff} = Statistex.percentiles(samples, [percentile])
    Enum.reject(samples, &(&1 > cutoff))
  end

  defp random_hand() do
    {:ok, cards, _} = Deck.new() |> Deck.take_random_cards(7)
    {:ok, hand} = Hand.new(cards)
    hand
  end

  defp hand_from_generator(generator, count) do
    generator
    |> Enum.take(count)
    |> Enum.map(fn %{hand: hand} -> hand end)
    |> List.to_tuple()
  end

  defp pick_random_hand(hands) do
    index = :rand.uniform(tuple_size(hands)) - 1
    elem(hands, index)
  end
end
