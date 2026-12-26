defmodule HandRankCalculatorPropertyTest do
  use ExUnit.Case
  use ExUnitProperties

  alias PokerCalculator.Models.{Rank}
  alias PokerCalculator.HandRank
  alias PokerCalculator.HandRankCalculator
  alias PokerCalculator.Support.HandGenerator

  property "a royal flush is recognised" do
    check all %{hand: hand} <- HandGenerator.royal_flush(),
              max_runs: 10_000 do

      assert HandRankCalculator.calculate_hand_rank(hand) ==
              %HandRank{hand: :royal_flush}
    end
  end

  property "a straight flush is recognised" do
   check all %{hand: hand, rank: rank} <- HandGenerator.straight_flush(),
              max_runs: 10_000 do

      assert HandRankCalculator.calculate_hand_rank(hand) ==
              %HandRank{hand: :straight_flush, ranks: [rank]}
    end
  end

  property "a four-of-a-kind is recognised" do
    check all %{hand: hand, rank: rank} <- HandGenerator.four_of_a_kind(),
              max_runs: 10_000 do

      other_cards = Enum.reject(hand.cards, &(&1.rank == rank))
      assert HandRankCalculator.calculate_hand_rank(hand) ==
              %HandRank{hand: :four_of_a_kind, ranks: [rank], kickers: kickers(other_cards, 1)}
    end
  end

  property "a full house is recognised" do
    check all %{hand: hand, multi_card_rank_frequencies: multi_card_rank_frequencies} <- HandGenerator.full_house(),
              max_runs: 10_000 do

      ranks = Enum.sort_by(multi_card_rank_frequencies, fn {rank, count} -> {count, Rank.value(rank)} end, :desc) |> Enum.map(fn {rank, _} -> rank end) |> Enum.take(2)
      assert HandRankCalculator.calculate_hand_rank(hand) ==
              %HandRank{hand: :full_house, ranks: ranks}
    end
  end

  property "a flush is recognised" do
    check all %{hand: hand, suit: suit} <- HandGenerator.flush(),
              max_runs: 10_000 do

      ranks = Enum.filter(hand.cards, &(&1.suit == suit)) |> Enum.map(&(&1.rank)) |> Enum.sort({:desc, Rank}) |> Enum.take(5)
      assert HandRankCalculator.calculate_hand_rank(hand) == %HandRank{hand: :flush, ranks: ranks}
    end
  end

  property "a straight is recognised" do
    check all %{hand: hand, rank: rank} <- HandGenerator.straight(),
              max_runs: 10_000 do

      assert HandRankCalculator.calculate_hand_rank(hand) ==
              %HandRank{hand: :straight, ranks: [rank]}
    end
  end

  property "a three-of-a-kind is recognised" do
    check all %{hand: hand, rank: rank} <- HandGenerator.three_of_a_kind(),
              max_runs: 10_000 do

      other_cards = Enum.filter(hand.cards, &(&1.rank != rank))
      assert HandRankCalculator.calculate_hand_rank(hand) ==
              %HandRank{hand: :three_of_a_kind, ranks: [rank], kickers: kickers(other_cards, 2)}
    end
  end

  property "a two-pair is recognised" do
    check all %{hand: hand, pair_ranks: pair_ranks} <- HandGenerator.two_pair(),
              max_runs: 10_000 do

      ranks = Enum.sort(pair_ranks, {:desc, Rank}) |> Enum.take(2)
      other_cards = Enum.filter(hand.cards, &(&1.rank not in ranks))
      assert HandRankCalculator.calculate_hand_rank(hand) ==
              %HandRank{hand: :two_pair, ranks: ranks, kickers: kickers(other_cards, 1)}
    end
  end

  property "a pair is recognised" do
    check all %{hand: hand, rank: rank} <- HandGenerator.pair(),
              max_runs: 10_000 do

      other_cards = Enum.filter(hand.cards, &(&1.rank != rank))
      assert HandRankCalculator.calculate_hand_rank(hand) ==
              %HandRank{hand: :pair, ranks: [rank], kickers: kickers(other_cards, 3)}
    end
  end

  property "a high-card is recognised" do
    check all %{hand: hand} <- HandGenerator.high_card(),
              max_runs: 10_000 do

      [high_card_rank | _] = Enum.map(hand.cards, &(&1.rank)) |> Enum.sort({:desc, Rank})
      other_cards = Enum.filter(hand.cards, &(&1.rank != high_card_rank))
      assert HandRankCalculator.calculate_hand_rank(hand) ==
              %HandRank{hand: :high_card, ranks: [high_card_rank], kickers: kickers(other_cards, 4)}
    end
  end

  defp kickers(cards, count), do: cards |> Enum.map(&(&1.rank)) |> Enum.sort({:desc, Rank}) |> Enum.take(count)
end
