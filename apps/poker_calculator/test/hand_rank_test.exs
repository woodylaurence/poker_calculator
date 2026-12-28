defmodule HandRankTest do
  use ExUnit.Case

  alias PokerCalculator.HandRank

  describe "constructing a " do
    test "royal flush has no rank or kickers" do
      assert %HandRank{hand: :royal_flush, ranks: [], kickers: []} = HandRank.new(:royal_flush)
      assert_raise FunctionClauseError, fn -> HandRank.new(:royal_flush, [:seven]) end
      assert_raise FunctionClauseError, fn -> HandRank.new(:royal_flush, [], [:seven]) end
    end

    test "straight flush has single rank" do
      rank_1 = :seven
      rank_2 = :king

      assert_raise FunctionClauseError, fn -> HandRank.new(:straight_flush, []) end
      assert %HandRank{hand: :straight_flush, ranks: [^rank_1], kickers: []} = HandRank.new(:straight_flush, [rank_1])
      assert_raise FunctionClauseError, fn -> HandRank.new(:straight_flush, [rank_1, rank_2]) end
      assert_raise FunctionClauseError, fn -> HandRank.new(:straight_flush, [rank_1], [rank_2]) end
    end

    test "four of a kind has one rank and one kicker" do
      rank_1 = :seven
      rank_2 = :king
      rank_3 = :two

      assert_raise FunctionClauseError, fn -> HandRank.new(:four_of_a_kind, []) end
      assert_raise FunctionClauseError, fn -> HandRank.new(:four_of_a_kind, [], [rank_1]) end
      assert_raise FunctionClauseError, fn -> HandRank.new(:four_of_a_kind, [rank_1]) end
      assert %HandRank{hand: :four_of_a_kind, ranks: [^rank_1], kickers: [^rank_2]} = HandRank.new(:four_of_a_kind, [rank_1], [rank_2])
      assert_raise FunctionClauseError, fn -> HandRank.new(:four_of_a_kind, [rank_1, rank_2], [rank_3]) end
      assert_raise FunctionClauseError, fn -> HandRank.new(:four_of_a_kind, [rank_1], [rank_2, rank_3]) end
    end

    test "full house has two ranks" do
      rank_1 = :seven
      rank_2 = :king
      rank_3 = :two

      assert_raise FunctionClauseError, fn -> HandRank.new(:full_house, []) end
      assert_raise FunctionClauseError, fn -> HandRank.new(:full_house, [rank_1]) end
      assert %HandRank{hand: :full_house, ranks: [^rank_1, ^rank_2], kickers: []} = HandRank.new(:full_house, [rank_1, rank_2])
      assert_raise FunctionClauseError, fn -> HandRank.new(:full_house, [rank_1, rank_2, rank_3]) end
      assert_raise FunctionClauseError, fn -> HandRank.new(:full_house, [rank_1, rank_2], [rank_3]) end
    end

    test "flush has five ranks" do
      rank_1 = :seven
      rank_2 = :king
      rank_3 = :two
      rank_4 = :jack
      rank_5 = :four
      rank_6 = :nine

      assert_raise FunctionClauseError, fn -> HandRank.new(:flush, []) end
      assert_raise FunctionClauseError, fn -> HandRank.new(:flush, [rank_1, rank_2, rank_3, rank_4]) end
      assert %HandRank{hand: :flush, ranks: [^rank_1, ^rank_2, ^rank_3, ^rank_4, ^rank_5], kickers: []} = HandRank.new(:flush, [rank_1, rank_2, rank_3, rank_4, rank_5])
      assert_raise FunctionClauseError, fn -> HandRank.new(:flush, [rank_1, rank_2, rank_3, rank_4, rank_5, rank_6]) end
      assert_raise FunctionClauseError, fn -> HandRank.new(:flush, [rank_1, rank_2, rank_3, rank_4, rank_5], [rank_6]) end
    end

    test "straight has single rank" do
      rank_1 = :seven
      rank_2 = :king

      assert_raise FunctionClauseError, fn -> HandRank.new(:straight, []) end
      assert %HandRank{hand: :straight, ranks: [^rank_1], kickers: []} = HandRank.new(:straight, [rank_1])
      assert_raise FunctionClauseError, fn -> HandRank.new(:straight, [rank_1, rank_2]) end
      assert_raise FunctionClauseError, fn -> HandRank.new(:straight, [rank_1], [rank_2]) end
    end

    test "three of a kind has one rank and two kickers" do
      rank_1 = :seven
      rank_2 = :king
      rank_3 = :two
      rank_4 = :jack

      assert_raise FunctionClauseError, fn -> HandRank.new(:three_of_a_kind, [], [rank_1, rank_2]) end
      assert_raise FunctionClauseError, fn -> HandRank.new(:three_of_a_kind, [rank_1], [rank_2]) end
      assert %HandRank{hand: :three_of_a_kind, ranks: [^rank_1], kickers: [^rank_2, ^rank_3]} = HandRank.new(:three_of_a_kind, [rank_1], [rank_2, rank_3])
      assert_raise FunctionClauseError, fn -> HandRank.new(:three_of_a_kind, [rank_1, rank_2]) end
      assert_raise FunctionClauseError, fn -> HandRank.new(:three_of_a_kind, [rank_1], [rank_2, rank_3, rank_4]) end
    end

    test "two pair has two ranks and one kicker" do
      rank_1 = :seven
      rank_2 = :king
      rank_3 = :two
      rank_4 = :jack

      assert_raise FunctionClauseError, fn -> HandRank.new(:two_pair, [], [rank_1]) end
      assert_raise FunctionClauseError, fn -> HandRank.new(:two_pair, [rank_1], [rank_2]) end
      assert_raise FunctionClauseError, fn -> HandRank.new(:two_pair, [rank_1, rank_2], []) end
      assert %HandRank{hand: :two_pair, ranks: [^rank_1, ^rank_2], kickers: [^rank_3]} = HandRank.new(:two_pair, [rank_1, rank_2], [rank_3])
      assert_raise FunctionClauseError, fn -> HandRank.new(:two_pair, [rank_1, rank_2, rank_3], []) end
      assert_raise FunctionClauseError, fn -> HandRank.new(:two_pair, [rank_1, rank_2], [rank_3, rank_4]) end
    end

    test "pair has one rank and three kickers" do
      rank_1 = :seven
      rank_2 = :king
      rank_3 = :two
      rank_4 = :jack
      rank_5 = :four

      assert_raise FunctionClauseError, fn -> HandRank.new(:pair, [], [rank_1, rank_2, rank_3]) end
      assert_raise FunctionClauseError, fn -> HandRank.new(:pair, [rank_1], [rank_2, rank_3]) end
      assert %HandRank{hand: :pair, ranks: [^rank_1], kickers: [^rank_2, ^rank_3, ^rank_4]} = HandRank.new(:pair, [rank_1], [rank_2, rank_3, rank_4])
      assert_raise FunctionClauseError, fn -> HandRank.new(:pair, [rank_1, rank_2], [rank_3, rank_4, rank_5]) end
      assert_raise FunctionClauseError, fn -> HandRank.new(:pair, [rank_1], [rank_2, rank_3, rank_4, rank_5]) end
    end

    test "high card has one rank and four kickers" do
      rank_1 = :seven
      rank_2 = :king
      rank_3 = :two
      rank_4 = :jack
      rank_5 = :four
      rank_6 = :nine

      assert_raise FunctionClauseError, fn -> HandRank.new(:high_card, [], [rank_1, rank_2, rank_3, rank_4]) end
      assert_raise FunctionClauseError, fn -> HandRank.new(:high_card, [rank_1], [rank_2, rank_3, rank_4]) end
      assert %HandRank{hand: :high_card, ranks: [^rank_1], kickers: [^rank_2, ^rank_3, ^rank_4, ^rank_5]} = HandRank.new(:high_card, [rank_1], [rank_2, rank_3, rank_4, rank_5])
      assert_raise FunctionClauseError, fn -> HandRank.new(:high_card, [rank_1, rank_2], [rank_3, rank_4, rank_5, rank_6]) end
      assert_raise FunctionClauseError, fn -> HandRank.new(:high_card, [rank_1], [rank_2, rank_3, rank_4, rank_5, rank_6]) end
    end

    test "unknown rank cannot be created" do
      assert_raise FunctionClauseError, fn -> HandRank.new(:five_of_a_kind, []) end
    end
  end

  @hand_type_extremes %{
    royal_flush: %{
      best: HandRank.new(:royal_flush),
      worst: HandRank.new(:royal_flush)
    },
    straight_flush: %{
      best: HandRank.new(:straight_flush, [:king]),
      worst: HandRank.new(:straight_flush, [:five])
    },
    four_of_a_kind: %{
      best: HandRank.new(:four_of_a_kind, [:ace], [:king]),
      worst: HandRank.new(:four_of_a_kind, [:two], [:three])
    },
    full_house: %{
      best: HandRank.new(:full_house, [:ace, :king]),
      worst: HandRank.new(:full_house, [:two, :three])
    },
    flush: %{
      best: HandRank.new(:flush, [:ace, :king, :queen, :jack, :nine]),
      worst: HandRank.new(:flush, [:seven, :five, :four, :three, :two])
    },
    straight: %{
      best: HandRank.new(:straight, [:ace]),
      worst: HandRank.new(:straight, [:five])
    },
    three_of_a_kind: %{
      best: HandRank.new(:three_of_a_kind, [:ace], [:king, :queen]),
      worst: HandRank.new(:three_of_a_kind, [:two], [:four, :three])
    },
    two_pair: %{
      best: HandRank.new(:two_pair, [:ace, :king], [:queen]),
      worst: HandRank.new(:two_pair, [:three, :two], [:four])
    },
    pair: %{
      best: HandRank.new(:pair, [:ace], [:king, :queen, :jack]),
      worst: HandRank.new(:pair, [:two], [:five, :four, :three])
    },
    high_card: %{
      best: HandRank.new(:high_card, [:ace], [:king, :queen, :jack, :nine]),
      worst: HandRank.new(:high_card, [:seven], [:five, :four, :three, :two])
    }
  }

  describe "compare across hand types" do
    ordered_hand_types = [:royal_flush, :straight_flush, :four_of_a_kind, :full_house, :flush, :straight, :three_of_a_kind, :two_pair, :pair, :high_card]

    for {higher_rank, index} <- Enum.with_index(ordered_hand_types),
      lower_rank <- Enum.drop(ordered_hand_types, index + 1) do
      @higher_rank higher_rank
      @lower_rank lower_rank

      test "worst #{higher_rank} beats best #{lower_rank}" do
        {worst_higher_rank, best_lower_rank} = {@hand_type_extremes[@higher_rank].worst, @hand_type_extremes[@lower_rank].best}

        assert HandRank.compare(worst_higher_rank, best_lower_rank) == :gt
      end
    end

    test "expects the length of ranks to be the same for the same hand type" do
      hand_types = Map.keys(@hand_type_extremes)

      for hand_type <- hand_types do
        hand_rank_1 = %HandRank{hand: hand_type, ranks: [:ace, :two]}
        hand_rank_2 = %HandRank{hand: hand_type, ranks: [:five, :king, :jack]}

        assert_raise FunctionClauseError, fn -> HandRank.compare(hand_rank_1, hand_rank_2) end
      end
    end

    test "uses ranks to determine ranking between the same hand type" do
      higher_straight_flush_rank = HandRank.new(:straight_flush, [:ten])
      lower_straight_flush_rank = HandRank.new(:straight_flush, [:eight])

      assert HandRank.compare(higher_straight_flush_rank, lower_straight_flush_rank) == :gt

      higher_full_house_rank = HandRank.new(:full_house, [:eight, :jack])
      middle_full_house_rank = HandRank.new(:full_house, [:eight, :three])
      lower_full_house_rank = HandRank.new(:full_house, [:six, :king])

      assert HandRank.compare(higher_full_house_rank, middle_full_house_rank) == :gt
      assert HandRank.compare(middle_full_house_rank, lower_full_house_rank) == :gt

      highest_flush_rank = HandRank.new(:flush, [:king, :jack, :nine, :seven, :five])
      high_flush_rank = HandRank.new(:flush, [:queen, :jack, :nine, :seven, :five])
      middle_flush_rank = HandRank.new(:flush, [:queen, :ten, :nine, :seven, :five])
      lower_1_flush_rank = HandRank.new(:flush, [:queen, :ten, :eight, :seven, :five])
      lower_2_flush_rank = HandRank.new(:flush, [:queen, :ten, :eight, :six, :five])
      lowest_flush_rank = HandRank.new(:flush, [:queen, :ten, :eight, :six, :four])

      assert HandRank.compare(highest_flush_rank, high_flush_rank) == :gt
      assert HandRank.compare(high_flush_rank, middle_flush_rank) == :gt
      assert HandRank.compare(middle_flush_rank, lower_1_flush_rank) == :gt
      assert HandRank.compare(lower_1_flush_rank, lower_2_flush_rank) == :gt
      assert HandRank.compare(lower_2_flush_rank, lowest_flush_rank) == :gt

      higher_straight_rank = HandRank.new(:straight, [:ten])
      lower_straight_rank = HandRank.new(:straight, [:eight])

      assert HandRank.compare(higher_straight_rank, lower_straight_rank) == :gt
    end

    test "uses ranks to determine ranking before kickers between same hand type" do
      higher_four_of_a_kind_rank = HandRank.new(:four_of_a_kind, [:ten], [:eight])
      lower_four_of_a_kind_rank = HandRank.new(:four_of_a_kind, [:nine], [:ace])

      assert HandRank.compare(higher_four_of_a_kind_rank, lower_four_of_a_kind_rank) == :gt

      higher_three_of_a_kind_rank = HandRank.new(:three_of_a_kind, [:ten], [:eight, :three])
      lower_three_of_a_kind_rank = HandRank.new(:three_of_a_kind, [:nine], [:ace, :king])

      assert HandRank.compare(higher_three_of_a_kind_rank, lower_three_of_a_kind_rank) == :gt

      higher_two_pair_rank = HandRank.new(:two_pair, [:ten, :seven], [:eight])
      middle_two_pair_rank = HandRank.new(:two_pair, [:ten, :five], [:king])
      lower_tow_pair_rank = HandRank.new(:two_pair, [:nine, :three], [:ace])

      assert HandRank.compare(higher_two_pair_rank, middle_two_pair_rank) == :gt
      assert HandRank.compare(middle_two_pair_rank, lower_tow_pair_rank) == :gt

      higher_pair_rank = HandRank.new(:pair, [:ten], [:king, :jack, :nine])
      lower_pair_rank = HandRank.new(:pair, [:nine], [:ace, :king, :queen])

      assert HandRank.compare(higher_pair_rank, lower_pair_rank) == :gt

      higher_high_card_rank = HandRank.new(:high_card, [:ten], [:eight, :six, :five, :three])
      lower_high_card_rank = HandRank.new(:high_card, [:eight], [:seven, :six, :five, :three])

      assert HandRank.compare(higher_high_card_rank, lower_high_card_rank) == :gt
    end

    test "uses kickers to determine ranking between same hand type and ranks" do
      higher_four_of_a_kind_rank = HandRank.new(:four_of_a_kind, [:ten], [:ten])
      lower_four_of_a_kind_rank = HandRank.new(:four_of_a_kind, [:ten], [:eight])

      assert HandRank.compare(higher_four_of_a_kind_rank, lower_four_of_a_kind_rank) == :gt

      higher_three_of_a_kind_rank = HandRank.new(:three_of_a_kind, [:ten], [:eight, :three])
      middle_three_of_a_kind_rank = HandRank.new(:three_of_a_kind, [:ten], [:eight, :two])
      lower_three_of_a_kind_rank = HandRank.new(:three_of_a_kind, [:ten], [:seven, :six])

      assert HandRank.compare(higher_three_of_a_kind_rank, middle_three_of_a_kind_rank) == :gt
      assert HandRank.compare(middle_three_of_a_kind_rank, lower_three_of_a_kind_rank) == :gt

      higher_two_pair_rank = HandRank.new(:two_pair, [:ten, :seven], [:jack])
      lower_tow_pair_rank = HandRank.new(:two_pair, [:ten, :seven], [:eight])

      assert HandRank.compare(higher_two_pair_rank, lower_tow_pair_rank) == :gt

      higher_pair_rank = HandRank.new(:pair, [:ten], [:king, :jack, :nine])
      middle_pair_rank = HandRank.new(:pair, [:ten], [:king, :jack, :seven])
      lower_pair_rank = HandRank.new(:pair, [:ten], [:king, :seven, :four])
      lowest_pair_rank = HandRank.new(:pair, [:ten], [:ten, :seven, :four])

      assert HandRank.compare(higher_pair_rank, middle_pair_rank) == :gt
      assert HandRank.compare(middle_pair_rank, lower_pair_rank) == :gt
      assert HandRank.compare(lower_pair_rank, lowest_pair_rank) == :gt

      highest_high_card_rank = HandRank.new(:high_card, [:ten], [:eight, :six, :five, :three])
      higher_high_card_rank = HandRank.new(:high_card, [:ten], [:eight, :six, :five, :two])
      middle_high_card_rank = HandRank.new(:high_card, [:ten], [:eight, :six, :four, :three])
      lower_high_card_rank = HandRank.new(:high_card, [:ten], [:eight, :four, :three, :two])
      lowest_high_card_rank = HandRank.new(:high_card, [:ten], [:seven, :six, :five, :three])

      assert HandRank.compare(highest_high_card_rank, higher_high_card_rank) == :gt
      assert HandRank.compare(higher_high_card_rank, middle_high_card_rank) == :gt
      assert HandRank.compare(middle_high_card_rank, lower_high_card_rank) == :gt
      assert HandRank.compare(lower_high_card_rank, lowest_high_card_rank) == :gt
    end
  end

  test "can sort and max_by hand rank" do
    high_card_rank = HandRank.new(:high_card, [:ten], [:eight, :six, :five, :three])
    flush_rank = HandRank.new(:flush, [:queen, :ten, :nine, :seven, :five])
    two_pair_rank = HandRank.new(:two_pair, [:ten, :seven], [:jack])
    hand_ranks = [two_pair_rank, high_card_rank, flush_rank]

    assert Enum.sort(hand_ranks, {:desc, HandRank}) == [flush_rank, two_pair_rank, high_card_rank]
    assert Enum.max(hand_ranks, HandRank) == flush_rank
  end
end
