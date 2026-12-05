defmodule Armature.Catalogue.BaselineExamplesTest do
  use ExUnit.Case, async: true

  alias Armature.Catalogue.BaselineExamples.AtomDemos
  alias Armature.Catalogue.BaselineExamples.MoleculeDemos
  alias Armature.Catalogue.BaselineExamples.OrganismDemos
  alias Armature.Catalogue.BaselineExamples.RecordBrowser

  test "state modules initialise distinct keys" do
    keys =
      Enum.flat_map(
        [RecordBrowser, AtomDemos, MoleculeDemos, OrganismDemos],
        &Map.keys(&1.init())
      )

    assert keys -- Enum.uniq(keys) == []
  end
end
