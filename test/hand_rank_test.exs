defmodule HandRankTest do
  use ExUnit.Case

  alias PokerCalculator.HandRank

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
