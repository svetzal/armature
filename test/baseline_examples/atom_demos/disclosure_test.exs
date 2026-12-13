defmodule Armature.Catalogue.BaselineExamples.AtomDemos.DisclosureTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "the button shows its content", %{state: state} do
    assert event(state, "example:disclosure").disclosed
  end

  test "the button hides its content again", %{state: state} do
    refute (state |> event("example:disclosure") |> event("example:disclosure")).disclosed
  end
end
