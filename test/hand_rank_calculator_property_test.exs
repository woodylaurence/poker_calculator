defmodule HandRankCalculatorPropertyTest do
  use ExUnit.Case
  use ExUnitProperties

  alias PokerCalculator.Models.Card
  alias PokerCalculator.Models.Hand
  alias PokerCalculator.HandRank
  alias PokerCalculator.HandRankCalculator

  @all_cards for rank <- Card.ranks(), suit <- Card.suits(), do: Card.new(rank, suit)

  property "a royal flush is recognised" do
    check all suit <- member_of(Card.suits()),
              royal_flush = straight_cards(:ace, List.duplicate(suit, 5)),
              other_cards <- other_cards(2, royal_flush),
              max_runs: 10_000 do

      {:ok, hand} = Hand.new(royal_flush ++ other_cards)

      assert HandRankCalculator.calculate_hand_rank(hand) ==
              %HandRank{rank: :royal_flush, kickers: []}
    end
  end

  property "a straight flush is recognised" do
    check all suit <- member_of(Card.suits()),
              straight_flush_rank <- member_of(Card.ranks() -- [:ace, :four, :three, :two]),
              straight_flush = straight_cards(straight_flush_rank, List.duplicate(suit, 5)),
              other_cards <- other_cards(2, [next_card_in_suit(straight_flush_rank, suit) | straight_flush]),
              max_runs: 10_000 do

      {:ok, hand} = Hand.new(straight_flush ++ other_cards)

      assert HandRankCalculator.calculate_hand_rank(hand) ==
              %HandRank{rank: :straight_flush, kickers: [straight_flush_rank]}
    end
  end

  property "a four-of-a-kind is recognised" do
    check all rank <- member_of(Card.ranks()),
              four_of_a_kind <- cards_of_rank(rank, 4),
              other_cards <- other_cards(3, four_of_a_kind),
              max_runs: 10_000 do

      {:ok, hand} = Hand.new(four_of_a_kind ++ other_cards)
      kicker_rank = other_cards |> Enum.map(& &1.rank) |> Enum.sort_by(&Card.rank_value/1, :desc) |> Enum.at(0)

      assert HandRankCalculator.calculate_hand_rank(hand) ==
              %HandRank{rank: :four_of_a_kind, kickers: [rank, kicker_rank]}
    end
  end

  property "a full house from two three-of-a-kind is recognised" do
    check all first_rank <- member_of(Card.ranks()),
              second_rank <- member_of(Card.ranks() -- [first_rank]),
              first_three_of_a_kind <- cards_of_rank(first_rank, 3),
              second_three_of_a_kind <- cards_of_rank(second_rank, 3),
              full_house = first_three_of_a_kind ++ second_three_of_a_kind,
              other_cards <- other_cards(1, full_house, [first_rank, second_rank]),
              max_runs: 10_000 do

      {:ok, hand} = Hand.new(full_house ++ other_cards)

      expected_kickers = [first_rank, second_rank] |> Enum.sort_by(&Card.rank_value/1, :desc)
      assert HandRankCalculator.calculate_hand_rank(hand) == %HandRank{rank: :full_house, kickers: expected_kickers}
    end
  end

  property "a full house from a three-of-a-kind and a pair is recognised" do
    check all three_of_a_kind_rank <- member_of(Card.ranks()),
              pair_rank <- member_of(Card.ranks() -- [three_of_a_kind_rank]),
              three_of_a_kind <- cards_of_rank(three_of_a_kind_rank, 3),
              pair <- cards_of_rank(pair_rank, 2),
              full_house = three_of_a_kind ++ pair,
              [other_card_1, other_card_2] = other_cards <- other_cards(2, full_house, [three_of_a_kind_rank, pair_rank]),
              not (other_card_1.rank == other_card_2.rank and Card.rank_value(other_card_1) > Card.rank_value(pair_rank)),
              max_runs: 10_000 do

      {:ok, hand} = Hand.new(full_house ++ other_cards)

      assert HandRankCalculator.calculate_hand_rank(hand) == %HandRank{rank: :full_house, kickers: [three_of_a_kind_rank, pair_rank]}
    end
  end

  # property "the order of the cards never changes the hand rank" do
  #   check all cards <- uniq_list_of(member_of(@all_cards), length: 7),
  #             reordered <- shuffled(cards),
  #             max_runs: 100_000 do
  #     {:ok, hand} = Hand.new(cards)
  #     {:ok, reordered_hand} = Hand.new(reordered)

  #     assert HandRankCalculator.calculate_hand_rank(reordered_hand) ==
  #             HandRankCalculator.calculate_hand_rank(hand)
  #   end
  # end

  defp shuffled(list) do
    gen all keys <- list_of(integer(), length: length(list)) do
      keys
      |> Enum.zip(list)
      |> Enum.sort_by(fn {key, _} -> key end)
      |> Enum.map(fn {_, item} -> item end)
    end
  end

  defp cards_of_rank(rank, num) do
    gen all suits <- uniq_list_of(member_of(Card.suits()), length: num, max_tries: 50) do
      Enum.map(suits, &Card.new(rank, &1))
    end
  end

  defp other_cards(number, excluded_cards, excluded_ranks \\ [], excluded_suits \\ []) do
    @all_cards
    |> Enum.reject(&(&1 in excluded_cards or &1.rank in excluded_ranks or &1.suit in excluded_suits))
    |> member_of()
    |> uniq_list_of(length: number)
  end

  defp straight_cards(:five, suits) when length(suits) == 5, do: [:five, :four, :three, :two, :ace] |> Enum.zip_with(suits, &Card.new/2)
  defp straight_cards(high_rank, suits) when high_rank in [:ace, :king, :queen, :jack, :ten, :nine, :eight, :seven, :six]
                                        and length(suits) == 5 do
    Card.ranks()
    |> Enum.drop_while(&(&1 != high_rank))
    |> Enum.take(5)
    |> Enum.zip_with(suits, &Card.new/2)
  end



  defp next_card_in_suit(rank, suit) when rank != :ace, do: rank |> Card.rank_value() |> Kernel.+(1) |> Card.value_rank() |> Card.new(suit)
end
