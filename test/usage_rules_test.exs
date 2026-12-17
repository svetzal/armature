defmodule Armature.UsageRulesTest do
  # usage-rules.md is read by agents in consuming applications. Every name it
  # gives them must exist, or they will build against an API that is not there.
  # These tests prove how names are read, on inline text;
  # integration_test/usage_rules_files_test.exs holds the real file to them.
  use ExUnit.Case, async: true

  alias Armature.UsageRules

  test "the rules file ships in the Hex package" do
    files = Mix.Project.config()[:package][:files]
    assert "usage-rules.md" in files
  end

  test "module names are read once each" do
    text = "Use `Armature.Components` and `Armature.Tokens.Values`, then `Armature.Components`."

    assert UsageRules.module_names(text) == ["Armature.Components", "Armature.Tokens.Values"]
  end

  test "an existing module is found" do
    assert UsageRules.module_exists?("Armature.Tokens.Values")
  end

  test "a missing module is reported" do
    refute UsageRules.module_exists?("Armature.ExampleMissing")
  end

  test "every function named in the rules is exported" do
    for {module, function, arity} <- [
          {Armature.Tokens.Values, :check!, 1},
          {Armature.UI.Registry, :nodes, 0},
          {Armature.UI.Registry, :modules, 0},
          {Armature.Catalogue.BaselineExamples, :examples, 1},
          {Armature.Catalogue.BaselineExamples, :init, 0},
          {Armature.Catalogue.BaselineExamples, :handle_event, 3}
        ] do
      Code.ensure_loaded!(module)

      assert function_exported?(module, function, arity),
             "#{inspect(module)}.#{function}/#{arity}"
    end

    Code.ensure_loaded!(Armature.Catalogue.Router)
    assert macro_exported?(Armature.Catalogue.Router, :armature_catalogue, 2)

    callbacks = Armature.Registry.behaviour_info(:callbacks)
    assert {:nodes, 0} in callbacks and {:modules, 0} in callbacks

    example_callbacks = Armature.Catalogue.Examples.behaviour_info(:callbacks)

    for callback <- [examples: 1, init: 0, handle_event: 3],
        do: assert(callback in example_callbacks)
  end

  test "backticked names drop their attribute values" do
    text = ~S(Set `variant="primary"` or `rows={@rows}` on `button`.)

    assert UsageRules.backticked_names(text) == ["variant", "rows", "button"]
  end

  test "a component attribute name is known" do
    assert UsageRules.unknown_names("Pass `label` to `button`.") == []
  end

  test "a name outside the component API is reported" do
    assert UsageRules.unknown_names("Pass `example_missing` to `button`.") == ["example_missing"]
  end

  test "an HTML term is not reported" do
    assert UsageRules.unknown_names("Render a `textarea`.") == []
  end

  test "node fields named in the rules exist on the struct" do
    fields = %Armature.Registry.Node{id: :x, level: :atom, module: X, function: :x, purpose: ""}

    for field <- ~w(id level module function purpose uses)a do
      assert Map.has_key?(fields, field)
    end
  end
end
