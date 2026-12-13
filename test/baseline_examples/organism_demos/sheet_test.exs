defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.SheetTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "a known tree opens its sheet", %{state: state} do
    assert event(state, "example:sheet-open", %{"tree" => "Birch"}).sheet_tree == "Birch"
  end

  test "an unknown tree is refused", %{state: state} do
    assert event(state, "example:sheet-open", %{"tree" => "Willow"}) == state
  end

  test "closing the sheet clears its tree", %{state: state} do
    closed =
      state |> event("example:sheet-open", %{"tree" => "Birch"}) |> event("example:sheet-close")

    assert closed.sheet_tree == nil
  end

  test "the filters sheet opens", %{state: state} do
    assert event(state, "example:filters", %{"open" => "true"}).filters_open
  end

  test "the filters sheet closes", %{state: state} do
    closed =
      state
      |> event("example:filters", %{"open" => "true"})
      |> event("example:filters", %{"open" => "false"})

    refute closed.filters_open
  end
end
