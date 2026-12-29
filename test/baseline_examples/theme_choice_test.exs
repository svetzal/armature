defmodule Armature.Catalogue.BaselineExamples.ThemeChoiceTest do
  use Armature.Catalogue.ExampleCase, async: true

  import Armature.MarkupHelpers, only: [present?: 2]

  test "a known theme is chosen", %{state: state} do
    assert event(state, "example:theme", %{"theme" => "dark"}).theme == "dark"
  end

  test "the chosen theme is checked", %{state: state} do
    chosen = event(state, "example:theme", %{"theme" => "dark"})

    assert :theme_switch |> example(chosen) |> present?("#example-theme-dark[checked]")
  end

  test "the chosen theme is announced", %{state: state} do
    chosen = event(state, "example:theme", %{"theme" => "dark"})

    assert :theme_switch |> example(chosen) |> text("p[role=status]") == "Selected theme: dark"
  end

  test "an unknown theme is refused", %{state: state} do
    assert event(state, "example:theme", %{"theme" => "sepia"}) == state
  end
end
