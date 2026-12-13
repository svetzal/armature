defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.TreeViewTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "a collapsed folder expands", %{state: state} do
    expanded = event(state, "example:files-expand", %{"keys" => ["lib"], "expanded" => "true"})

    assert expanded.files_expanded == ["docs", "lib"]
  end

  test "an expanded folder collapses", %{state: state} do
    collapsed = event(state, "example:files-expand", %{"keys" => ["docs"], "expanded" => "false"})

    assert collapsed.files_expanded == []
  end

  test "a selected file replaces the last one", %{state: state} do
    selected =
      state
      |> event("example:files-select", %{"keys" => ["readme"]})
      |> event("example:files-select", %{"keys" => ["mix"]})

    assert :tree_view |> example(selected) |> text("#example-files-chosen") ==
             "Selected: mix.exs."
  end

  test "loading gives the archive its files", %{state: state} do
    loaded =
      state
      |> event("example:files-load")
      |> event("example:files-select", %{"keys" => ["2025"]})

    assert :tree_view |> example(loaded) |> text("#example-files-chosen") ==
             "Selected: 2025.md."
  end

  test "a region expands", %{state: state} do
    expanded =
      event(state, "example:regions-expand", %{"keys" => ["europe"], "expanded" => "true"})

    assert expanded.regions_expanded == ["north-america", "europe"]
  end

  test "selected regions are named in the order of the tree", %{state: state} do
    selected =
      event(state, "example:regions-select", %{"keys" => ~w(spain canada), "selected" => "true"})

    assert :tree_view |> example(selected) |> text("#example-regions-chosen") ==
             "Selected: Canada, Spain."
  end

  test "a selected region is taken out again", %{state: state} do
    remaining =
      state
      |> event("example:regions-select", %{"keys" => ~w(canada spain), "selected" => "true"})
      |> event("example:regions-select", %{"keys" => ["canada"], "selected" => "false"})

    assert remaining.regions_selected == ["spain"]
  end
end
