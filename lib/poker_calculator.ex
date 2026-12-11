defmodule PokerCalculator do
  alias PokerCalculator.Models.{Deck, Hand}

  @iterations 1000

  def calculate_odds(%Hand{cards: cards} = hand, board_cards, num_opponents) do
    {:ok, deck} = Deck.new() |> Deck.remove_cards(cards)

    simulate_poker_result(deck, hand, board_cards, num_opponents)
  end

  defp simulate_poker_result(deck, %Hand{cards: cards} = hand, board_cards, num_opponents) when is_integer(num_opponents) and num_opponents > 0 do
    deck = Deck.shuffle(deck)

    num_cards_to_draw_for_board = 5 - length(board_cards)

    {:ok, board_drawn_cards, updated_deck} = Deck.take_random_cards(deck, num_cards_to_draw_for_board)
    board_cards = board_cards ++ board_drawn_cards

    {:ok, all_opponent_cards, updated_deck} = Deck.take_random_cards(updated_deck, 2*num_opponents)
    opponent_hands = Enum.chunk_every(all_opponent_cards, 2, 2)
                     |> Enum.map(fn opponent_cards ->
                        {:ok, opponent_hand} = Hand.new(board_cards ++ opponent_cards)
                        opponent_hand
                     end)

    num_cards_to_draw_for_player = 2 - length(cards)
    player_drawn_cards = case num_cards_to_draw_for_player do
      0 -> []
      _ ->
        {:ok, cards, _deck} = Deck.take_random_cards(updated_deck, num_cards_to_draw_for_player)
        cards
    end

    {:ok, player_hand} = Hand.new(cards ++ player_drawn_cards)
  end
end

defmodule PokerCalculator.PokerOdds do
  defstruct [:wins, :draws, :losses, ]
end
