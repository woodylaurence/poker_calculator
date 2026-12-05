defmodule SuitTest do
  use ExUnit.Case

  alias PokerCalculator.Models.Suit

  test "all contain all possible suits" do
    assert Suit.all() == [:spades, :hearts, :diamonds, :clubs]
  end
end
