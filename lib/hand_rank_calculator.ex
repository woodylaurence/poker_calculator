defmodule PokerCalculator.HandRankCalculator do
  @moduledoc """
  Works out the best poker hand rank, with its kickers, from a hand of exactly seven cards.
  """

  alias PokerCalculator.Models.{Card, Hand}
  alias PokerCalculator.HandRank

  @ace_high_value Card.rank_value(:ace)
  @ace_low_value 1

  @doc """
  Returns the best `HandRank` that can be made from the hand.

  The hand must have exactly seven cards.
  """
  @spec calculate_hand_rank(%Hand{}) :: %HandRank{}
  def calculate_hand_rank(%Hand{cards: cards}) when length(cards) == 7 do
    card_ranks = Enum.map(cards, & &1.rank)

    flush_ranks = find_flush(cards)
    straight_flush_rank_values = flush_ranks && find_straight(flush_ranks)
    straight_rank_values = find_straight(card_ranks)

    cond do
      straight_flush_rank_values  -> straight_flush_rank(straight_flush_rank_values)
      flush_ranks -> flush_rank(flush_ranks)
      straight_rank_values -> straight_rank(straight_rank_values)
      true -> grouped_hand_rank(card_ranks)
    end
  end

  defp find_flush(cards) do
    cards
    |> Enum.group_by(& &1.suit, & &1.rank)
    |> Enum.find_value(fn {_suit, ranks} -> length(ranks) >= 5 && ranks end)
  end

  defp find_straight(card_ranks) do
    card_ranks
    |> Enum.flat_map(&rank_values/1)
    |> Enum.uniq()
    |> Enum.sort(:desc)
    |> Enum.chunk_every(5, 1, :discard)
    |> Enum.find(&straight?/1)
  end

  defp rank_values(:ace), do: [@ace_high_value, @ace_low_value]
  defp rank_values(rank), do: [Card.rank_value(rank)]

  defp straight?([high, _, _, _, low]), do: high == low + 4

  defp grouped_hand_rank(card_ranks) do
    card_ranks
    |> Enum.frequencies()
    |> Enum.map(fn {rank, count} -> {count, rank} end)
    |> Enum.sort_by(fn {count, rank} -> {count, Card.rank_value(rank)} end, :desc)
    |> hand_rank_from_groups()
  end

  defp straight_flush_rank([@ace_high_value | _]), do: HandRank.new(:royal_flush, [])
  defp straight_flush_rank([high | _]), do: HandRank.new(:straight_flush, [Card.value_rank(high)])

  defp flush_rank(flush_ranks), do: HandRank.new(:flush, flush_ranks |> Enum.sort_by(&Card.rank_value/1, :desc) |> Enum.take(5))

  defp straight_rank([high | _]), do: HandRank.new(:straight, [Card.value_rank(high)])

  defp hand_rank_from_groups([{4, quad_rank} | tail]), do: HandRank.new(:four_of_a_kind, [quad_rank | take_kickers(tail, 1)])
  defp hand_rank_from_groups([{3, triple_rank}, {second_count, second_rank} | _]) when second_count >= 2, do: HandRank.new(:full_house, [triple_rank, second_rank])
  defp hand_rank_from_groups([{3, triple_rank} | tail]), do: HandRank.new(:three_of_a_kind, [triple_rank | take_kickers(tail, 2)])
  defp hand_rank_from_groups([{2, higher_pair_rank}, {2, lower_pair_rank} | tail]), do: HandRank.new(:two_pair, [higher_pair_rank, lower_pair_rank | take_kickers(tail, 1)])
  defp hand_rank_from_groups([{2, pair_rank} | tail]), do: HandRank.new(:pair, [pair_rank | take_kickers(tail, 3)])
  defp hand_rank_from_groups(card_groups), do: HandRank.new(:high_card, card_groups |> Enum.map(fn {_count, rank} -> rank end) |> Enum.take(5))

  defp take_kickers(remaining_groups, num_to_take) do
    remaining_groups
    |> Enum.map(fn {_count, rank} -> rank end)
    |> Enum.sort_by(&Card.rank_value/1, :desc)
    |> Enum.take(num_to_take)
  end
end
