defmodule Armature.Integration.ConsumerOptionsCaseTest do
  use Armature.RegistryCase,
    registry: Armature.Fixtures.Registry,
    extra_builtins: ["example_builtin"],
    docs_path: "integration_test/support/components.md",
    test_source_glob: "integration_test/registry_case_files_test.exs"

  import Phoenix.LiveViewTest
  alias Armature.Fixtures.Compositions
  alias Armature.Fixtures.Elements

  test "consumer renders every registered component" do
    for component <- [
          &Elements.text/1,
          &Elements.mark/1,
          &Compositions.row/1,
          &Compositions.group/1,
          &Compositions.section/1,
          &Compositions.region/1,
          &Compositions.page/1
        ] do
      assert render_component(component, label: "Example")
             |> LazyHTML.from_fragment()
             |> LazyHTML.text() =~ "Example"
    end
  end
end

defmodule Armature.Integration.RegistryCaseFilesContractTest do
  use ExUnit.Case, async: true

  describe "a consumer with options" do
    setup do
      %{tests: Armature.Integration.ConsumerOptionsCaseTest.__ex_unit__().tests}
    end

    test "gets its optional tests beside one per check", %{tests: tests} do
      assert length(tests) == 9
    end

    test "gets the documentation test", %{tests: tests} do
      assert Enum.any?(tests, &(&1.name == :"test registry matches documentation tables"))
    end

    test "gets the test inventory test", %{tests: tests} do
      assert Enum.any?(tests, &(&1.name == :"test registry components appear in tests"))
    end
  end
end
