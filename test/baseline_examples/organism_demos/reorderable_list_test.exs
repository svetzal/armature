defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.ReorderableListTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "a queue moves to the position asked for", %{state: state} do
    moved = event(state, "example:reorder", %{"id" => "example-queue-inbox", "position" => 3})

    assert moved.queues == ~w(Invoices Receipts Inbox Contracts Reports Drafts Archive)
  end

  test "a move is reported in words", %{state: state} do
    moved = event(state, "example:reorder", %{"id" => "example-queue-inbox", "position" => 3})

    assert moved.queue_note == "Moved Inbox to position 3."
  end

  test "a move that displaces Archive keeps the order", %{state: state} do
    refused = event(state, "example:reorder", %{"id" => "example-queue-inbox", "position" => 7})

    assert refused.queues == state.queues
  end

  test "a move that displaces Archive says it was refused", %{state: state} do
    refused = event(state, "example:reorder", %{"id" => "example-queue-inbox", "position" => 7})

    assert refused.queue_note == "Archive stays last, so that move was refused."
  end

  test "an unknown queue leaves the state alone", %{state: state} do
    assert event(state, "example:reorder", %{"id" => "example-queue-lost", "position" => 1}) ==
             state
  end

  test "a position that is not a number is refused", %{state: state} do
    assert event(state, "example:reorder", %{"id" => "example-queue-inbox", "position" => "3"}) ==
             state
  end

  test "an added queue goes in before Archive", %{state: state} do
    assert Enum.take(event(state, "example:add-queue").queues, -2) == ["Queue 1", "Archive"]
  end

  test "each added queue takes the next number", %{state: state} do
    added = state |> event("example:add-queue") |> event("example:add-queue")

    assert Enum.take(added.queues, -3) == ["Queue 1", "Queue 2", "Archive"]
  end
end
