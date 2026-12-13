defmodule Armature.Catalogue.BaselineExamples.MoleculeDemos.ToolbarTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "adding counts an item", %{state: state} do
    assert act(state, "add").items == 1
  end

  test "adding is reported in words", %{state: state} do
    assert act(state, "add").toolbar_status == "Added an item. Items: 1."
  end

  test "deleting takes an item away", %{state: state} do
    assert (state |> act("add") |> act("add") |> act("delete")).items == 1
  end

  test "deleting is refused with no items", %{state: state} do
    assert act(state, "delete") == state
  end

  test "editing says it is not available", %{state: state} do
    assert act(state, "edit").toolbar_status == "Editing is not part of this preview."
  end

  test "hidden items are shown", %{state: state} do
    shown = act(state, "hidden")

    assert {shown.hidden_shown, shown.toolbar_status} == {true, "Hidden items shown."}
  end

  test "hidden items are concealed again", %{state: state} do
    concealed = state |> act("hidden") |> act("hidden")

    assert {concealed.hidden_shown, concealed.toolbar_status} ==
             {false, "Hidden items concealed."}
  end

  test "more actions says what would open", %{state: state} do
    assert act(state, "more").toolbar_status == "More actions would open here."
  end

  test "an unknown action is refused", %{state: state} do
    assert act(state, "explode") == state
  end

  defp act(state, action), do: event(state, "example:toolbar", %{"action" => action})
end
