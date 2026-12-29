defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.GroupedNavTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "a choice sets the destination", %{state: state} do
    chosen = event(state, "example:choose", %{"destination" => "#catalogue-usage"})

    assert chosen.destination == "#catalogue-usage"
  end

  test "the chosen destination is announced", %{state: state} do
    chosen = event(state, "example:choose", %{"destination" => "#catalogue-used-by"})

    assert :grouped_nav |> example(chosen) |> text("p[role=status]") ==
             "Selected destination: #catalogue-used-by"
  end
end
