defmodule Armature.Catalogue.BaselineExamples.MoleculeDemos.TraceTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "a closed trace opens", %{state: state} do
    assert state |> toggle("example-trace") |> open?("example-trace")
  end

  test "an open trace closes", %{state: state} do
    refute state |> toggle("example-trace") |> toggle("example-trace") |> open?("example-trace")
  end

  test "an unknown trace is refused", %{state: state} do
    assert toggle(state, "example-care") == state
  end

  test "the next step finishes the running one", %{state: state} do
    assert state |> next() |> steps() |> Enum.at(1) == {"Look up the customer", "done"}
  end

  test "the next step starts running", %{state: state} do
    assert state |> next() |> steps() |> List.last() == {"Check the open invoices", "running"}
  end

  test "the steps stop once every title is done", %{state: state} do
    finished = state |> next() |> next() |> next()

    assert next(finished) == finished
  end

  test "the working trace names its running step", %{state: state} do
    assert :trace |> example(state) |> text("#example-working") =~ "Working: Look up the customer"
  end

  test "a finished trace counts its steps", %{state: state} do
    finished = state |> next() |> next() |> next()

    assert :trace |> example(finished) |> text("#example-working") =~ "Worked through 4 steps"
  end

  defp toggle(state, id), do: event(state, "example:trace-toggle", %{"id" => id})
  defp next(state), do: event(state, "example:trace-next")
  defp steps(state), do: Enum.map(state.working_steps, &{&1.title, &1.state})

  defp open?(state, id),
    do:
      !(:trace
        |> example(state)
        |> LazyHTML.query("##{id} [aria-expanded=true]")
        |> Enum.empty?())
end
