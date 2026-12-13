defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.DataTableTest do
  use Armature.Catalogue.ExampleCase, async: true

  alias Armature.Catalogue.BaselineExamples

  test "the streamed rows start by name ascending", %{state: state} do
    assert names(state) == Enum.sort(names(state))
  end

  test "sorting by name again streams the rows descending", %{state: state} do
    sorted = event(state, "example:stream-sort", %{"key" => "name"})

    assert names(sorted) == Enum.reverse(names(state))
  end

  test "sorting by score streams the rows ascending", %{state: state} do
    scores = state |> event("example:stream-sort", %{"key" => "score"}) |> scores()

    assert scores == Enum.sort(scores)
  end

  test "sorting by score again streams the rows descending", %{state: state} do
    scores =
      state
      |> event("example:stream-sort", %{"key" => "score"})
      |> event("example:stream-sort", %{"key" => "score"})
      |> scores()

    assert scores == Enum.sort(scores, :desc)
  end

  test "an unknown sort key is refused", %{state: state} do
    assert event(state, "example:stream-sort", %{"key" => "group"}) == state
  end

  test "only the selected row is flagged", %{state: state} do
    selected = event(state, "example:stream-select", %{"id" => "R-003"})

    assert for(row <- rows(selected), row.selected, do: row.id) == ["R-003"]
  end

  test "an emptied table streams no rows", %{state: state} do
    assert state |> event("example:stream-fill", %{"filled" => "false"}) |> rows() == []
  end

  test "a refilled table streams its rows again", %{state: state} do
    refilled =
      state
      |> event("example:stream-fill", %{"filled" => "false"})
      |> event("example:stream-fill", %{"filled" => "true"})

    assert rows(refilled) == rows(state)
  end

  defp rows(state), do: BaselineExamples.streams(state)[:example_stream_records]
  defp names(state), do: Enum.map(rows(state), & &1.name)
  defp scores(state), do: Enum.map(rows(state), & &1.score)
end
