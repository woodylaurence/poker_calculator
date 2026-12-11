defmodule PokerCalculator.HandRank do
  defstruct [:hand, ranks: [], kickers: []]

  alias PokerCalculator.Models.Rank

  def new(:royal_flush), do: %__MODULE__{hand: :royal_flush}

  def new(:straight_flush, [_] = ranks), do: %__MODULE__{hand: :straight_flush, ranks: ranks}
  def new(:full_house, [_, _] = ranks), do: %__MODULE__{hand: :full_house, ranks: ranks}
  def new(:flush, [_, _, _, _, _] = ranks), do: %__MODULE__{hand: :flush, ranks: ranks}
  def new(:straight, [_] = ranks), do: %__MODULE__{hand: :straight, ranks: ranks}

  def new(:four_of_a_kind, [_] = ranks, [_] = kickers), do: %__MODULE__{hand: :four_of_a_kind, ranks: ranks, kickers: kickers}
  def new(:three_of_a_kind, [_] = ranks, [_, _] = kickers), do: %__MODULE__{hand: :three_of_a_kind, ranks: ranks, kickers: kickers}
  def new(:two_pair, [_, _] = ranks, [_] = kickers), do: %__MODULE__{hand: :two_pair, ranks: ranks, kickers: kickers}
  def new(:pair, [_] = ranks, [_, _, _] = kickers), do: %__MODULE__{hand: :pair, ranks: ranks, kickers: kickers}
  def new(:high_card, [_] = ranks, [_, _, _, _] = kickers), do: %__MODULE__{hand: :high_card, ranks: ranks, kickers: kickers}

  @hand_type_values %{high_card: 0, pair: 1, two_pair: 2, three_of_a_kind: 3, straight: 4, flush: 5, full_house: 6, four_of_a_kind: 7, straight_flush: 8, royal_flush: 9}

  def compare(%__MODULE__{} = hand_rank, hand_rank), do: :eq

  def compare(%__MODULE__{hand: hand_type_1}, %__MODULE__{hand: hand_type_2}) when hand_type_1 != hand_type_2 do
    if Map.fetch!(@hand_type_values, hand_type_1) < Map.fetch!(@hand_type_values, hand_type_2), do: :lt, else: :gt
  end

  def compare(%__MODULE__{ranks: ranks, kickers: kickers_1}, %__MODULE__{ranks: ranks, kickers: kickers_2}) when length(kickers_1) == length(kickers_2) do
    compare_ranks(kickers_1, kickers_2)
  end

  def compare(%__MODULE__{ranks: ranks_1}, %__MODULE__{ranks: ranks_2}) when length(ranks_1) == length(ranks_2) do
    compare_ranks(ranks_1, ranks_2)
  end

  defp compare_ranks([rank_1 | tail_1], [rank_2 | tail_2]) do
    case Rank.compare(rank_1, rank_2) do
      :eq -> compare_ranks(tail_1, tail_2)
      result -> result
    end
  end
end
