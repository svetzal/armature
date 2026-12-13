defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.TabsTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "a known record tab is selected", %{state: state} do
    assert event(state, "example:tab", %{"tab" => "growth"}).tab == "growth"
  end

  test "an unknown record tab is refused", %{state: state} do
    assert event(state, "example:tab", %{"tab" => "birch"}) == state
  end

  test "a known tree tab is selected", %{state: state} do
    assert event(state, "example:tree-tab", %{"tab" => "birch"}).tree_tab == "birch"
  end

  test "an unknown tree tab is refused", %{state: state} do
    assert event(state, "example:tree-tab", %{"tab" => "growth"}) == state
  end

  test "each refresh is counted", %{state: state} do
    assert event(state, "example:tabs-refresh").tabs_refreshed == 1
  end
end
