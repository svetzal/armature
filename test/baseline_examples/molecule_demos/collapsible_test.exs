defmodule Armature.Catalogue.BaselineExamples.MoleculeDemos.CollapsibleTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "a closed section opens beside the open one", %{state: state} do
    opened = event(state, "example:section", %{"id" => "example-care"})

    assert opened.open_sections == MapSet.new(~w(example-shipping example-care))
  end

  test "an open section closes", %{state: state} do
    closed = event(state, "example:section", %{"id" => "example-shipping"})

    assert closed.open_sections == MapSet.new()
  end

  test "an unknown section is refused", %{state: state} do
    assert event(state, "example:section", %{"id" => "example-trace"}) == state
  end

  test "each redraw is counted", %{state: state} do
    assert event(state, "example:sections-redraw").sections_redrawn == 1
  end
end
