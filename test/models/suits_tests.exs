defmodule SuitsTest do
  use ExUnit.Case

  alias PokerCalculator.Models.Suits

  test "all contain all possible suits" do
    assert Suits.all() == [:spades, :hearts, :diamonds, :clubs]
  end
end
