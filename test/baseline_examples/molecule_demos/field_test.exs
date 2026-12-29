defmodule Armature.Catalogue.BaselineExamples.MoleculeDemos.FieldTest do
  use Armature.Catalogue.ExampleCase, async: true

  import Armature.MarkupHelpers, only: [present?: 2]

  test "a blank name errors while it is being typed", %{state: state} do
    assert validate(state, " ").form[:name].errors == [{"Enter a name.", []}]
  end

  test "a name clears the error", %{state: state} do
    assert (state |> validate("") |> validate("Ada")).form[:name].errors == []
  end

  test "typing does not save", %{state: state} do
    refute validate(state, "Ada").saved
  end

  test "a named sample saves", %{state: state} do
    assert save(state, %{"name" => "Ada"}).saved
  end

  test "a blank name does not save", %{state: state} do
    refute save(state, %{"name" => ""}).saved
  end

  test "a missing name does not save", %{state: state} do
    refute save(state, %{}).saved
  end

  test "a blank name is marked invalid on save", %{state: state} do
    assert :field
           |> example(save(state, %{"name" => ""}))
           |> present?("#sample_name[aria-invalid=true]")
  end

  test "a corrected name is no longer marked invalid", %{state: state} do
    corrected = state |> save(%{"name" => ""}) |> validate("Sample")

    refute :field |> example(corrected) |> present?("#sample_name[aria-invalid=true]")
  end

  test "a saved sample is announced", %{state: state} do
    assert :field
           |> example(save(state, %{"name" => "Sample"}))
           |> present?("#example-saved[role=status]")
  end

  test "the updates switch turns on", %{state: state} do
    assert event(state, "example:updates", %{"updates" => "true"}).updates
  end

  test "the sliders report both values", %{state: state} do
    moved = slide(state, "25")

    assert {moved.brightness, moved.distance} == {"55", "25"}
  end

  test "a distance of 40 km has no error", %{state: state} do
    refute :field |> example(slide(state, "40")) |> text("#example-sliders") =~
             "Choose 40 km or less."
  end

  test "a distance past 40 km shows an error", %{state: state} do
    assert :field |> example(slide(state, "41")) |> text("#example-sliders") =~
             "Choose 40 km or less."
  end

  defp validate(state, name),
    do: event(state, "example:validate", %{"sample" => %{"name" => name}})

  defp save(state, params), do: event(state, "example:save", %{"sample" => params})

  defp slide(state, distance),
    do: event(state, "example:sliders", %{"brightness" => "55", "distance" => distance})
end
