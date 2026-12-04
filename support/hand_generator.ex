defmodule PokerCalculator.Support.HandGenerator do
  use ExUnitProperties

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
    gen all rank <- member_of(Rank.all()),
            other_cards <- other_cards(3, [], [rank]),
            four_of_a_kind_cards = Enum.map(Suits.all(), fn suit -> Card.new(rank, suit) end),
            all_cards = four_of_a_kind_cards ++ other_cards,
            shuffled_cards <- shuffle(all_cards) do
      {:ok, hand} = Hand.new(shuffled_cards)
      %{hand: hand, rank: rank, other_cards: other_cards}
    end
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
    gen all high_rank <- member_of(Rank.all() -- [:four, :three, :two]),
            disallowed_other_ranks = [high_rank |> next_highest_rank, high_rank |> next_highest_rank() |> next_highest_rank()],
            straight_ranks = straight_ranks(high_rank),
            straight_suits <- list_of(member_of(Suits.all()), length: 5),
            straight_cards = Enum.zip_with(straight_ranks, straight_suits, fn rank, suit -> Card.new(rank, suit) end),
            not flush?(straight_cards),
            other_cards <- other_cards(2, straight_cards, disallowed_other_ranks),
            all_cards = straight_cards ++ other_cards,
            not flush?(all_cards),
            shuffled_cards <- shuffle(all_cards) do
      {:ok, hand} = Hand.new(shuffled_cards)
      %{hand: hand, rank: high_rank}
    end
  end

  defp next_highest_rank(nil), do: nil
  defp next_highest_rank(:ace), do: nil
  defp next_highest_rank(rank) do
    all_ranks = Rank.all()
    index_of_rank = Enum.find_index(all_ranks, &(&1 == rank))
    Enum.at(all_ranks, index_of_rank - 1, :ace)
  end

  def three_of_a_kind() do
    gen all rank <- member_of(Rank.all()),
            suits <- uniq_list_of(member_of(Suits.all()), length: 3, max_tries: 50),
            three_of_a_kind_cards = Enum.map(suits, fn suit -> Card.new(rank, suit) end),
            other_cards <- other_cards_of_unique_rank(4, [rank]),
            all_cards = three_of_a_kind_cards ++ other_cards,
            not flush?(all_cards),
            not straight?(all_cards),
            shuffled_cards <- shuffle(all_cards) do
      {:ok, hand} = Hand.new(shuffled_cards)
      %{hand: hand, rank: rank, other_cards: other_cards}
    end
  end

  def two_pair() do
    gen all [pair_1_rank, pair_2_rank] <- uniq_list_of(member_of(Rank.all()), length: 2),
            pair_1_suits <- uniq_list_of(member_of(Suits.all()), length: 2, max_tries: 50),
            pair_2_suits <- uniq_list_of(member_of(Suits.all()), length: 2, max_tries: 50),
            pair_1_cards = Enum.map(pair_1_suits, fn suit -> Card.new(pair_1_rank, suit) end),
            pair_2_cards = Enum.map(pair_2_suits, fn suit -> Card.new(pair_2_rank, suit) end),
            other_cards <- other_cards(3, [], [pair_1_rank, pair_2_rank]),
            all_cards = pair_1_cards ++ pair_2_cards ++ other_cards,
            not flush?(all_cards),
            not straight?(all_cards),
            not three_of_a_kind?(other_cards),
            shuffled_cards <- shuffle(all_cards) do
      {:ok, hand} = Hand.new(shuffled_cards)

      pair_ranks = for({rank, 2} <- Enum.frequencies_by(shuffled_cards, &(&1.rank)), do: rank)
                   |> Enum.sort({:desc, Rank})
                   |> Enum.take(2)
      other_cards = Enum.reject(shuffled_cards, &(&1.rank in pair_ranks))
      %{hand: hand, pair_ranks: pair_ranks, other_cards: other_cards}
    end
  end

  def pair() do
    gen all rank <- member_of(Rank.all()),
            suits <- uniq_list_of(member_of(Suits.all()), length: 2, max_tries: 50),
            pair_cards = Enum.map(suits, fn suit -> Card.new(rank, suit) end),
            other_cards <- other_cards_of_unique_rank(5, [rank]),
            all_cards = pair_cards ++ other_cards,
            not flush?(all_cards),
            not straight?(all_cards),
            shuffled_cards <- shuffle(pair_cards ++ other_cards) do
      {:ok, hand} = Hand.new(shuffled_cards)
      %{hand: hand, rank: rank, other_cards: other_cards}
    end
  end

  def high_card() do
    gen all ranks <- uniq_list_of(member_of(Rank.all()), length: 7, max_tries: 100),
            not straight?(ranks),
            suits <- list_of(member_of(Suits.all()), length: 7),
            cards = Enum.zip_with(ranks, suits, fn rank, suit -> Card.new(rank, suit) end),
            not flush?(cards),
            shuffled_cards <- shuffle(cards) do
      {:ok, hand} = Hand.new(shuffled_cards)

      [high_rank | _] = ranks |> Enum.sort({:desc, Rank})
      %{hand: hand, rank: high_rank, other_cards: shuffled_cards |> Enum.reject(&(&1.rank == high_rank))}
    end
  end

  defp straight_ranks(:five), do: [:five, :four, :three, :two, :ace]
  defp straight_ranks(high_rank), do: Enum.drop_while(Rank.all, &(&1 != high_rank)) |> Enum.take(5)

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

  def other_cards(number, excluded_cards, excluded_ranks \\ [], excluded_suits \\ []) do
    @all_cards
    |> Enum.reject(fn card -> card in excluded_cards end)
    |> Enum.reject(fn %Card{rank: rank, suit: suit} -> rank in excluded_ranks or suit in excluded_suits end)
    |> member_of()
    |> uniq_list_of(length: number)
  end

  def other_cards_of_unique_rank(number, excluded_ranks) do
    @all_cards
    |> Enum.reject(fn %Card{rank: rank} -> rank in excluded_ranks end)
    |> member_of()
    |> uniq_list_of(length: number, uniq_fun: &(&1.rank), max_tries: 50)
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

  defp three_of_a_kind?(cards), do: multi_card_ranks?(cards, 3)

  defp four_of_a_kind?(cards), do: multi_card_ranks?(cards, 4)

  defp multi_card_ranks?(cards, threshold_count) do
    cards
    |> Enum.frequencies_by(&(&1.rank))
    |> Enum.any?(fn {_rank, count} -> count >= threshold_count end)
  end
end
