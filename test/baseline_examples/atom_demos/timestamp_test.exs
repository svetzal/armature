defmodule Armature.Catalogue.BaselineExamples.AtomDemos.TimestampTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "observing again moves the moment", %{state: state} do
    assert event(state, "example:observe").observed_at == ~U[2026-09-26 14:10:00Z]
  end
end
