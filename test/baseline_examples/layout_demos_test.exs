defmodule Armature.Catalogue.BaselineExamples.LayoutDemosTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "a reported position is kept", %{state: state} do
    assert event(state, "example:resize", %{"value" => 55}).split_value == 55
  end

  test "each reported position is counted", %{state: state} do
    assert event(state, "example:resize", %{"value" => 55}).split_reports == 1
  end

  test "a position that is not a number is refused", %{state: state} do
    assert event(state, "example:resize", %{"value" => "55"}) == state
  end
end
