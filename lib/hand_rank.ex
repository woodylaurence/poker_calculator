defmodule PokerCalculator.HandRank do
  defstruct [:hand, ranks: [], kickers: []]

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

end
