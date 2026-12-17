defmodule Armature.ConsumerCaseTest do
  use Armature.RegistryCase, registry: Armature.Fixtures.Registry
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

  describe "checks for consumer options" do
    test "a consumer without options gets the six base checks" do
      assert length(Armature.RegistryCase.checks([])) == 6
    end

    test "a documentation path adds the documentation check" do
      assert {:docs, "registry matches documentation tables"} in Armature.RegistryCase.checks(
               docs_path: "docs.md"
             )
    end

    test "a test source glob adds the inventory check" do
      assert {:exercised, "registry components appear in tests"} in Armature.RegistryCase.checks(
               test_source_glob: "test/**/*_test.exs"
             )
    end

    test "extra builtins add no check" do
      assert Armature.RegistryCase.checks(extra_builtins: ["example_builtin"]) ==
               Armature.RegistryCase.checks([])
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
