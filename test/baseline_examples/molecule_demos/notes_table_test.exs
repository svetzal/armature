defmodule Armature.Catalogue.BaselineExamples.MoleculeDemos.NotesTableTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "ordering by name reverses the rows", %{state: state} do
    assert order(state).note_rows == ~w(Cedar Birch Alder)
  end

  test "ordering by name again puts the rows back", %{state: state} do
    assert state |> order() |> order() == state
  end

  test "a note opens beside another", %{state: state} do
    opened = state |> toggle("Alder") |> toggle("Birch")

    assert opened.open_notes == MapSet.new(~w(Alder Birch))
  end

  test "an open note closes", %{state: state} do
    assert state |> toggle("Alder") |> toggle("Alder") == state
  end

  test "a draft is kept for its own row", %{state: state} do
    assert write(state, "example:draft-note", "Alder").drafts == %{"Alder" => "Tall"}
  end

  test "a saved note is kept for its own row", %{state: state} do
    assert write(state, "example:save-note", "Alder").notes == %{"Alder" => "Tall"}
  end

  test "saving drops the draft", %{state: state} do
    saved = state |> write("example:draft-note", "Alder") |> write("example:save-note", "Alder")

    assert saved.drafts == %{}
  end

  test "Cedar does not open", %{state: state} do
    assert toggle(state, "Cedar") == state
  end

  test "Cedar takes no draft", %{state: state} do
    assert write(state, "example:draft-note", "Cedar") == state
  end

  test "Cedar takes no note", %{state: state} do
    assert write(state, "example:save-note", "Cedar") == state
  end

  defp order(state), do: event(state, "example:order-notes", %{"key" => "name"})
  defp toggle(state, id), do: event(state, "example:toggle-note", %{"id" => id})
  defp write(state, name, id), do: event(state, name, %{"record" => id, "note" => "Tall"})
end
