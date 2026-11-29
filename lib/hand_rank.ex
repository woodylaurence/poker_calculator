defmodule PokerCalculator.HandRank do
  defstruct [:hand, ranks: [], kickers: []]

  @hand_ranks_and_kickers_lengths [
    royal_flush: {0, 0},
    straight_flush: {1, 0},
    four_of_a_kind: {1, 1},
    full_house: {2, 0},
    flush: {5, 0},
    straight: {1, 0},
    three_of_a_kind: {1, 2},
    two_pair: {2, 1},
    pair: {1, 3},
    high_card: {1, 4}
  ]

  defguardp is_valid_hand_ranks_and_kickers(hand, ranks, kickers)
            when {hand, {length(ranks), length(kickers)}} in @hand_ranks_and_kickers_lengths

  def new(hand, ranks \\ [], kickers \\ []) when is_valid_hand_ranks_and_kickers(hand, ranks, kickers),
    do: %__MODULE__{hand: hand, ranks: ranks, kickers: kickers}
end
