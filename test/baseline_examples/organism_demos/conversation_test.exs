defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.ConversationTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "a received message sits at the start", %{state: state} do
    assert newest(event(state, "example:chat-receive")).side == "start"
  end

  test "a sent message sits at the end", %{state: state} do
    assert newest(event(state, "example:chat-send")).side == "end"
  end

  test "each added message takes the next number", %{state: state} do
    added = state |> event("example:chat-receive") |> event("example:chat-send")

    assert added.chat |> Enum.take(-2) |> Enum.map(& &1.number) == [13, 14]
  end

  defp newest(state), do: List.last(state.chat)
end
