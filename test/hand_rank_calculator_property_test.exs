defmodule HandRankCalculatorPropertyTest do
  use ExUnit.Case
  use ExUnitProperties

  alias PokerCalculator.Models.{Hand, Rank, Suits}
  alias PokerCalculator.HandRank
  alias PokerCalculator.HandRankCalculator
  alias PokerCalculator.Support.HandGenerator
  alias PokerCalculator.PropertyTestSupport.{CardsGenerator, CardsEvaluator}

  property "a royal flush is recognised" do
    check all royal_flush <- CardsGenerator.royal_flush_cards(),
              other_cards <- CardsGenerator.other_cards(2, royal_flush),
              max_runs: 10_000 do

      {:ok, hand} = Hand.new(royal_flush ++ other_cards)

      assert HandRankCalculator.calculate_hand_rank(hand) ==
              %HandRank{hand: :royal_flush}
    end
  end

  property "a straight flush is recognised" do
    check all [%{rank: straight_flush_rank, suit: suit} | _] = straight_flush <- CardsGenerator.straight_flush_cards(),
              other_cards <- CardsGenerator.other_cards(2, [CardsGenerator.next_card_in_suit(straight_flush_rank, suit) | straight_flush]),
              max_runs: 10_000 do

      {:ok, hand} = Hand.new(straight_flush ++ other_cards)

      assert HandRankCalculator.calculate_hand_rank(hand) ==
              %HandRank{hand: :straight_flush, ranks: [straight_flush_rank]}
    end
  end

  property "a four-of-a-kind is recognised" do
    check all %{hand: hand, rank: rank, other_cards: other_cards} <- HandGenerator.four_of_a_kind(),
              max_runs: 10_000 do

      assert HandRankCalculator.calculate_hand_rank(hand) ==
              %HandRank{hand: :four_of_a_kind, ranks: [rank], kickers: kickers(other_cards, 1)}
    end
  end

  property "a full house from two three-of-a-kind is recognised" do
    check all first_rank <- member_of(Rank.all()),
              second_rank <- member_of(Rank.all() -- [first_rank]),
              first_three_of_a_kind <- CardsGenerator.three_of_a_kind_cards(first_rank),
              second_three_of_a_kind <- CardsGenerator.three_of_a_kind_cards(second_rank),
              full_house = first_three_of_a_kind ++ second_three_of_a_kind,
              other_cards <- CardsGenerator.other_cards(1, full_house, [first_rank, second_rank]),
              max_runs: 10_000 do

      {:ok, hand} = Hand.new(full_house ++ other_cards)

      expected_ranks = [first_rank, second_rank] |> Enum.sort({:desc, Rank})
      assert HandRankCalculator.calculate_hand_rank(hand) == %HandRank{hand: :full_house, ranks: expected_ranks}
    end
  end

  property "a full house from a three-of-a-kind and a pair is recognised" do
    check all full_house <- CardsGenerator.full_house_cards(),
              [{three_of_a_kind_rank, 3}, {pair_rank, 2}] = full_house |> Enum.frequencies_by(&(&1.rank)) |> Map.to_list() |> Enum.sort_by(fn {_rank, count} -> count end, :desc),
              other_cards <- CardsGenerator.other_cards(2, full_house, [three_of_a_kind_rank, pair_rank])
                             |> filter(fn [%{rank: rank_1}, %{rank: rank_2}] -> rank_1 != rank_2 or Rank.value(rank_1) < Rank.value(pair_rank) end),
              max_runs: 10_000 do

      {:ok, hand} = Hand.new(full_house ++ other_cards)

      assert HandRankCalculator.calculate_hand_rank(hand) == %HandRank{hand: :full_house, ranks: [three_of_a_kind_rank, pair_rank]}
    end
  end

  property "a flush is recognised" do
    check all [%{suit: suit} | _] = flush <- CardsGenerator.flush_cards(),
              other_cards <- CardsGenerator.other_cards(2, flush, [], [suit]),
              max_runs: 10_000 do

      {:ok, hand} = Hand.new(flush ++ other_cards)

      expected_ranks = flush |> Enum.map(&(&1.rank)) |> Enum.sort({:desc, Rank})
      assert HandRankCalculator.calculate_hand_rank(hand) == %HandRank{hand: :flush, ranks: expected_ranks}
    end
  end

  property "a flush of more than five cards is recognised" do
    check all suit <- member_of(Suits.all()),
              flush <- CardsGenerator.flush_cards(suit, 7),
              max_runs: 10_000 do

      {:ok, hand} = Hand.new(flush)

      expected_ranks = flush |> Enum.map(&(&1.rank)) |> Enum.sort({:desc, Rank}) |> Enum.take(5)
      assert HandRankCalculator.calculate_hand_rank(hand) == %HandRank{hand: :flush, ranks: expected_ranks}
    end
  end

  property "a straight is recognised" do
    check all [%{rank: straight_rank} | _] = straight <- CardsGenerator.straight_cards(),
              next_highest_rank = CardsGenerator.next_highest_rank(straight_rank),
              other_cards <- CardsGenerator.other_cards(2, straight)
                             |> filter(fn other_cards -> not CardsEvaluator.flush?(straight ++ other_cards)
                                                         and Enum.all?(other_cards, fn %{rank: rank} -> rank != next_highest_rank end) end, 50),
              max_runs: 10_000 do

      {:ok, hand} = Hand.new(straight ++ other_cards)

      assert HandRankCalculator.calculate_hand_rank(hand) == %HandRank{hand: :straight, ranks: [straight_rank]}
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
