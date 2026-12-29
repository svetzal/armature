defmodule Armature.Catalogue.BaselineExamples.ActivationsTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "an action adds one to the shared count", %{state: state} do
    assert event(state, "example:action").count == state.count + 1
  end

  test "the button example reports its activations", %{state: state} do
    activated = event(state, "example:action")

    assert :button |> example(activated) |> text("p[role=status]") =~ "Activated 1 times."
  end

  test "the empty state example reports its additions", %{state: state} do
    activated = event(state, "example:action")

    assert :empty_state |> example(activated) |> text("p[role=status]") =~ "Added 1 items."
  end
end
