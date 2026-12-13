defmodule Armature.Catalogue.BaselineExamples.MenuChoiceTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "a menu action is reported in words", %{state: state} do
    assert event(state, "example:menu", %{"action" => "Archived"}).menu_status ==
             "Archived the example record."
  end

  test "an unknown menu action is refused", %{state: state} do
    assert event(state, "example:menu", %{"action" => "Exploded"}) == state
  end
end
