defmodule HandRankCalculatorTest do
  use ExUnit.Case

  alias PokerCalculator.Models.Card
  alias PokerCalculator.Models.Hand
  alias PokerCalculator.HandRank
  alias PokerCalculator.HandRankCalculator

  describe "hand size" do
    test "should raise when hand has fewer than seven cards" do
      {:ok, hand} =
        Hand.new([
          Card.new(:ace, :spades),
          Card.new(:king, :spades),
          Card.new(:queen, :spades),
          Card.new(:jack, :spades),
          Card.new(:ten, :spades),
          Card.new(:two, :hearts)
        ])

      assert_raise FunctionClauseError, fn -> HandRankCalculator.calculate_hand_rank(hand) end
    end
  end

  describe "royal flush" do
    test "should return royal flush with empty ranks and kickers" do
      #   ROYAL FLUSH    -   OTHERS
      # {AS KS QS JS 10S} - {4H} - {7H}
      {:ok, hand} =
        Hand.new([
          Card.new(:ace, :spades),
          Card.new(:jack, :spades),
          Card.new(:seven, :hearts),
          Card.new(:ten, :spades),
          Card.new(:queen, :spades),
          Card.new(:king, :spades),
          Card.new(:four, :hearts)
        ])

      assert HandRankCalculator.calculate_hand_rank(hand) ==
               %HandRank{hand: :royal_flush, ranks: [], kickers: []}
    end
  end

  describe "straight flush" do
    test "should return straight flush with rank set to highest straight value" do
      # STRAIGHT FLUSH   -   OTHERS
      # {8H 7H 6H 5H 4H} - {10S} - {2C}
      {:ok, hand} =
        Hand.new([
          Card.new(:four, :hearts),
          Card.new(:six, :hearts),
          Card.new(:seven, :hearts),
          Card.new(:eight, :hearts),
          Card.new(:ten, :spades),
          Card.new(:five, :hearts),
          Card.new(:two, :clubs)
        ])

      assert HandRankCalculator.calculate_hand_rank(hand) ==
               %HandRank{hand: :straight_flush, ranks: [:eight]}
    end

    test "with higher extra card of same suit should return straight flush with rank set to highest straight value" do
      # STRAIGHT FLUSH    -   OTHERS
      # {JH 10H 9H 8H 7H} - {AH} - {4H}
      {:ok, hand} =
        Hand.new([
          Card.new(:ten, :hearts),
          Card.new(:seven, :hearts),
          Card.new(:ace, :hearts),
          Card.new(:nine, :hearts),
          Card.new(:jack, :hearts),
          Card.new(:eight, :hearts),
          Card.new(:four, :hearts)
        ])

      assert HandRankCalculator.calculate_hand_rank(hand) ==
               %HandRank{hand: :straight_flush, ranks: [:jack]}
    end

    test "with higher extra card of different suit should return straight flush with rank set to highest straight flush value" do
      # STRAIGHT FLUSH    -   OTHERS
      # {JH 10H 9H 8H 7H} - {QC} - {2D}
      {:ok, hand} =
        Hand.new([
          Card.new(:ten, :hearts),
          Card.new(:seven, :hearts),
          Card.new(:queen, :clubs),
          Card.new(:nine, :hearts),
          Card.new(:jack, :hearts),
          Card.new(:eight, :hearts),
          Card.new(:two, :diamonds)
        ])

      assert HandRankCalculator.calculate_hand_rank(hand) ==
               %HandRank{hand: :straight_flush, ranks: [:jack]}
    end

    test "with ace low should return straight flush with rank set to five, not royal flush" do
      # STRAIGHT FLUSH   -   OTHERS
      # {5S 4S 3S 2S AS} - {KC} - {QD}
      {:ok, hand} =
        Hand.new([
          Card.new(:three, :spades),
          Card.new(:ace, :spades),
          Card.new(:king, :clubs),
          Card.new(:five, :spades),
          Card.new(:two, :spades),
          Card.new(:queen, :diamonds),
          Card.new(:four, :spades)
        ])

      assert HandRankCalculator.calculate_hand_rank(hand) ==
               %HandRank{hand: :straight_flush, ranks: [:five]}
    end
  end

  describe "four of a kind" do
    test "should return four of a kind with rank set to four of a kind value then kicker as the highest remaining card value" do
      #  FOUR OF A KIND   -   OTHERS
      # {10C 10D 10H 10S} - {9D 6H 3S}
      {:ok, hand} =
        Hand.new([
          Card.new(:nine, :diamonds),
          Card.new(:ten, :hearts),
          Card.new(:ten, :spades),
          Card.new(:three, :spades),
          Card.new(:ten, :diamonds),
          Card.new(:ten, :clubs),
          Card.new(:six, :hearts)
        ])

      assert HandRankCalculator.calculate_hand_rank(hand) ==
               %HandRank{hand: :four_of_a_kind, ranks: [:ten], kickers: [:nine]}
    end

    test "and higher three of a kind should return four of a kind with rank set to four of a kind value and kicker as the highest remaining card value" do
      #  FOUR OF A KIND   -   OTHERS
      # {10C 10D 10H 10S} - {KC KH KS}
      {:ok, hand} =
        Hand.new([
          Card.new(:king, :hearts),
          Card.new(:ten, :hearts),
          Card.new(:ten, :spades),
          Card.new(:king, :spades),
          Card.new(:ten, :diamonds),
          Card.new(:ten, :clubs),
          Card.new(:king, :clubs)
        ])

      assert HandRankCalculator.calculate_hand_rank(hand) ==
               %HandRank{hand: :four_of_a_kind, ranks: [:ten], kickers: [:king]}
    end
  end

  describe "full house" do
    test "should return full house with ranks set to three of a kind value then pair value" do
      #     FULL HOUSE    -  OTHERS
      # {7C 7D 7H} {2H 2C} - {9D 4C}
      {:ok, hand} =
        Hand.new([
          Card.new(:seven, :clubs),
          Card.new(:four, :clubs),
          Card.new(:seven, :hearts),
          Card.new(:nine, :diamonds),
          Card.new(:two, :clubs),
          Card.new(:two, :hearts),
          Card.new(:seven, :diamonds)
        ])

      assert HandRankCalculator.calculate_hand_rank(hand) ==
               %HandRank{hand: :full_house, ranks: [:seven, :two]}
    end

    test "one three of a kind and two pairs should return full house with ranks set to three of a kind value then pair value" do
      #       FULL HOUSE      -  OTHERS
      # {8C 8S 8H} {10C 10S} - {4D 4C}
      {:ok, hand} =
        Hand.new([
          Card.new(:eight, :clubs),
          Card.new(:four, :clubs),
          Card.new(:ten, :spades),
          Card.new(:eight, :spades),
          Card.new(:four, :diamonds),
          Card.new(:eight, :hearts),
          Card.new(:ten, :clubs)
        ])

      assert HandRankCalculator.calculate_hand_rank(hand) ==
               %HandRank{hand: :full_house, ranks: [:eight, :ten]}
    end

    test "two three of a kinds and higher extra card should return full house with ranks set to higher three of a kind then lower three of a kind value" do
      #        FULL HOUSE      -  OTHERS
      # {10D 10C 10S} {8C 8S} - {8H AD}
      {:ok, hand} =
        Hand.new([
          Card.new(:eight, :clubs),
          Card.new(:ace, :diamonds),
          Card.new(:ten, :spades),
          Card.new(:eight, :spades),
          Card.new(:ten, :diamonds),
          Card.new(:eight, :hearts),
          Card.new(:ten, :clubs)
        ])

      assert HandRankCalculator.calculate_hand_rank(hand) ==
               %HandRank{hand: :full_house, ranks: [:ten, :eight]}
    end

    test "two three of a kinds and lower extra card should return full house with ranks set to higher three of a kind then lower three of a kind value" do
      #        FULL HOUSE      -  OTHERS
      # {10D 10C 10S} {8C 8S} - {8H 5D}
      {:ok, hand} =
        Hand.new([
          Card.new(:eight, :clubs),
          Card.new(:ten, :spades),
          Card.new(:eight, :spades),
          Card.new(:ten, :diamonds),
          Card.new(:eight, :hearts),
          Card.new(:five, :diamonds),
          Card.new(:ten, :clubs)
        ])

      assert HandRankCalculator.calculate_hand_rank(hand) ==
               %HandRank{hand: :full_house, ranks: [:ten, :eight]}
    end
  end

  describe "flush" do
    test "with more than five cards in flush should return flush with ranks set to top five flush values descending" do
      #        FLUSH        -  OTHERS
      # {AD QD 7D 6D 4D 3D} - {9C}
      {:ok, hand} =
        Hand.new([
          Card.new(:ace, :diamonds),
          Card.new(:three, :diamonds),
          Card.new(:six, :diamonds),
          Card.new(:queen, :diamonds),
          Card.new(:four, :diamonds),
          Card.new(:nine, :clubs),
          Card.new(:seven, :diamonds)
        ])

      assert HandRankCalculator.calculate_hand_rank(hand) ==
               %HandRank{hand: :flush, ranks: [:ace, :queen, :seven, :six, :four]}
    end

    test "should return flush with ranks set to flush values descending" do
      #      FLUSH       -  OTHERS
      # {KC 9C 7C 3C 2C} - {4S AD}
      {:ok, hand} =
        Hand.new([
          Card.new(:king, :clubs),
          Card.new(:two, :clubs),
          Card.new(:four, :spades),
          Card.new(:seven, :clubs),
          Card.new(:three, :clubs),
          Card.new(:ace, :diamonds),
          Card.new(:nine, :clubs)
        ])

      assert HandRankCalculator.calculate_hand_rank(hand) ==
               %HandRank{hand: :flush, ranks: [:king, :nine, :seven, :three, :two]}
    end

    test "and straight but not straight flush should return flush with kickers set to flush values descending" do
      #       FLUSH       -  OTHERS
      # {10C 9C 7C 6C 2C} - {JS 8D}
      {:ok, hand} =
        Hand.new([
          Card.new(:six, :clubs),
          Card.new(:nine, :clubs),
          Card.new(:eight, :diamonds),
          Card.new(:jack, :spades),
          Card.new(:ten, :clubs),
          Card.new(:two, :clubs),
          Card.new(:seven, :clubs)
        ])

      assert HandRankCalculator.calculate_hand_rank(hand) ==
               %HandRank{hand: :flush, ranks: [:ten, :nine, :seven, :six, :two]}
    end

    test "and three of a kind should return flush with ranks set to flush values descending" do
      #       FLUSH       -  OTHERS
      # {AC 10C 8C 7C 5C} - {10H 10D}
      {:ok, hand} =
        Hand.new([
          Card.new(:seven, :clubs),
          Card.new(:ten, :diamonds),
          Card.new(:ten, :clubs),
          Card.new(:ten, :hearts),
          Card.new(:five, :clubs),
          Card.new(:eight, :clubs),
          Card.new(:ace, :clubs)
        ])

      assert HandRankCalculator.calculate_hand_rank(hand) ==
               %HandRank{hand: :flush, ranks: [:ace, :ten, :eight, :seven, :five]}
    end
  end

  describe "straight" do
    test "should return straight with rank set to highest straight value" do
      #      STRAIGHT      -  OTHERS
      # {KS QD JH 10C 9C} - {2D 6H}
      {:ok, hand} =
        Hand.new([
          Card.new(:queen, :diamonds),
          Card.new(:two, :diamonds),
          Card.new(:king, :spades),
          Card.new(:nine, :clubs),
          Card.new(:six, :hearts),
          Card.new(:jack, :hearts),
          Card.new(:ten, :clubs)
        ])

      assert HandRankCalculator.calculate_hand_rank(hand) ==
               %HandRank{hand: :straight, ranks: [:king]}
    end

    test "with ace low should return straight with rank not set to ace" do
      #     STRAIGHT     -  OTHERS
      # {5H 4D 3S 2H AC} - {10D 7H}
      {:ok, hand} =
        Hand.new([
          Card.new(:three, :spades),
          Card.new(:two, :hearts),
          Card.new(:ace, :clubs),
          Card.new(:ten, :diamonds),
          Card.new(:five, :hearts),
          Card.new(:seven, :hearts),
          Card.new(:four, :diamonds)
        ])

      assert HandRankCalculator.calculate_hand_rank(hand) ==
               %HandRank{hand: :straight, ranks: [:five]}
    end

    test "of length greater than five should return straight with rank set to straight high value" do
      #      STRAIGHT      -  OTHERS
      # {10D 9H 8D 7H 6S} - {5H 4C}
      {:ok, hand} =
        Hand.new([
          Card.new(:nine, :hearts),
          Card.new(:eight, :diamonds),
          Card.new(:six, :spades),
          Card.new(:four, :clubs),
          Card.new(:ten, :diamonds),
          Card.new(:seven, :hearts),
          Card.new(:five, :hearts)
        ])

      assert HandRankCalculator.calculate_hand_rank(hand) ==
               %HandRank{hand: :straight, ranks: [:ten]}
    end

    test "and three of a kind should return straight with rank set to straight high value" do
      #     STRAIGHT     -  OTHERS
      # {8D 7H 6D 5H 4C} - {6H 6S}
      {:ok, hand} =
        Hand.new([
          Card.new(:six, :diamonds),
          Card.new(:five, :hearts),
          Card.new(:seven, :hearts),
          Card.new(:six, :hearts),
          Card.new(:four, :clubs),
          Card.new(:six, :spades),
          Card.new(:eight, :diamonds)
        ])

      assert HandRankCalculator.calculate_hand_rank(hand) ==
               %HandRank{hand: :straight, ranks: [:eight]}
    end
  end

  describe "three of a kind" do
    test "should return three of a kind with rank set to triple value and kickers as two highest remaining card values" do
      # THREE OF A KIND -     OTHERS
      #   {6H 6S 6C}    - {QC 7D 4H 3S}
      {:ok, hand} =
        Hand.new([
          Card.new(:six, :hearts),
          Card.new(:seven, :diamonds),
          Card.new(:four, :hearts),
          Card.new(:six, :spades),
          Card.new(:queen, :diamonds),
          Card.new(:three, :spades),
          Card.new(:six, :clubs)
        ])

      assert HandRankCalculator.calculate_hand_rank(hand) ==
               %HandRank{hand: :three_of_a_kind, ranks: [:six], kickers: [:queen, :seven]}
    end
  end

  describe "two pair" do
    test "multiple pairs and highest value card after two pairs is from another pair should return two pair with ranks set to highest pair, next highest pair and kicker as highest value card from final pair" do
      #     TWO PAIR      -   OTHERS
      # {AH AS} {QC QH} - {6C 6D 3S}
      {:ok, hand} =
        Hand.new([
          Card.new(:six, :clubs),
          Card.new(:queen, :hearts),
          Card.new(:ace, :hearts),
          Card.new(:three, :spades),
          Card.new(:queen, :clubs),
          Card.new(:six, :diamonds),
          Card.new(:ace, :spades)
        ])

      assert HandRankCalculator.calculate_hand_rank(hand) ==
               %HandRank{hand: :two_pair, ranks: [:ace, :queen], kickers: [:six]}
    end

    test "multiple pairs and highest value card after two pairs is from card not in pair should return two pair with ranks set to highest pair, next highest pair, and kicker as next highest card" do
      #     TWO PAIR      -   OTHERS
      # {QC QH} {6C 6D} - {AS 3H 3S}
      {:ok, hand} =
        Hand.new([
          Card.new(:six, :clubs),
          Card.new(:ace, :spades),
          Card.new(:queen, :clubs),
          Card.new(:queen, :hearts),
          Card.new(:three, :hearts),
          Card.new(:six, :diamonds),
          Card.new(:three, :spades)
        ])

      assert HandRankCalculator.calculate_hand_rank(hand) ==
               %HandRank{hand: :two_pair, ranks: [:queen, :six], kickers: [:ace]}
    end

    test "should return two pair with ranks set to highest pair, next pair and kicker as highest remaining card" do
      #     TWO PAIR      -   OTHERS
      # {QC QH} {3H 3S} - {AS 8D 6C}
      {:ok, hand} =
        Hand.new([
          Card.new(:three, :spades),
          Card.new(:queen, :clubs),
          Card.new(:three, :hearts),
          Card.new(:six, :clubs),
          Card.new(:queen, :hearts),
          Card.new(:eight, :diamonds),
          Card.new(:ace, :spades)
        ])

      assert HandRankCalculator.calculate_hand_rank(hand) ==
               %HandRank{hand: :two_pair, ranks: [:queen, :three], kickers: [:ace]}
    end
  end

  describe "pair" do
    test "and pair value lower than highest card should return pair with rank set to pair value and kickers as three highest cards descending" do
      #   PAIR   -       OTHERS
      # {6H 6C} - {QC JS 10C 9H 3S}
      {:ok, hand} =
        Hand.new([
          Card.new(:nine, :hearts),
          Card.new(:six, :clubs),
          Card.new(:jack, :spades),
          Card.new(:six, :hearts),
          Card.new(:three, :spades),
          Card.new(:ten, :clubs),
          Card.new(:queen, :clubs)
        ])

      assert HandRankCalculator.calculate_hand_rank(hand) ==
               %HandRank{hand: :pair, ranks: [:six], kickers: [:queen, :jack, :ten]}
    end
  end

  describe "high card" do
    test "should return high card with rank set to high vard value and kickers as other values descending" do
      # HIGH CARD -        OTHERS
      #   {QC}    - {JS 10C 9H 7C 6H 3S}
      {:ok, hand} =
        Hand.new([
          Card.new(:ten, :clubs),
          Card.new(:three, :spades),
          Card.new(:nine, :hearts),
          Card.new(:queen, :clubs),
          Card.new(:seven, :clubs),
          Card.new(:jack, :spades),
          Card.new(:six, :hearts)
        ])

      assert HandRankCalculator.calculate_hand_rank(hand) ==
               %HandRank{hand: :high_card, ranks: [:queen], kickers: [:jack, :ten, :nine, :seven]}
    end
  end
end
