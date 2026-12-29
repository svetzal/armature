defmodule Armature.Catalogue.BaselineExamples.RecordBrowserTest do
  use Armature.Catalogue.ExampleCase, async: true

  import Armature.MarkupHelpers, only: [present?: 2]

  test "the example table uses compact density", %{state: state} do
    assert :table_inspector
           |> example(state)
           |> present?("#example-records-table[data-density=compact]")
  end

  describe "sorting" do
    test "a new column sorts ascending", %{state: state} do
      sorted = event(state, "record_sort", %{"key" => "score"})

      assert :table_inspector |> example(sorted) |> text("th[aria-sort=ascending]") =~ "Score"
      assert scores(sorted) == Enum.sort(scores(sorted))
    end

    test "the same column again reverses its direction", %{state: state} do
      sorted =
        state
        |> event("record_sort", %{"key" => "score"})
        |> event("record_sort", %{"key" => "score"})

      assert :table_inspector |> example(sorted) |> text("th[aria-sort=descending]") =~ "Score"
      assert scores(sorted) == Enum.sort(scores(sorted), :desc)
    end

    test "returns to the first page", %{state: state} do
      sorted =
        state
        |> event("record_page", %{"page" => "2"})
        |> event("record_sort", %{"key" => "score"})

      assert sorted.page == 1
    end
  end

  describe "paging" do
    test "the next page announces the following range", %{state: state} do
      paged = event(state, "record_page", %{"page" => "2"})

      assert range(paged) == "26–50 of 200"
    end

    test "a new page size returns to the first page", %{state: state} do
      resized =
        state
        |> event("record_page", %{"page" => "2"})
        |> event("record_size", %{"page_size" => "10"})

      assert range(resized) == "1–10 of 200"
    end

    test "keeps the selection announced", %{state: state} do
      paged = state |> select("R-173") |> event("record_page", %{"page" => "2"})

      assert selection(paged) == "Selected R-173, Example 001."
    end

    test "keeps the selected record in the inspector", %{state: state} do
      paged = state |> select("R-173") |> event("record_page", %{"page" => "2"})

      assert inspected(paged) =~ "R-173"
    end
  end

  describe "selecting a record" do
    setup %{state: state} do
      selected = state |> search("R-173") |> select("R-173")
      %{selected: selected, doc: example(:table_inspector, selected)}
    end

    test "labels its row with a button", %{doc: doc} do
      assert text(doc, "#example-records-table-R-173 button") =~ "Example 001"
    end

    test "marks its row selected", %{doc: doc} do
      assert present?(doc, "#example-records-table-R-173[aria-selected=true]")
    end

    test "ties its row to the inspector", %{doc: doc} do
      assert present?(
               doc,
               "#example-records-table-R-173 button[aria-controls=example-records-inspector]"
             )
    end

    test "announces the selection", %{selected: selected} do
      assert selection(selected) == "Selected R-173, Example 001."
    end

    test "shows its details", %{selected: selected} do
      assert inspected(selected) =~ "R-173"
    end

    test "carries to the data table example", %{selected: selected} do
      assert :data_table |> example(selected) |> text("#example-selected-record") =~ "R-173"
    end
  end

  describe "searching" do
    test "narrows the result count", %{state: state} do
      assert state |> search("R-001") |> results() =~ "1 results"
    end

    test "offers a named clear button", %{state: state} do
      assert :table_inspector
             |> example(search(state, "R-001"))
             |> present?("#example-records-toolbar-clear[aria-label='Clear search']")
    end
  end

  describe "clearing a search" do
    setup %{state: state} do
      cleared = state |> select("R-001") |> search("no match") |> search("")
      %{cleared: cleared, doc: example(:table_inspector, cleared)}
    end

    test "empties the search input", %{doc: doc} do
      assert present?(doc, "#example-records-toolbar-search[value='']")
    end

    test "restores the full result count", %{cleared: cleared} do
      assert results(cleared) =~ "200 results"
    end

    test "hides the clear button", %{doc: doc} do
      refute present?(doc, "#example-records-toolbar-clear")
    end

    test "removes the empty state", %{doc: doc} do
      refute present?(doc, "#example-records-no-results")
    end

    test "keeps the selection announced", %{cleared: cleared} do
      assert selection(cleared) == "Selected R-001, Example 037."
    end

    test "keeps the selected record in the inspector", %{cleared: cleared} do
      assert inspected(cleared) =~ "R-001"
    end
  end

  describe "a search with no matches" do
    setup %{state: state} do
      missed = state |> select("R-001") |> search("no match")
      %{missed: missed, doc: example(:table_inspector, missed)}
    end

    test "shows the no-results empty state", %{doc: doc} do
      assert text(doc, "#example-records-no-results") =~ "No matching records"
    end

    test "names the query in the empty state", %{doc: doc} do
      assert text(doc, "#example-records-no-results") =~ "No records match “no match”."
    end

    test "offers to clear the search", %{doc: doc} do
      assert present?(doc, "#example-records-no-results-clear")
    end

    test "announces an empty range", %{missed: missed} do
      assert range(missed) == "0–0 of 0"
    end

    test "keeps the selected record in the inspector", %{missed: missed} do
      assert inspected(missed) =~ "R-001"
    end

    test "explains why the selected record remains", %{doc: doc} do
      assert text(doc, "p") =~ "The selected record is outside the current results."
    end
  end

  for {event, params} <- [
        {"record_select", %{"id" => "unknown"}},
        {"record_sort", %{"key" => "unknown"}},
        {"record_page", %{"page" => "invalid"}},
        {"record_size", %{"page_size" => "0"}}
      ] do
    @event event
    @params params

    test "an unknown #{event} value changes nothing", %{state: state} do
      selected = select(state, "R-001")

      assert event(selected, @event, @params) == selected
    end
  end

  test "the list_row example marks the selected row", %{state: state} do
    assert :list_row
           |> example(select(state, "R-173"))
           |> present?("#example-list-row-R-173[aria-selected=true]")
  end

  describe "the list example" do
    setup %{state: state} do
      %{selected: select(state, "R-173")}
    end

    test "narrows its records by search", %{state: state} do
      assert state |> search("R-173") |> in_list("#example-list-toolbar-count") =~ "1 results"
    end

    test "marks the selected row", %{selected: selected} do
      assert :list_inspector
             |> example(selected)
             |> present?("#example-list-item-R-173[aria-selected=true]")
    end

    test "announces the selection", %{selected: selected} do
      assert in_list(selected, "#example-list-selection") == "Selected R-173, Example 001."
    end

    test "shows the selected record's details", %{selected: selected} do
      assert in_list(selected, "#example-list-inspector #example-selected-record") =~ "R-173"
    end

    test "keeps the selection through another search", %{selected: selected} do
      assert selected |> search("Group 2") |> in_list("#example-list-selection") ==
               "Selected R-173, Example 001."
    end

    test "shows the no-results empty state", %{state: state} do
      assert state |> search("no match") |> in_list("#example-list-no-results") =~
               "No records match “no match”."
    end

    test "restores every record when its search is cleared", %{state: state} do
      cleared = state |> search("no match") |> search("")

      assert in_list(cleared, "#example-list-toolbar-count") =~ "200 results"
    end

    test "empties the search input when its search is cleared", %{state: state} do
      cleared = state |> search("no match") |> search("")

      assert :list_inspector
             |> example(cleared)
             |> present?("#example-list-toolbar-search[value='']")
    end

    test "keeps the selected row when its search is cleared", %{selected: selected} do
      cleared = selected |> search("no match") |> search("")

      assert :list_inspector
             |> example(cleared)
             |> present?("#example-list-item-R-173[aria-selected=true]")
    end
  end

  defp search(state, query), do: event(state, "record_search", %{"query" => query})
  defp select(state, id), do: event(state, "record_select", %{"id" => id})
  defp scores(state), do: Enum.map(state.records.rows, & &1.score)

  defp range(state), do: in_table(state, "#example-records-pagination-range")
  defp results(state), do: in_table(state, "#example-records-toolbar-count")
  defp selection(state), do: in_table(state, "#example-records-selection")
  defp inspected(state), do: in_table(state, "#example-selected-record")

  defp in_table(state, selector), do: :table_inspector |> example(state) |> text(selector)
  defp in_list(state, selector), do: :list_inspector |> example(state) |> text(selector)
end
