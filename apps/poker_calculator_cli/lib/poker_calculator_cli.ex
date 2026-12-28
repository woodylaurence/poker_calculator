defmodule PokerCalculatorCLI do
  alias PokerCalculator
  alias PokerCalculatorCLI.{CardParser, OddsFormatter}

  def main(_args), do: start()

  def start() do
    IO.puts("Welcome to PokerCalculator!")

    player_cards = receive_cards("Please provide your starting cards:")
    IO.inspect(player_cards)
    board_cards = receive_cards("Please provide the board's starting cards:")
    IO.inspect(board_cards)
    num_opponents = receive_num_opponents()

    PokerCalculator.calculate_odds(player_cards, board_cards, num_opponents)
    |> OddsFormatter.display()
  end

  defp receive_cards(prompt) do
    IO.gets(prompt)
    |> CardParser.parse()
    |> case do
      {:ok, cards} ->
        cards

      {:error, reasons} ->
        error_messages = Enum.map_join(reasons, "\n", &format_error_message/1)
        IO.puts("Sorry, could not parse cards for following reasons:\n#{error_messages}\n\n")
        receive_cards(prompt)
    end
  end

  defp receive_num_opponents() do
    IO.gets("Please enter the number of opponents (0-10):")
    |> parse_num_opponents()
    |> case do
      {:ok, value} ->
        value

      {:error, reason} ->
        IO.puts("Sorry, could not parse number of opponents:\n#{reason}\n\n")
        receive_num_opponents()
    end
  end

  defp parse_num_opponents(input) do
    input
    |> String.trim()
    |> Integer.parse()
    |> case do
      {value, ""} when value < 0 -> {:error, "Cannot have negative number of opponents"}
      {value, ""} when value > 10 -> {:error, "Cannot have more than 10 opponents"}
      {value, ""} -> {:ok, value}
      _ -> {:error, "#{input} is not an integer"}
    end
  end

  defp format_error_message({:invalid_rank, rank}), do: "#{rank} is an invalid rank"
  defp format_error_message({:invalid_suit, suit}), do: "#{suit} is an invalid suit"
  defp format_error_message(_), do: "An unknown error occurred"

end
