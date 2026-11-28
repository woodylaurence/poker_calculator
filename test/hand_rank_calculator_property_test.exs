defmodule HandRankCalculatorPropertyTest do
  use ExUnit.Case
  use ExUnitProperties

  alias PokerCalculator.Models.{Card, Hand}
  alias PokerCalculator.HandRank
  alias PokerCalculator.HandRankCalculator
  alias PokerCalculator.PropertyTestSupport.{CardsGenerator, CardsEvaluator}

  property "a royal flush is recognised" do
    check all royal_flush <- CardsGenerator.royal_flush_cards(),
              other_cards <- CardsGenerator.other_cards(2, royal_flush),
              max_runs: 10_000 do

      {:ok, hand} = Hand.new(royal_flush ++ other_cards)

      assert HandRankCalculator.calculate_hand_rank(hand) ==
              %HandRank{rank: :royal_flush, kickers: []}
    end
  end

  property "a straight flush is recognised" do
    check all [%{rank: straight_flush_rank, suit: suit} | _] = straight_flush <- CardsGenerator.straight_flush_cards(),
              other_cards <- CardsGenerator.other_cards(2, [CardsGenerator.next_card_in_suit(straight_flush_rank, suit) | straight_flush]),
              max_runs: 10_000 do

      {:ok, hand} = Hand.new(straight_flush ++ other_cards)

      assert HandRankCalculator.calculate_hand_rank(hand) ==
              %HandRank{rank: :straight_flush, kickers: [straight_flush_rank]}
    end
  end

  property "a four-of-a-kind is recognised" do
    check all [%{rank: rank} | _] = four_of_a_kind <- CardsGenerator.four_of_a_kind_cards(),
              other_cards <- CardsGenerator.other_cards(3, four_of_a_kind),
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
              first_three_of_a_kind <- CardsGenerator.three_of_a_kind_cards(first_rank),
              second_three_of_a_kind <- CardsGenerator.three_of_a_kind_cards(second_rank),
              full_house = first_three_of_a_kind ++ second_three_of_a_kind,
              other_cards <- CardsGenerator.other_cards(1, full_house, [first_rank, second_rank]),
              max_runs: 10_000 do

      {:ok, hand} = Hand.new(full_house ++ other_cards)

      expected_kickers = [first_rank, second_rank] |> Enum.sort_by(&Card.rank_value/1, :desc)
      assert HandRankCalculator.calculate_hand_rank(hand) == %HandRank{rank: :full_house, kickers: expected_kickers}
    end
  end

  property "a full house from a three-of-a-kind and a pair is recognised" do
    check all full_house <- CardsGenerator.full_house_cards(),
              [{three_of_a_kind_rank, 3}, {pair_rank, 2}] = full_house |> Enum.frequencies_by(&(&1.rank)) |> Map.to_list() |> Enum.sort_by(fn {_rank, count} -> count end, :desc),
              other_cards <- CardsGenerator.other_cards(2, full_house, [three_of_a_kind_rank, pair_rank])
                             |> filter(fn [%{rank: rank_1}, %{rank: rank_2}] -> rank_1 != rank_2 or Card.rank_value(rank_1) < Card.rank_value(pair_rank) end),
              max_runs: 10_000 do

      {:ok, hand} = Hand.new(full_house ++ other_cards)

      assert HandRankCalculator.calculate_hand_rank(hand) == %HandRank{rank: :full_house, kickers: [three_of_a_kind_rank, pair_rank]}
    end
  end

  property "a flush is recognised" do
    check all [%{suit: suit} | _] = flush <- CardsGenerator.flush_cards(),
              other_cards <- CardsGenerator.other_cards(2, flush, [], [suit]),
              max_runs: 10_000 do

      {:ok, hand} = Hand.new(flush ++ other_cards)

      kickers = flush |> Enum.map(&(&1.rank)) |> Enum.sort_by(&Card.rank_value/1, :desc)
      assert HandRankCalculator.calculate_hand_rank(hand) == %HandRank{rank: :flush, kickers: kickers}
    end
  end

  property "a flush of more than five cards is recognised" do
    check all suit <- member_of(Card.suits()),
              flush <- CardsGenerator.flush_cards(suit, 7),
              max_runs: 10_000 do

      {:ok, hand} = Hand.new(flush)

      kickers = flush |> Enum.map(&(&1.rank)) |> Enum.sort_by(&Card.rank_value/1, :desc) |> Enum.take(5)
      assert HandRankCalculator.calculate_hand_rank(hand) == %HandRank{rank: :flush, kickers: kickers}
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

      assert HandRankCalculator.calculate_hand_rank(hand) == %HandRank{rank: :straight, kickers: [straight_rank]}
    end
  end

  property "a three-of-a-kind is recognised" do
    check all [%{rank: three_of_a_kind_rank} | _] = three_of_a_kind <- CardsGenerator.three_of_a_kind_cards(),
              other_cards <- CardsGenerator.other_cards(4, three_of_a_kind, [three_of_a_kind_rank])
                             |> filter(fn other_cards -> not CardsEvaluator.flush?(three_of_a_kind ++ other_cards)
                                                         and not CardsEvaluator.straight?(three_of_a_kind ++ other_cards)
                                                         and not CardsEvaluator.cards_of_same_rank?(other_cards) end, 50),
              max_runs: 10_000 do

      {:ok, hand} = Hand.new(three_of_a_kind ++ other_cards)

      [primary_kicker, secondary_kicker] = other_cards |> Enum.map(&(&1.rank)) |> Enum.sort_by(&Card.rank_value/1, :desc) |> Enum.take(2)
      assert HandRankCalculator.calculate_hand_rank(hand) == %HandRank{rank: :three_of_a_kind, kickers: [three_of_a_kind_rank, primary_kicker, secondary_kicker]}
    end
  end

  property "a two-pair is recognised" do
    check all [%{rank: first_pair_rank}, _, %{rank: second_pair_rank}, _] = two_pair <- CardsGenerator.two_pair_cards(),
              other_cards <- CardsGenerator.other_cards(3, two_pair, [first_pair_rank, second_pair_rank])
                            |> filter(fn other_cards -> not CardsEvaluator.flush?(two_pair ++ other_cards)
                                                        and not CardsEvaluator.straight?(two_pair ++ other_cards)
                                                        and not CardsEvaluator.cards_of_same_rank?(other_cards) end, 50),
              max_runs: 10_000 do

      {:ok, hand} = Hand.new(two_pair ++ other_cards)

      hand_rank = [first_pair_rank, second_pair_rank] |> Enum.sort_by(&Card.rank_value/1, :desc)
      [kicker] = other_cards |> Enum.map(&(&1.rank)) |> Enum.sort_by(&Card.rank_value/1, :desc) |> Enum.take(1)
      assert HandRankCalculator.calculate_hand_rank(hand) == %HandRank{rank: :two_pair, kickers: hand_rank ++ [kicker]}
    end
  end

  property "a pair is recognised" do
    check all [%{rank: pair_rank} | _] = pair <- CardsGenerator.pair_cards(),
              other_cards <- CardsGenerator.other_cards(5, pair, [pair_rank])
                            |> filter(fn other_cards -> not CardsEvaluator.flush?(pair ++ other_cards)
                                                        and not CardsEvaluator.straight?(pair ++ other_cards)
                                                        and not CardsEvaluator.cards_of_same_rank?(other_cards) end, 50),
              max_runs: 10_000 do

      {:ok, hand} = Hand.new(pair ++ other_cards)

      kickers = other_cards |> Enum.map(&(&1.rank)) |> Enum.sort_by(&Card.rank_value/1, :desc) |> Enum.take(3)
      assert HandRankCalculator.calculate_hand_rank(hand) == %HandRank{rank: :pair, kickers: [pair_rank | kickers]}
    end
  end

  property "a high-card is recognised" do
    check all cards <- CardsGenerator.cards_of_unique_rank(7)
                      |> filter(fn cards -> not CardsEvaluator.flush?(cards)
                                            and not CardsEvaluator.straight?(cards) end, 50),
              max_runs: 10_000 do

      {:ok, hand} = Hand.new(cards)

      kickers = cards |> Enum.map(&(&1.rank)) |> Enum.sort_by(&Card.rank_value/1, :desc) |> Enum.take(5)
      assert HandRankCalculator.calculate_hand_rank(hand) == %HandRank{rank: :high_card, kickers: kickers}
    end
  end

  property "the order of the cards never changes the hand rank" do
    check all hand_rank_cards <- one_of([CardsGenerator.royal_flush_cards(),
                                         CardsGenerator.straight_flush_cards(),
                                         CardsGenerator.four_of_a_kind_cards(),
                                         CardsGenerator.full_house_cards(),
                                         CardsGenerator.flush_cards(),
                                         CardsGenerator.straight_cards(),
                                         CardsGenerator.three_of_a_kind_cards(),
                                         CardsGenerator.two_pair_cards(),
                                         CardsGenerator.pair_cards(),
                                         CardsGenerator.high_card_cards()
                                        ]),
              other_cards <- CardsGenerator.other_cards(7 - length(hand_rank_cards), hand_rank_cards),
              cards = hand_rank_cards ++ other_cards,
              max_runs: 10_000 do
      {:ok, hand} = Hand.new(cards)
      {:ok, reordered_hand} = Hand.new(cards |> Enum.shuffle())

      assert HandRankCalculator.calculate_hand_rank(reordered_hand) ==
              HandRankCalculator.calculate_hand_rank(hand)
    end
  end
end
