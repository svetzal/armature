defmodule Armature.Integration.IdentityInventoryTest do
  @moduledoc """
  What the compilation tracer records for real fixture files compiled in this
  run. The tracer's bookkeeping is proven on plain data in
  `test/tracer_test.exs`.
  """
  use ExUnit.Case, async: false

  alias Armature.Registry.Checks
  alias Armature.Registry.Node
  alias Armature.Registry.Snapshot
  alias Armature.Registry.TestTracer

  setup_all do
    for path <- Path.wildcard("integration_test/support/inventory/*.exs") do
      Code.require_file(path)
    end

    :ok
  end

  test "test inventory requires the exact lexical module identity of same-named components" do
    nodes = [node(:first, Example.First, :text), node(:second, Example.Second, :text)]

    for file <- [
          "first",
          "alias",
          "renamed",
          "imported",
          "imported_call",
          "remote_call",
          "markup",
          "scoped"
        ] do
      inventory = TestTracer.inventory("integration_test/support/inventory/#{file}.exs")

      assert Checks.exercised(%Snapshot{nodes: nodes, test_source: inventory}) ==
               [{:untested_component, :second}]
    end

    assert Checks.exercised(%Snapshot{nodes: nodes, test_source: MapSet.new()}) ==
             [{:untested_component, :first}, {:untested_component, :second}]
  end

  test "test inventory credits only the module each lexical scope resolves to" do
    nodes = [node(:first, Example.First, :text), node(:second, Example.Second, :text)]
    inventory = TestTracer.inventory("integration_test/support/inventory/second.exs")

    assert Checks.exercised(%Snapshot{nodes: nodes, test_source: inventory}) ==
             [{:untested_component, :first}]
  end

  test "function-local declarations cannot exercise a call outside that function" do
    nodes = [node(:first, Example.First, :text), node(:second, Example.Second, :text)]
    inventory = TestTracer.inventory("integration_test/support/inventory/local_scope.exs")

    assert Checks.exercised(%Snapshot{nodes: nodes, test_source: inventory}) ==
             [{:untested_component, :first}, {:untested_component, :second}]
  end

  test "test source files have independent lexical scopes" do
    nodes = [node(:first, Example.First, :text), node(:second, Example.Second, :text)]
    inventory = TestTracer.inventory("integration_test/support/inventory/independent.exs")

    assert Checks.exercised(%Snapshot{nodes: nodes, test_source: inventory}) ==
             [{:untested_component, :first}, {:untested_component, :second}]
  end

  test "a nested self capture in tests cannot credit a top-level namesake" do
    inventory = TestTracer.inventory("integration_test/support/inventory/nested.exs")

    assert Checks.exercised(%Snapshot{
             nodes: [
               node(:top, Inner, :text),
               node(:nested, Example.Inventory.Outer.Inner, :text)
             ],
             test_source: inventory
           }) == [{:untested_component, :top}]
  end

  test "an ambiguous import fails to compile without inventing identities" do
    assert_rejected_without_identities("integration_test/support/invalid/ambiguous.exs")
  end

  test "a missing local component fails to compile without inventing identities" do
    assert_rejected_without_identities("integration_test/support/invalid/missing.exs")
  end

  test "synchronous inventory sees captures from all separately compiled test files" do
    nodes = [node(:first, Example.First, :text), node(:second, Example.Second, :text)]
    inventory = TestTracer.inventory("integration_test/inventory_*_test.exs")
    assert Checks.exercised(%Snapshot{nodes: nodes, test_source: inventory}) == []
  end

  test "required aliases resolve to the required module in the test inventory" do
    inventory = TestTracer.inventory("integration_test/support/inventory/required.exs")

    assert Checks.exercised(%Snapshot{
             nodes: [node(:first, Example.First, :text), node(:second, Example.Second, :text)],
             test_source: inventory
           }) == [{:untested_component, :first}]
  end

  defp assert_rejected_without_identities(path) do
    output =
      ExUnit.CaptureIO.capture_io(:stderr, fn ->
        assert_raise CompileError, fn -> Code.compile_file(path) end
      end)

    assert output =~ "text/1"
    assert TestTracer.inventory(path) == MapSet.new()
  end

  defp node(id, module, function, uses \\ []) do
    %Node{
      id: id,
      module: module,
      function: function,
      level: :molecule,
      purpose: "Demonstrates identity resolution.",
      uses: uses
    }
  end
end
