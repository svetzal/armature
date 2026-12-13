defmodule Armature.Catalogue.BaselineExamplesTest do
  use ExUnit.Case, async: true

  alias Armature.Catalogue.BaselineExamples

  test "state modules initialise distinct keys" do
    assert repeated(BaselineExamples.state_modules(), &Map.keys(&1.init())) == []
  end

  test "state modules own distinct events" do
    assert repeated(BaselineExamples.state_modules(), & &1.events()) == []
  end

  test "demonstrations have distinct example ids" do
    assert repeated(BaselineExamples.demo_modules(), &Map.keys(&1.examples())) == []
  end

  test "an unknown event leaves the state alone" do
    state = BaselineExamples.init()

    assert BaselineExamples.handle_event("example:unknown", %{}, state) == state
  end

  test "each state module ignores an event it does not own" do
    state = BaselineExamples.init()

    for module <- BaselineExamples.state_modules() do
      assert module.handle_event("example:unknown", %{}, state) == state
    end
  end

  defp repeated(modules, names) do
    all = Enum.flat_map(modules, names)
    Enum.uniq(all -- Enum.uniq(all))
  end
end
