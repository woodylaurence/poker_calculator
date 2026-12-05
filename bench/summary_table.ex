defmodule PokerCalculator.Bench.SummaryTable do
  @moduledoc """
  A Benchee formatter that prints one row per scenario, so inputs can be compared at a glance.
  """

  @behaviour Benchee.Formatter

  @columns [
    {"Input", :left},
    {"Median", :right},
    {"Average", :right},
    {"Std dev", :right},
    {"99th %", :right},
    {"Maximum", :right},
    {"Memory", :right},
    {"Samples", :right}
  ]
  @headers Enum.map(@columns, &elem(&1, 0))
  @alignments Enum.map(@columns, &elem(&1, 1))

  @impl Benchee.Formatter
  def format(%{scenarios: scenarios}, _options) do
    rows = Enum.map(scenarios, &row/1)
    widths = column_widths([@headers | rows])

    [render(@headers, widths), separator(widths) | Enum.map(rows, &render(&1, widths))]
    |> Enum.join("\n")
  end

  @impl Benchee.Formatter
  def write(table, _options) do
    IO.puts("\n" <> table)
  end

  defp row(scenario) do
    time = scenario.run_time_data.statistics
    memory = scenario.memory_usage_data.statistics

    [
      scenario.input_name,
      duration(time.median),
      duration(time.average),
      percentage(time.std_dev_ratio),
      duration(time.percentiles[99]),
      duration(time.maximum),
      bytes(memory.median),
      count(time.sample_size)
    ]
  end

  defp column_widths(rows) do
    Enum.zip_with(rows, fn column -> column |> Enum.map(&String.length/1) |> Enum.max() end)
  end

  defp render(cells, widths) do
    [cells, widths, @alignments]
    |> Enum.zip()
    |> Enum.map_join("  ", fn
      {cell, width, :left} -> String.pad_trailing(cell, width)
      {cell, width, :right} -> String.pad_leading(cell, width)
    end)
  end

  defp separator(widths), do: Enum.map_join(widths, "  ", &String.duplicate("─", &1))

  # Benchee reports run times in nanoseconds.
  defp duration(nil), do: "-"
  defp duration(ns) when ns < 1_000, do: "#{round(ns)} ns"
  defp duration(ns) when ns < 1_000_000, do: decimal(ns / 1_000) <> " μs"
  defp duration(ns), do: decimal(ns / 1_000_000) <> " ms"

  defp percentage(nil), do: "-"
  defp percentage(ratio), do: "±" <> decimal(ratio * 100, 1) <> "%"

  # Benchee reports memory in bytes.
  defp bytes(nil), do: "-"
  defp bytes(bytes), do: decimal(bytes / 1_024) <> " KB"

  defp count(number) do
    Regex.replace(~r/\B(?=(\d{3})+(?!\d))/, Integer.to_string(number), ",")
  end

  defp decimal(number, places \\ 2), do: :erlang.float_to_binary(number / 1, decimals: places)
end
