defmodule Armature.Catalogue.BaselineExamples.ThemeChoiceTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "a known theme is chosen", %{state: state} do
    assert event(state, "example:theme", %{"theme" => "dark"}).theme == "dark"
  end

  test "an unknown theme is refused", %{state: state} do
    assert event(state, "example:theme", %{"theme" => "sepia"}) == state
  end
end
