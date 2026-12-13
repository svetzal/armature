defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.TreeGridTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "the rows start by name ascending", %{state: state} do
    assert top_rows(state) == ~w(archive docs lib mix scratch)
  end

  test "sorting by name again puts the rows descending", %{state: state} do
    assert state |> sort("name") |> top_rows() == ~w(scratch mix lib docs archive)
  end

  test "sorting by size puts the rows ascending", %{state: state} do
    assert state |> load() |> sort("size") |> top_rows() == ~w(scratch mix archive docs lib)
  end

  test "sorting by size again puts the rows descending", %{state: state} do
    assert state |> load() |> sort("size") |> sort("size") |> top_rows() ==
             ~w(lib docs archive mix scratch)
  end

  test "a folder that has not loaded has no size", %{state: state} do
    assert :tree_grid |> example(state) |> text("#example-grid-row-archive td:last-child") ==
             "0 B"
  end

  test "children sort within their own folder", %{state: state} do
    assert state |> sort("name") |> rows() == ~w(scratch mix lib docs guides readme archive)
  end

  test "a folder expands", %{state: state} do
    expanded = event(state, "example:grid-expand", %{"keys" => ["lib"], "expanded" => "true"})

    assert expanded.grid_expanded == ["docs", "lib"]
  end

  test "a folder collapses", %{state: state} do
    collapsed = event(state, "example:grid-expand", %{"keys" => ["docs"], "expanded" => "false"})

    assert collapsed.grid_expanded == []
  end

  test "a selected row is named", %{state: state} do
    selected = event(state, "example:grid-select", %{"keys" => ["readme"]})

    assert :tree_grid |> example(selected) |> text("#example-grid-chosen") ==
             "Selected: README.md."
  end

  test "a selection of several rows is refused", %{state: state} do
    assert event(state, "example:grid-select", %{"keys" => ["readme", "mix"]}) == state
  end

  defp rows(state), do: keys(state, "#example-grid tbody tr")
  defp top_rows(state), do: keys(state, "#example-grid tbody tr[aria-level='1']")

  defp keys(state, selector),
    do: :tree_grid |> example(state) |> LazyHTML.query(selector) |> LazyHTML.attribute("data-key")

  defp load(state), do: event(state, "example:grid-load")
  defp sort(state, key), do: event(state, "example:grid-sort", %{"key" => key})
end
