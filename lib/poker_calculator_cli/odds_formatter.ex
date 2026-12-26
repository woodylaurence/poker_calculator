defmodule PokerCalculatorCLI.OddsFormatter do
  alias PokerCalculator.SimulationStatistics

  def display(%SimulationStatistics{result_odds: result_odds, hand_odds: hand_odds}) do
    [:win, :draw, :loss]
    |> Enum.map(fn result -> [result, Map.fetch!(result_odds, result)] end)
    |> Enum.map(fn [result, odds] -> [result | format_odds(odds)] end)
    |> TableRex.Table.new(["Result", "Odds", "Error"], "Result Odds")
    |> TableRex.Table.render!(horizontal_style: :all)
    |> IO.puts()


    [:royal_flush, :straight_flush, :four_of_a_kind, :full_house, :flush, :straight, :three_of_a_kind, :two_pair, :pair, :high_card]
    |> Enum.map(fn result -> [result, Map.get(hand_odds, result, nil)] end)
    |> Enum.map(fn [result, odds] -> [result | format_odds(odds)] end)
    |> TableRex.Table.new(["Hand", "Odds", "Error"], "Hand Odds")
    |> TableRex.Table.render!(horizontal_style: :all)
    |> IO.puts()
  end

  defp format_odds(nil), do: ["0%", "N/A"]
  defp format_odds({percentage, confidence}) do
      ["#{Float.round(percentage * 100, 3)}%", "± #{Float.round(confidence * 100, 3)}%"]
  end
end
