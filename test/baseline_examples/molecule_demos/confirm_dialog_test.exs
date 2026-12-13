defmodule Armature.Catalogue.BaselineExamples.MoleculeDemos.ConfirmDialogTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "removing asks first", %{state: state} do
    asked = ask(state, "Birch")

    assert {asked.confirming, asked.trees} == {"Birch", ~w(Alder Birch Cedar)}
  end

  test "asking about an unknown tree is refused", %{state: state} do
    assert ask(state, "Willow") == state
  end

  test "keeping leaves the tree in the list", %{state: state} do
    kept = state |> ask("Birch") |> event("example:keep")

    assert kept.trees == ~w(Alder Birch Cedar)
  end

  test "keeping is reported in words", %{state: state} do
    assert (state |> ask("Birch") |> event("example:keep")).confirm_status == "Kept Birch."
  end

  test "removing takes the tree out", %{state: state} do
    assert (state |> ask("Birch") |> event("example:remove")).trees == ~w(Alder Cedar)
  end

  test "removing closes the question", %{state: state} do
    assert (state |> ask("Birch") |> event("example:remove")).confirming == nil
  end

  test "keeping does nothing when nothing is being confirmed", %{state: state} do
    assert event(state, "example:keep") == state
  end

  test "removing does nothing when nothing is being confirmed", %{state: state} do
    assert event(state, "example:remove") == state
  end

  test "restoring brings every tree back", %{state: state} do
    restored =
      state |> ask("Birch") |> event("example:remove") |> event("example:restore-trees")

    assert restored.trees == ~w(Alder Birch Cedar)
  end

  defp ask(state, name), do: event(state, "example:ask-remove", %{"name" => name})
end
