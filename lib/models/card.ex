defmodule PokerCalculator.Models.Card do
  alias PokerCalculator.Models.{Rank, Suits}

  defstruct [:rank, :suit]

  @ranks Rank.all()
  @suits Suits.all()

  def new(rank, suit) when rank in @ranks and suit in @suits do
    %__MODULE__{rank: rank, suit: suit}
  end
end
