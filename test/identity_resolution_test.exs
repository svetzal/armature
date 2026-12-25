defmodule Armature.IdentityResolutionTest do
  use ExUnit.Case, async: false

  alias Armature.Components.Atoms
  alias Armature.Components.Organisms
  alias Armature.Registry.Checks
  alias Armature.Registry.CompiledCalls
  alias Armature.Registry.Node
  alias Armature.Registry.Snapshot

  test "declared uses compare lexical module identities for same-named components" do
    calls = CompiledCalls.calls(Example.Compositions)

    nodes = [
      node(:first, Example.First, :text),
      node(:second, Example.Second, :text),
      node(:aliased, Example.Compositions, :aliased, [:first]),
      node(:renamed, Example.Compositions, :renamed, [:first]),
      node(:imported, Example.Compositions, :imported, [:first]),
      node(:scoped, Example.Compositions, :scoped, [:first]),
      node(:outside, Example.Compositions, :outside, [:first]),
      node(:unknown, Example.Compositions, :unknown)
    ]

    errors = Checks.markup_uses(snapshot(nodes))
    assert {:markup_mismatch, :scoped, [:first], [:second]} in errors
    assert {:markup_mismatch, :renamed, [:first], [:second]} in errors
    assert {:markup_mismatch, :imported, [:first], [:second]} in errors
    assert length(errors) == 4
    assert calls["outside"] == [{Example.First, :text}]
    assert calls["unknown"] == [{Example.Compositions, :missing}]
  end

  test "an alias applies only to calls after its declaration" do
    calls = CompiledCalls.calls(Example.Outer)
    assert calls["before"] == [{Example.First, :text}]
    assert calls["after_alias"] == [{Example.First, :text}, {Example.Second, :text}]
  end

  test "a function-local import stays inside its function" do
    calls = CompiledCalls.calls(Example.Outer)
    assert calls["local_import"] == [{Example.Second, :text}]
    assert calls["after_function"] == [{Example.First, :text}]
  end

  test "a block-local alias stays inside its block" do
    assert CompiledCalls.calls(Example.Outer)["branches"] == [
             {Example.First, :text},
             {Example.Second, :text}
           ]
  end

  test "a nested module leaves the outer scope unchanged" do
    assert CompiledCalls.calls(Example.Outer)["after_nested"] == [{Example.Second, :text}]
  end

  test "a nested module inherits the outer scope until it declares its own" do
    nested = CompiledCalls.calls(Example.Outer.Inner)
    assert nested["inherited"] == [{Example.Second, :text}]
    assert nested["changed"] == [{Example.First, :text}]
  end

  test "unresolved markup cannot satisfy even a uniquely named registry component" do
    nodes = [
      node(:first, Example.First, :text),
      node(:item, Example.Guarded, :item, [:first])
    ]

    assert Checks.markup_uses(snapshot(nodes)) == [
             {:markup_mismatch, :item, [:first],
              [
                {:unresolved_call, {Example.First, :mark}},
                {:unresolved_call, {Example.Guarded, :text}}
              ]}
           ]
  end

  test "a bare module name is not resolved through the enclosing namespace" do
    assert CompiledCalls.calls(Example.RepeatedImports)["item"] == [
             {Example.First, :text},
             {First, :text}
           ]
  end

  test "repeated imports do not claim locally defined components" do
    assert CompiledCalls.calls(Example.RepeatedImports)["imported"] == [
             {Example.First, :text},
             {Example.RepeatedImports, :mark}
           ]
  end

  test "a nested self alias in markup cannot credit a top-level namesake" do
    nodes = [
      node(:top, Inner, :text),
      node(:nested, Example.Outer.Inner, :text),
      node(:item, Example.Outer.Inner, :self_alias, [:top]),
      node(:self, Example.Outer.Inner, :self_module, [:nested])
    ]

    assert Checks.markup_uses(snapshot(nodes)) ==
             [{:markup_mismatch, :item, [:top], [:nested]}]
  end

  test "required aliases resolve to the required module in markup" do
    assert CompiledCalls.calls(Example.Required)["item"] == [{Example.Second, :text}]
  end

  test "a level's direct call into its nested module counts that module's markup" do
    assert CompiledCalls.calls(Organisms)["tabs"] == [{Atoms, :tab}]
  end

  test "a nested module's own component counts as the level's component" do
    calls = CompiledCalls.calls(Organisms)["date_picker"]

    assert {Organisms, :calendar} in calls
    refute {Organisms.Dates, :calendar} in calls
  end

  test "a direct call to an unrelated module is ignored" do
    assert CompiledCalls.calls(Example.DirectCalls)["unrelated"] == []
  end

  test "a consumer's direct call into its own nested module is ignored" do
    assert CompiledCalls.calls(Example.DirectCalls)["nested"] == []
  end

  test "missing debug info fails clearly rather than guessing identities" do
    assert_raise ArgumentError, ~r/debug info is required for Example.WithoutDebugInfo/, fn ->
      CompiledCalls.calls(Example.WithoutDebugInfo)
    end
  end

  defp snapshot(nodes) do
    %Snapshot{
      nodes: nodes,
      calls: Map.new(nodes, &{&1.module, CompiledCalls.calls(&1.module)})
    }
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
