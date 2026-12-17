defmodule Armature.Integration.RegistryFilesTest do
  @moduledoc "What a registry snapshot shows when it reads real documentation and test files."
  use ExUnit.Case, async: false

  alias Armature.Fixtures.Registry, as: Fixture
  alias Armature.Registry
  alias Armature.Registry.Checks

  test "snapshot reads optional documentation from its path" do
    snapshot = Registry.snapshot(Fixture, docs_path: "integration_test/support/components.md")
    assert Checks.docs(snapshot) == []
  end

  test "snapshot reads the test inventory from its glob" do
    snapshot =
      Registry.snapshot(Fixture,
        test_source_glob: "integration_test/registry_case_files_test.exs"
      )

    assert Checks.exercised(snapshot) == []
  end

  test "a test glob without matches leaves every component untested" do
    assert Checks.exercised(
             Registry.snapshot(Fixture,
               test_source_glob: "integration_test/support/no_matches_*.exs"
             )
           )
           |> length() == 7
  end
end
