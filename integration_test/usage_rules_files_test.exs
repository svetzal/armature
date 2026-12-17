defmodule Armature.Integration.UsageRulesFilesTest do
  # usage-rules.md is read by agents in consuming applications. Every name it
  # gives them must exist, or they will build against an API that is not there.
  use ExUnit.Case, async: true

  alias Armature.UsageRules

  setup_all do
    %{rules: File.read!("usage-rules.md")}
  end

  test "every Armature module named in the rules exists", %{rules: rules} do
    for module <- UsageRules.module_names(rules) do
      assert UsageRules.module_exists?(module), "#{module} does not exist"
    end
  end

  test "every backticked name exists in the component API", %{rules: rules} do
    assert UsageRules.backticked_names(rules) != []

    assert UsageRules.unknown_names(rules) == [],
           "names in usage-rules.md with no matching component, attr or slot: " <>
             inspect(UsageRules.unknown_names(rules))
  end
end
