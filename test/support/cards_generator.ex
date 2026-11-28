defmodule PokerCalculator.PropertyTestSupport.CardsGenerator do
  use ExUnitProperties

  alias PokerCalculator.Models.{Card, Rank}
  alias PokerCalculator.PropertyTestSupport.CardsEvaluator

  @all_cards for rank <- Rank.all(), suit <- Card.suits(), do: Card.new(rank, suit)

  # Hand generators, strongest first

  def royal_flush_cards() do
    gen all suit <- member_of(Card.suits()) do
      Enum.map([:ace, :king, :queen, :jack, :ten], &Card.new(&1, suit))
    end
  end

  def straight_flush_cards() do
    gen all high_rank <- member_of(Rank.all() -- [:ace, :four, :three, :two]),
            suit <- member_of(Card.suits()) do
      straight_cards(high_rank, List.duplicate(suit, 5))
    end
  end

  def four_of_a_kind_cards() do
    gen all rank <- member_of(Rank.all()),
            four_of_a_kind <- cards_of_rank(rank, 4) do
      four_of_a_kind
    end
  end

  def full_house_cards() do
    gen all three_of_a_kind_rank <- member_of(Rank.all()),
            pair_rank <- member_of(Rank.all() -- [three_of_a_kind_rank]),
            three_of_a_kind <- cards_of_rank(three_of_a_kind_rank, 3),
            pair <- cards_of_rank(pair_rank, 2) do
       three_of_a_kind ++ pair
    end
  end

  def flush_cards() do
    gen all suit <- member_of(Card.suits()),
            flush <- flush_cards(suit) do
      flush
    end
  end

  def flush_cards(suit, number \\ 5) when number >= 5 do
    gen all ranks <- uniq_list_of(member_of(Rank.all()), length: number, max_tries: 50)
                     |> filter(fn ranks -> not CardsEvaluator.straight?(ranks) end) do
      Enum.map(ranks, &Card.new(&1, suit))
    end
  end

  def straight_cards() do
    gen all high_rank <- member_of(Rank.all() -- [:four, :three, :two]),
            suits <- list_of(member_of(Card.suits()), length: 5)
                     |> filter(fn suits -> Enum.uniq(suits) |> length() > 1 end) do
      straight_cards(high_rank, suits)
    end
  end

  def three_of_a_kind_cards() do
    gen all rank <- member_of(Rank.all()),
            three_of_a_kind <- three_of_a_kind_cards(rank) do
      three_of_a_kind
    end
  end

  def three_of_a_kind_cards(rank), do: cards_of_rank(rank, 3)

  def two_pair_cards() do
    gen all first_pair_rank <- member_of(Rank.all()),
            second_pair_rank <- member_of(Rank.all() -- [first_pair_rank]),
            first_pair <- cards_of_rank(first_pair_rank, 2),
            second_pair <- cards_of_rank(second_pair_rank, 2) do
      first_pair ++ second_pair
    end
  end

  def pair_cards() do
    gen all rank <- member_of(Rank.all()),
            pair <- cards_of_rank(rank, 2) do
      pair
    end
  end

  def high_card_cards() do
    gen all ranks <- uniq_list_of(member_of(Rank.all()), length: 5)
                     |> filter(fn ranks -> not CardsEvaluator.straight?(ranks) end),
            suits <- list_of(member_of(Card.suits()), length: 5)
                     |> filter(fn suits -> Enum.uniq(suits) |> length() > 1 end) do
      Enum.zip_with(ranks, suits, fn rank, suit -> Card.new(rank, suit) end)
    end
  end

  # Other card generators and helpers

  def other_cards(number, excluded_cards, excluded_ranks \\ [], excluded_suits \\ [])
  def other_cards(0, _excluded_cards, _exluded_ranks, _excluded_suits), do: []
  def other_cards(number, excluded_cards, excluded_ranks, excluded_suits) do
    @all_cards
    |> Enum.reject(fn card -> card in excluded_cards end)
    |> Enum.reject(fn %Card{rank: rank, suit: suit} -> rank in excluded_ranks or suit in excluded_suits end)
    |> member_of()
    |> uniq_list_of(length: number)
  end

  def cards_of_unique_rank(num) do
    gen all suits <- list_of(member_of(Card.suits()), length: num),
            ranks <- uniq_list_of(member_of(Rank.all()), length: num, max_tries: 50) do
      Enum.zip_with(ranks, suits, fn rank, suit -> Card.new(rank, suit) end)
    end
  end

  def next_card_in_suit(rank, suit) when rank != :ace, do: next_highest_rank(rank) |> Card.new(suit)

  def next_highest_rank(rank) do
    all_ranks = Rank.all()
    index_of_rank = Enum.find_index(all_ranks, &(&1 == rank))
    Enum.at(all_ranks, index_of_rank - 1, :ace)
  end

  # Private helpers

  defp straight_cards(:five, suits) when length(suits) == 5, do: [:five, :four, :three, :two, :ace] |> Enum.zip_with(suits, &Card.new/2)
  defp straight_cards(high_rank, suits) when high_rank in [:ace, :king, :queen, :jack, :ten, :nine, :eight, :seven, :six]
                                         and length(suits) == 5 do
    Rank.all()
    |> Enum.drop_while(&(&1 != high_rank))
    |> Enum.take(5)
    |> Enum.zip_with(suits, &Card.new/2)
  end

  defp cards_of_rank(rank, num) do
    gen all suits <- uniq_list_of(member_of(Card.suits()), length: num, max_tries: 50) do
      Enum.map(suits, &Card.new(rank, &1))
    end
  end
end
