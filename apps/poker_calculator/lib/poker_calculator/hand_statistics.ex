defmodule PokerCalculator.SimulationResult do
  defstruct [:initial_player_cards, :initial_board_cards, :board_cards, :player_hand_rank, :num_opponents, :opponent_hand_ranks, :result, :winning_hand_rank]

  def new(initial_player_cards, initial_board_cards, board_cards, player_hand_rank, opponent_hand_ranks, result, winning_hand_rank) do
    %__MODULE__ {
      initial_player_cards: initial_player_cards,
      initial_board_cards: initial_board_cards,
      board_cards: board_cards,
      player_hand_rank: player_hand_rank,
      num_opponents: length(opponent_hand_ranks),
      opponent_hand_ranks: opponent_hand_ranks,
      result: result,
      winning_hand_rank: winning_hand_rank
    }
  end
end

defmodule PokerCalculator.SimulationStatistics do
  defstruct [:result_odds, :hand_odds]

  def compute(results) do
    total_num_results = length(results)

    result_odds = Enum.frequencies_by(results, fn %{result: result} -> result end)
                  |> Map.new(fn {result, count} -> {result, percentage_with_error(count, total_num_results)} end)

    hand_odds = Enum.frequencies_by(results, fn %{player_hand_rank: hand_rank} -> hand_rank.hand end)
                |> Map.new(fn {hand_type, count} -> {hand_type, percentage_with_error(count, total_num_results)} end)

    %__MODULE__{result_odds: result_odds, hand_odds: hand_odds}
  end

  defp percentage_with_error(0, _), do: {0, nil}
  defp percentage_with_error(count, population_size) do
    percentage = count / population_size
    standard_error = :math.sqrt((percentage * (1-percentage))/population_size)
    ninety_fifth_percentile_confidence = 1.96 * standard_error
    {percentage, ninety_fifth_percentile_confidence}
  end
end
