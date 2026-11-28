defmodule PokerCalculator.PropertyTestSupport.CardsEvaluator do
  alias PokerCalculator.Models.Card

  @straights [
    [:ace, :king, :queen, :jack, :ten],
    [:king, :queen, :jack, :ten, :nine],
    [:queen, :jack, :ten, :nine, :eight],
    [:jack, :ten, :nine, :eight, :seven],
    [:ten, :nine, :eight, :seven, :six],
    [:nine, :eight, :seven, :six, :five],
    [:eight, :seven, :six, :five, :four],
    [:seven, :six, :five, :four, :three],
    [:six, :five, :four, :three, :two],
    [:ace, :five, :four, :three, :two]
  ]

  def flush?(cards) do
    cards
    |> Enum.frequencies_by(&(&1.suit))
    |> Enum.any?(fn {_suit, count} -> count >= 5 end)
  end

  def straight?([]), do: false
  def straight?([%Card{} | _] = cards), do: straight?(cards |> Enum.map(&(&1.rank)))
  def straight?(ranks) do
    unique_ranks = ranks |> Enum.uniq()
    Enum.any?(@straights, fn straight -> Enum.all?(straight, &(&1 in unique_ranks)) end)
  end

  def cards_of_same_rank?(cards) do
    cards
    |> Enum.frequencies_by(&(&1.rank))
    |> Enum.any?(fn {_rank, count} -> count > 1 end)
  end
end
