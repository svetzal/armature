defmodule Armature.Catalogue.BaselineExamples.AtomDemos.ButtonTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "an export starts", %{state: state} do
    started = event(state, "example:export")

    assert :button |> example(started) |> text("#example-export-status") ==
             "Exporting… Exports started: 1."
  end

  test "an export finishes", %{state: state} do
    finished = state |> event("example:export") |> event("example:export-finish")

    assert :button |> example(finished) |> text("#example-export-status") ==
             "Exports finished: 1."
  end
end
