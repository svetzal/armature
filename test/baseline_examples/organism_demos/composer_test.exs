defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.ComposerTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "the box keeps the words being typed", %{state: state} do
    typed = event(state, "example:compose-change", %{"compose" => %{"text" => "Hel"}})

    assert typed.compose_form[:text].value == "Hel"
  end

  test "a blank message is ignored", %{state: state} do
    assert send_words(state, "  \n ") == state
  end

  test "a message that starts with a slash is not sent", %{state: state} do
    assert send_words(state, "/help").composed == []
  end

  test "a message that starts with a slash keeps its words", %{state: state} do
    assert send_words(state, "/help").compose_form[:text].value == "/help"
  end

  test "a message that starts with a slash says why it was refused", %{state: state} do
    assert send_words(state, "/help").compose_form[:text].errors ==
             [{"Commands are not available here. Write the message as words.", []}]
  end

  test "sent messages keep their order", %{state: state} do
    assert (state |> send_words("One") |> send_words("Two")).composed == ["One", "Two"]
  end

  test "a sent message empties the box", %{state: state} do
    sent =
      state
      |> event("example:compose-change", %{"compose" => %{"text" => "One"}})
      |> send_words("One")

    assert sent.compose_form[:text].value == ""
  end

  test "the waiting switch turns on", %{state: state} do
    assert event(state, "example:compose-wait").compose_waiting
  end

  test "the waiting switch turns off again", %{state: state} do
    refute (state
            |> event("example:compose-wait")
            |> event("example:compose-wait")).compose_waiting
  end

  defp send_words(state, words),
    do: event(state, "example:compose-send", %{"compose" => %{"text" => words}})
end
