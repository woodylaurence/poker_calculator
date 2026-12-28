defmodule HandRankPropertyTest do
  use ExUnit.Case
  use ExUnitProperties

  alias PokerCalculator.Models.Rank
  alias PokerCalculator.HandRank

  property "reversing a non-equal hand rank comparison provides opposite result" do
    check all hand_rank_1 <- random_hand_rank(),
              hand_rank_2 <- random_hand_rank(),
              not (hand_rank_1 == hand_rank_2),
              max_runs: 10_000 do

      comparison_result = HandRank.compare(hand_rank_1, hand_rank_2)

      case comparison_result do
        :gt -> assert HandRank.compare(hand_rank_2, hand_rank_1) == :lt
        :lt -> assert HandRank.compare(hand_rank_2, hand_rank_1) == :gt
      end
    end
  end

  property "comparing the same hand rank gives equal result" do
    check all hand_rank <- random_hand_rank(),
              max_runs: 10_000 do

      assert HandRank.compare(hand_rank, hand_rank) == :eq
    end
  end

  property "comparison is transitive" do
    check all hand_ranks <- list_of(random_hand_rank(), length: 3),
              Enum.uniq(hand_ranks) |> length() > 1,
              max_runs: 10_000 do

      [lowest, _, highest] = Enum.sort(hand_ranks, &(HandRank.compare(&1, &2) == :lt))

      assert HandRank.compare(lowest, highest) == :lt
    end
  end

  defp random_hand_rank() do
    hand_type_rank_and_kicker_counts = %{
      royal_flush: {0, 0},
      straight_flush: {1, 0},
      four_of_a_kind: {1, 1},
      full_house: {2, 0},
      flush: {5, 0},
      straight: {1, 0},
      three_of_a_kind: {1, 2},
      two_pair: {2, 1},
      pair: {1, 3},
      high_card: {1, 4}
    }

    gen all hand_type <- member_of(Map.keys(hand_type_rank_and_kicker_counts)),
            {rank_count, kicker_count} = Map.fetch!(hand_type_rank_and_kicker_counts, hand_type),
            ranks <- uniq_list_of(member_of(Rank.all()), length: rank_count),
            kickers <- uniq_list_of(member_of(Rank.all()), length: kicker_count) do
      build_hand_rank(hand_type, ranks, kickers)
    end
  end

  defp build_hand_rank(:royal_flush, [], []), do: HandRank.new(:royal_flush)
  defp build_hand_rank(:full_house, ranks, []), do: HandRank.new(:full_house, ranks)
  defp build_hand_rank(hand_type, ranks, []), do: HandRank.new(hand_type, sort_desc(ranks))
  defp build_hand_rank(hand_type, ranks, kickers), do: HandRank.new(hand_type, sort_desc(ranks), sort_desc(kickers))

  defp sort_desc(ranks), do: Enum.sort(ranks, {:desc, Rank})
end
