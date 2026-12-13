defmodule Armature.Catalogue.BaselineExamples.MoleculeDemos.SegmentedControlTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "the calendar accepts an offered view", %{state: state} do
    assert event(state, "example:calendar-view", %{"view" => "month"}).calendar_view == "month"
  end

  test "the calendar ignores an unknown view", %{state: state} do
    assert event(state, "example:calendar-view", %{"view" => "other"}) == state
  end
end
