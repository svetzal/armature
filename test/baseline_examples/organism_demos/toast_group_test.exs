defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.ToastGroupTest do
  use Armature.Catalogue.ExampleCase, async: true

  for {kind, words} <- [
        {"info", "The example record is open in another tab."},
        {"success", "Saved the example record."},
        {"warning", "The example record has unsaved changes."},
        {"error", "Could not save the example record."}
      ] do
    test "a toast of kind #{kind} has its own words", %{state: state} do
      shown = event(state, "example:toast", %{"kind" => unquote(kind)})

      assert shown.toasts == %{unquote(kind) => unquote(words <> " (1)")}
    end
  end

  test "each toast carries the next number", %{state: state} do
    shown =
      state
      |> event("example:toast", %{"kind" => "info"})
      |> event("example:toast", %{"kind" => "info"})

    assert shown.toasts["info"] =~ "(2)"
  end

  test "an unknown kind is refused", %{state: state} do
    assert event(state, "example:toast", %{"kind" => "fanfare"}) == state
  end

  test "clearing a toast leaves the others", %{state: state} do
    cleared =
      state
      |> event("example:toast", %{"kind" => "info"})
      |> event("example:toast", %{"kind" => "error"})
      |> event("example:clear-toast", %{"key" => "info"})

    assert Map.keys(cleared.toasts) == ["error"]
  end
end
