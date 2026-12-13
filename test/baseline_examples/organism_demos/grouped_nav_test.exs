defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.GroupedNavTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "a choice sets the destination", %{state: state} do
    chosen = event(state, "example:choose", %{"destination" => "#catalogue-usage"})

    assert chosen.destination == "#catalogue-usage"
  end
end
