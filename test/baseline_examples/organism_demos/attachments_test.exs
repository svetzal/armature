defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.AttachmentsTest do
  use Armature.Catalogue.ExampleCase, async: true

  @photos "example-attached-photos"
  @added "example-attached-new-1"

  test "a removed file leaves the others", %{state: state} do
    removed = event(state, "example:attachment-remove", %{"id" => @photos})

    assert Enum.map(removed.attached, & &1.id) ==
             ~w(example-attached-invoice example-attached-schedule)
  end

  test "an added file starts with no known amount", %{state: state} do
    assert %{state: "uploading", progress: nil} =
             state |> event("example:attachment-add") |> file(@added)
  end

  test "each added file takes the next number", %{state: state} do
    added = state |> event("example:attachment-add") |> event("example:attachment-add")

    assert added.attached |> Enum.take(-2) |> Enum.map(& &1.name) == ~w(scan-1.pdf scan-2.pdf)
  end

  test "an upload with no known amount learns it", %{state: state} do
    assert (state |> event("example:attachment-add") |> continue() |> file(@added)).progress == 30
  end

  test "an upload moves on by thirty", %{state: state} do
    assert (state |> continue() |> file(@photos)).progress == 70
  end

  test "an upload that reaches the whole is ready", %{state: state} do
    assert (state |> continue() |> continue() |> file(@photos)).state == "ready"
  end

  test "a ready upload opens", %{state: state} do
    assert (state |> continue() |> continue() |> file(@photos)).href ==
             "https://example.com/files/north-wall-before-the-panel-upgrade-site-photos-batch-one.jpg"
  end

  test "a ready upload has no progress", %{state: state} do
    refute state |> continue() |> continue() |> file(@photos) |> Map.has_key?(:progress)
  end

  test "a ready file is left as it was", %{state: state} do
    assert state |> continue() |> file("example-attached-invoice") ==
             file(state, "example-attached-invoice")
  end

  test "a failed file is left as it was", %{state: state} do
    assert state |> continue() |> file("example-attached-schedule") ==
             file(state, "example-attached-schedule")
  end

  defp continue(state), do: event(state, "example:attachment-continue")
  defp file(state, id), do: Enum.find(state.attached, &(&1.id == id))
end
