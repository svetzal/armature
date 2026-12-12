defmodule Armature.ConsumerCaseTest do
  use Armature.RegistryCase, registry: Armature.Fixtures.Registry
end

defmodule Armature.ConsumerOptionsCaseTest do
  use Armature.RegistryCase,
    registry: Armature.Fixtures.Registry,
    extra_builtins: ["example_builtin"],
    docs_path: "test/support/components.md",
    test_source_glob: "test/registry_case_test.exs"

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

defmodule Armature.RegistryCaseContractTest do
  use ExUnit.Case, async: true

  describe "a consumer without options" do
    setup do
      %{tests: Armature.ConsumerCaseTest.__ex_unit__().tests}
    end

    test "gets one test per check", %{tests: tests} do
      assert length(tests) == 6
    end

    test "gets no documentation test", %{tests: tests} do
      refute Enum.any?(tests, &(&1.name == :"test registry matches documentation tables"))
    end
  end

  describe "a consumer with options" do
    setup do
      %{tests: Armature.ConsumerOptionsCaseTest.__ex_unit__().tests}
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

  describe "a consumer's failure" do
    setup do
      snapshot = Armature.Registry.snapshot(Armature.Fixtures.Registry)
      [node | _] = snapshot.nodes
      snapshot = %{snapshot | nodes: [node | snapshot.nodes]}

      error =
        assert_raise ExUnit.AssertionError, fn ->
          Armature.ConsumerCaseTest."test registry ids are unique"(%{armature_registry: snapshot})
        end

      %{message: error.message}
    end

    test "names the check", %{message: message} do
      assert message =~ "registry ids are unique"
    end

    test "includes the specific violation", %{message: message} do
      assert message =~ "{:duplicate_id, :text, 2}"
    end
  end
end
