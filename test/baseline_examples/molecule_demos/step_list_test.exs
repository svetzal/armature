defmodule Armature.Catalogue.BaselineExamples.MoleculeDemos.StepListTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "the launch starts with its second stage running", %{state: state} do
    assert stages(state) == ~w(done running waiting waiting)
  end

  test "the third stage fails when the launch reaches it", %{state: state} do
    assert state |> advance() |> stages() == ~w(done done error waiting)
  end

  test "the last stage runs after the third", %{state: state} do
    assert state |> advance() |> advance() |> stages() == ~w(done done done running)
  end

  test "the launch starts over after its last stage", %{state: state} do
    assert state |> advance() |> advance() |> advance() |> stages() ==
             ~w(running waiting waiting waiting)
  end

  defp advance(state), do: event(state, "example:launch-advance")

  defp stages(state) do
    for class <- :step_list |> example(state) |> classes() do
      class |> String.split() |> List.last() |> String.replace_prefix("armature-step-", "")
    end
  end

  defp classes(document),
    do: document |> LazyHTML.query("#example-launch > li") |> LazyHTML.attribute("class")
end
