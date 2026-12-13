defmodule Armature.Catalogue.BaselineExamples.MoleculeDemos.IdentifierTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "the next record takes the next number", %{state: state} do
    assert event(state, "example:next-record").identifier_record == 143
  end
end
