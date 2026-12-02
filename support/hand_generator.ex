defmodule PokerCalculator.Support.HandGenerator do
  alias PokerCalculator.Models.{Card, Rank, Suits, Hand}

  @all_cards for rank <- Rank.all(), suit <- Suits.all(), do: Card.new(rank, suit)

  def royal_flush() do
    straight_cards(:ace, List.duplicate(random_suit(), 5))
    |> create_hand_with_other_cards(2)
  end

  def straight_flush() do
    suit = random_suit()
    straight_flush_rank = (Rank.all() -- [:ace, :four, :three, :two]) |> Enum.random()
    straight_cards(straight_flush_rank, List.duplicate(suit, 5))
    |> create_hand_with_other_cards(2, [], [], fn cards -> (straight_flush_rank == :king and Card.new(:ace, suit) in cards) or
                                                           (straight_flush_rank == :queen and Card.new(:ace, suit) in cards and Card.new(:king, suit) in cards)
                                               end)
  end

  def four_of_a_kind() do
    Enum.random(Rank.all())
    |> cards_of_rank(4)
    |> create_hand_with_other_cards(3)
  end

  def full_house() do
    [rank_1, rank_2] = Enum.take_random(Rank.all(), 2)
    cards_of_rank(rank_1, 3) ++ cards_of_rank(rank_2, 2)
    |> create_hand_with_other_cards(2, [], [], &four_of_a_kind?/1)
  end

  def flush() do
    suit = random_suit()

    Stream.repeatedly(fn -> Enum.take_random(Rank.all(), 5) end)
    |> Enum.find(fn ranks -> not straight?(ranks) end)
    |> Enum.map(&(Card.new(&1, suit)))
    |> create_hand_with_other_cards(2)
  end

  def straight() do
    suits = Stream.repeatedly(fn -> for _ <- 1..5, do: random_suit() end)
            |> Enum.find(fn suits -> length(Enum.uniq(suits)) > 1 end)

    Enum.random(Rank.all() -- [:four, :three, :two])
    |> straight_cards(suits)
    |> create_hand_with_other_cards(2, [], [], &flush?/1)
  end

  def three_of_a_kind() do
    rank = Enum.random(Rank.all())
    Enum.take_random(Suits.all(), 3)
    |> Enum.map(&(Card.new(rank, &1)))
    |> create_hand_with_other_cards(4, [rank], [], fn cards -> flush?(cards) or
                                                               straight?(cards) or
                                                               (Enum.reject(cards, &(&1.rank == rank)) |> pair?())
                                      end)
  end

  def two_pair() do
    ranks = Enum.take_random(Rank.all(), 2)
    ranks
    |> Enum.map(fn rank -> {rank, Enum.take_random(Suits.all(), 2)} end)
    |> Enum.flat_map(fn {rank, suits} -> Enum.map(suits, fn suit -> Card.new(rank, suit) end) end)
    |> create_hand_with_other_cards(3, ranks, [], fn cards -> flush?(cards) or
                                                              straight?(cards) or
                                                              three_of_cards?(cards)
                                                  end)
  end

  def pair() do
    rank = Enum.random(Rank.all())
    Enum.take_random(Suits.all(), 2)
    |> Enum.map(&(Card.new(rank, &1)))
    |> create_hand_with_other_cards(5, [rank], [], fn cards -> flush?(cards) or
                                                               straight?(cards) or
                                                               (Enum.reject(cards, &(&1.rank == rank)) |> pair?())
                                                   end)
  end

  def high_card() do
    [Card.new(random_rank(), random_suit())]
    |> create_hand_with_other_cards(6, [], [], fn cards -> flush?(cards) or
                                                           straight?(cards) or
                                                           pair?(cards)
                                               end)
  end

  defp straight_cards(:five, suits) when length(suits) == 5, do: [:ace, :five, :four, :three, :two] |> Enum.zip_with(suits, &Card.new/2)
  defp straight_cards(high_rank, suits) when high_rank in [:ace, :king, :queen, :jack, :ten, :nine, :eight, :seven, :six]
                                        and length(suits) == 5 do
    Rank.all()
    |> Enum.drop_while(&(&1 != high_rank))
    |> Enum.take(5)
    |> Enum.zip_with(suits, &Card.new/2)
  end

  defp cards_of_rank(rank, num) do
    Enum.take_random(Suits.all(), num)
    |> Enum.map(&(Card.new(rank, &1)))
  end

  defp create_hand_with_other_cards(existing_cards, count, excluded_ranks \\ [], excluded_suits \\ [], exclusion_function \\ fn _cards -> false end) do
    other_cards_pool = @all_cards
                       |> Enum.reject(&(&1 in existing_cards))
                       |> Enum.reject(fn %Card{rank: rank, suit: suit} -> rank in excluded_ranks or suit in excluded_suits end)

    {:ok, hand} = Stream.repeatedly(fn -> existing_cards ++ Enum.take_random(other_cards_pool, count) end)
                  |> Enum.find(fn cards -> not exclusion_function.(cards) end)
                  |> Enum.shuffle()
                  |> Hand.new()
    hand
  end

  defp random_rank(), do: Enum.random(Rank.all())
  defp random_suit(), do: Enum.random(Suits.all())

   @straights [
    [:ace, :king, :queen, :jack, :ten],
    [:king, :queen, :jack, :ten, :nine],
    [:queen, :jack, :ten, :nine, :eight],
    [:jack, :ten, :nine, :eight, :seven],
    [:ten, :nine, :eight, :seven, :six],
    [:nine, :eight, :seven, :six, :five],
    [:eight, :seven, :six, :five, :four],
    [:seven, :six, :five, :four, :three],
    [:six, :five, :four, :three, :two],
    [:ace, :five, :four, :three, :two]
  ]

  defp flush?(cards) do
    cards
    |> Enum.frequencies_by(&(&1.suit))
    |> Enum.any?(fn {_suit, count} -> count >= 5 end)
  end

  defp straight?([]), do: false
  defp straight?([%Card{} | _] = cards), do: straight?(cards |> Enum.map(&(&1.rank)))
  defp straight?(ranks) do
    unique_ranks = ranks |> Enum.uniq()
    Enum.any?(@straights, fn straight -> Enum.all?(straight, &(&1 in unique_ranks)) end)
  end

  defp pair?(cards), do: multi_card_ranks?(cards, 2)

  defp three_of_cards?(cards), do: multi_card_ranks?(cards, 3)

  defp four_of_a_kind?(cards), do: multi_card_ranks?(cards, 4)

  defp multi_card_ranks?(cards, threshold_count) do
    cards
    |> Enum.frequencies_by(&(&1.rank))
    |> Enum.any?(fn {_rank, count} -> count >= threshold_count end)
  end
end
