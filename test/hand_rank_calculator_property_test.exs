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
    check all %{hand: hand, rank: rank, other_cards: other_cards} <- HandGenerator.four_of_a_kind(),
              max_runs: 10_000 do

      assert HandRankCalculator.calculate_hand_rank(hand) ==
              %HandRank{hand: :four_of_a_kind, ranks: [rank], kickers: kickers(other_cards, 1)}
    end
  end

  property "a full house is recognised" do
    check all %{hand: hand, ranks: ranks} <- HandGenerator.full_house(),
              max_runs: 10_000 do
      assert HandRankCalculator.calculate_hand_rank(hand) ==
              %HandRank{hand: :full_house, ranks: ranks}
    end
  end

  property "a flush is recognised" do
    check all %{hand: hand, ranks: ranks} <- HandGenerator.flush(),
              max_runs: 10_000 do

      assert HandRankCalculator.calculate_hand_rank(hand) ==
              %HandRank{hand: :flush, ranks: ranks}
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
    check all %{hand: hand, rank: rank, other_cards: other_cards} <- HandGenerator.three_of_a_kind(),
              max_runs: 10_000 do

      assert HandRankCalculator.calculate_hand_rank(hand) ==
              %HandRank{hand: :three_of_a_kind, ranks: [rank], kickers: kickers(other_cards, 2)}
    end
  end

  property "a two-pair is recognised" do
    check all %{hand: hand, pair_ranks: pair_ranks, other_cards: other_cards} <- HandGenerator.two_pair(),
              max_runs: 10_000 do

      assert HandRankCalculator.calculate_hand_rank(hand) ==
              %HandRank{hand: :two_pair, ranks: pair_ranks, kickers: kickers(other_cards, 1)}
    end
  end

  property "a pair is recognised" do
    check all %{hand: hand, rank: rank, other_cards: other_cards} <- HandGenerator.pair(),
              max_runs: 10_000 do

      assert HandRankCalculator.calculate_hand_rank(hand) ==
              %HandRank{hand: :pair, ranks: [rank], kickers: kickers(other_cards, 3)}
    end
  end

  property "a high-card is recognised" do
    check all %{hand: hand, rank: high_rank, other_cards: other_cards} <- HandGenerator.high_card(),
              max_runs: 10_000 do

      assert HandRankCalculator.calculate_hand_rank(hand) ==
              %HandRank{hand: :high_card, ranks: [high_rank], kickers: kickers(other_cards, 4)}
    end
  end

  defp kickers(cards, count), do: cards |> Enum.map(&(&1.rank)) |> Enum.sort({:desc, Rank}) |> Enum.take(count)
end
