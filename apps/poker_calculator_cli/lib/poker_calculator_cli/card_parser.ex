defmodule PokerCalculatorCLI.CardParser do
  alias PokerCalculator.Models.Card

  def parse(""), do: {:ok, []}
  def parse(input) do
    input
    |> String.split()
    |> Enum.map(&parse_card/1)
    |> Enum.split_with(&match?({:ok, _}, &1))
    |> case do
        {successful, []} -> {:ok, Enum.map(successful, fn {:ok, card} -> card end)}
        {_, failures} -> {:error, Enum.map(failures, fn {:error, reason} -> reason end)}
       end
  end

  def parse_card(input) do
    {rank_string, suit_string} = String.split_at(input, -1)

    with {:ok, rank} <- rank(rank_string),
         {:ok, suit} <- suit(suit_string) do
      {:ok, Card.new(rank, suit)}
    end
  end

  def rank("A"), do: {:ok, :ace}
  def rank("K"), do: {:ok, :king}
  def rank("Q"), do: {:ok, :queen}
  def rank("J"), do: {:ok, :jack}
  def rank("T"), do: {:ok, :ten}
  def rank("10"), do: {:ok,:ten}
  def rank("9"), do: {:ok,:nine}
  def rank("8"), do: {:ok,:eight}
  def rank("7"), do: {:ok,:seven}
  def rank("6"), do: {:ok,:six}
  def rank("5"), do: {:ok,:five}
  def rank("4"), do: {:ok,:four}
  def rank("3"), do: {:ok,:three}
  def rank("2"), do: {:ok,:two}
  def rank(input), do: {:error, {:invalid_rank, input}}

  def suit("S"), do: {:ok,:spades}
  def suit("H"), do: {:ok,:hearts}
  def suit("D"), do: {:ok,:diamonds}
  def suit("C"), do: {:ok,:clubs}
  def suit(input), do: {:error, {:invalid_suit, input}}
end
