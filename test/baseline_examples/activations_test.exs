defmodule Armature.Catalogue.BaselineExamples.ActivationsTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "an action adds one to the shared count", %{state: state} do
    assert event(state, "example:action").count == state.count + 1
  end
end
