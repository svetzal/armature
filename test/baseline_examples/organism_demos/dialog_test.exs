defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.DialogTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "a known dialog opens", %{state: state} do
    assert event(state, "example:dialog-open", %{"dialog" => "details"}).dialog == "details"
  end

  test "an unknown dialog is refused", %{state: state} do
    assert event(state, "example:dialog-open", %{"dialog" => "secrets"}) == state
  end

  test "opening again drops the name left unsaved", %{state: state} do
    reopened =
      state
      |> event("example:rename", %{"rename" => %{"name" => " "}})
      |> event("example:dialog-open", %{"dialog" => "rename"})

    assert reopened.rename_form[:name].value == "Example record"
  end

  test "opening again drops an earlier error", %{state: state} do
    reopened =
      state
      |> event("example:rename", %{"rename" => %{"name" => " "}})
      |> event("example:dialog-open", %{"dialog" => "rename"})

    assert reopened.rename_form[:name].errors == []
  end

  test "closing shows no dialog", %{state: state} do
    closed =
      state
      |> event("example:dialog-open", %{"dialog" => "about"})
      |> event("example:dialog-close")

    assert closed.dialog == nil
  end

  test "a blank name gives an error", %{state: state} do
    refused = event(state, "example:rename", %{"rename" => %{"name" => "  "}})

    assert refused.rename_form[:name].errors == [{"Enter a name.", []}]
  end

  test "a blank name keeps the dialog open", %{state: state} do
    refused =
      state
      |> event("example:dialog-open", %{"dialog" => "rename"})
      |> event("example:rename", %{"rename" => %{"name" => ""}})

    assert refused.dialog == "rename"
  end

  test "a new name is trimmed", %{state: state} do
    renamed = event(state, "example:rename", %{"rename" => %{"name" => "  New name "}})

    assert renamed.record_name == "New name"
  end

  test "a new name closes the dialog", %{state: state} do
    renamed =
      state
      |> event("example:dialog-open", %{"dialog" => "rename"})
      |> event("example:rename", %{"rename" => %{"name" => "New name"}})

    assert renamed.dialog == nil
  end
end
