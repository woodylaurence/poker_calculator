defmodule PokerCalculator.Models.Rank do
  @ranks_and_values [ace: 14, king: 13, queen: 12, jack: 11, ten: 10, nine: 9, eight: 8, seven: 7, six: 6, five: 5, four: 4, three: 3, two: 2]
  @ranks Keyword.keys(@ranks_and_values)

  def all(), do: @ranks

  def value(rank) when rank in @ranks, do: Keyword.fetch!(@ranks_and_values, rank)

  def compare(rank_1, rank_2) do
    value_1 = value(rank_1)
    value_2 = value(rank_2)

    cond do
      value_1 < value_2 -> :lt
      value_1 > value_2 -> :gt
      true -> :eq
    end
  end
end
