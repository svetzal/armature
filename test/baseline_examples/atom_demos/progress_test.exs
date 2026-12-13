defmodule Armature.Catalogue.BaselineExamples.AtomDemos.ProgressTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "the import advances by a quarter", %{state: state} do
    assert event(state, "example:import").imported == 2
  end

  test "the import stops at its whole", %{state: state} do
    assert event(%{state | imported: 4}, "example:import").imported == 4
  end

  test "a reset empties the import", %{state: state} do
    assert event(state, "example:import-reset").imported == 0
  end
end
