defmodule RankTest do
  use ExUnit.Case

  alias PokerCalculator.Models.Rank

  test "all contain all possible ranks, ordered" do
    assert Rank.all() == [:ace, :king, :queen, :jack, :ten, :nine, :eight, :seven, :six, :five, :four, :three, :two]
  end

  test "can get the value of a rank" do
    assert Rank.value(:four) == 4
  end

  test "can compare ranks" do
    assert Rank.compare(:seven, :nine) == :lt
    assert Rank.compare(:seven, :two) == :gt
    assert Rank.compare(:seven, :seven) == :eq
  end
end
