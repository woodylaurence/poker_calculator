defmodule PokerCalculator.Models.Card do
  alias PokerCalculator.Models.Rank

  defstruct [:rank, :suit]

  @ranks Rank.all()
  @suits [:spades, :hearts, :diamonds, :clubs]

  def new(rank, suit) when rank in @ranks and suit in @suits do
    %__MODULE__{rank: rank, suit: suit}
  end

  def suits, do: @suits
end
