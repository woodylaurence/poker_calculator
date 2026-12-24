defmodule PokerCalculator do
  alias PokerCalculator.Models.{Deck, Hand}
  alias PokerCalculator.HandRank
  alias PokerCalculator.HandRankCalculator
  alias PokerCalculator.SimulationResult
  alias PokerCalculator.SimulationStatistics

  def calculate_odds(player_cards, board_cards, num_opponents) do
    deck = Deck.new()
    deck = case board_cards ++ player_cards do
      [] -> deck
      _->
        {:ok, deck} = Deck.remove_cards(deck, player_cards ++ board_cards)
        deck
    end

    Enum.map(1..100_000, fn _ -> simulate_poker_result(deck, player_cards, board_cards, num_opponents) end)
    |> SimulationStatistics.compute()
    |> display()
  end

  defp simulate_poker_result(deck, player_cards, initial_board_cards, num_opponents) when is_integer(num_opponents) and num_opponents > 0 do
    deck = Deck.shuffle(deck)

    num_cards_to_draw_for_board = 5 - length(initial_board_cards)

    #can't draw zero cards
    {:ok, board_drawn_cards, updated_deck} = Deck.take_random_cards(deck, num_cards_to_draw_for_board)
    board_cards = initial_board_cards ++ board_drawn_cards

    {:ok, all_opponent_cards, updated_deck} = Deck.take_random_cards(updated_deck, 2*num_opponents)
    opponent_hands = Enum.chunk_every(all_opponent_cards, 2, 2)
                     |> Enum.map(&opponent_hand(board_cards, &1))

    player_hand = player_hand(player_cards, board_cards, updated_deck)

    player_hand_rank = HandRankCalculator.calculate_hand_rank(player_hand)
    opponent_hand_ranks = Enum.map(opponent_hands, &HandRankCalculator.calculate_hand_rank/1)
    best_opponent_hand_rank = Enum.max(opponent_hand_ranks, HandRank)
    result = case HandRank.compare(player_hand_rank, best_opponent_hand_rank) do
      :lt -> :loss
      :eq -> :draw
      :gt -> :win
    end
    winning_hand_rank = if result == :loss, do: best_opponent_hand_rank, else: player_hand_rank

    SimulationResult.new(player_cards, initial_board_cards, board_cards, player_hand_rank, opponent_hand_ranks, result, winning_hand_rank)
  end

  defp opponent_hand(board_cards, opponent_cards) do
    {:ok, opponent_hand} = Hand.new(board_cards ++ opponent_cards)
    opponent_hand
  end

  defp player_hand([_, _] = player_cards, board_cards, _deck) do
    {:ok, player_hand} = Hand.new(board_cards ++ player_cards)
    player_hand
  end

  defp player_hand(player_cards, board_cards, deck) do
    with {:ok, player_cards, _deck} <- Deck.take_random_cards(deck, 2 - length(player_cards)),
         {:ok, player_hand} <- Hand.new(board_cards ++ player_cards),
      do: player_hand
  end

  defp display(simulation_statistics) do
    for hand_type <- [:royal_flush, :straight_flush, :four_of_a_kind, :full_house, :flush, :straight, :three_of_a_kind, :two_pair, :pair, :high_card] do
      {percentage, confidence} = Map.get(simulation_statistics.hand_odds, hand_type, {0.0, 0.0})
      IO.inspect("#{hand_type}: #{Float.round(percentage * 100, 2)}% ± #{Float.round(confidence * 100, 2)}%")
    end

    IO.inspect("")
    IO.inspect("")

    for result <- [:win, :draw, :loss] do
      {percentage, confidence} = Map.fetch!(simulation_statistics.result_odds, result)
      IO.inspect("#{result}: #{Float.round(percentage * 100, 2)}% ± #{Float.round(confidence * 100, 2)}%")
    end
  end
end
