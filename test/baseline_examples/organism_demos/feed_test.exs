defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.FeedTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "asking for more is marked as loading", %{state: state} do
    assert load(state, "before").feed_loading == "before"
  end

  test "an unknown direction is refused", %{state: state} do
    assert load(state, "sideways") == state
  end

  test "earlier articles arrive four at a time", %{state: state} do
    assert arrive(state, "before").feed_first == state.feed_first - 4
  end

  test "earlier articles stop at the first", %{state: state} do
    assert arrive(%{state | feed_first: 3}, "before").feed_first == 1
  end

  test "later articles arrive four at a time", %{state: state} do
    assert arrive(state, "after").feed_last == state.feed_last + 4
  end

  test "later articles stop at the latest", %{state: state} do
    assert arrive(%{state | feed_last: 29}, "after").feed_last == 30
  end

  test "arriving ends the loading", %{state: state} do
    assert arrive(state, "after").feed_loading == nil
  end

  test "nothing arrives when nothing is loading", %{state: state} do
    assert event(state, "example:feed-arrive") == state
  end

  test "a posted entry becomes the latest", %{state: state} do
    assert event(state, "example:feed-post").feed_latest == 31
  end

  test "a posted entry shows when the feed is at its end", %{state: state} do
    assert event(%{state | feed_last: 30}, "example:feed-post").feed_last == 31
  end

  test "a posted entry waits when the feed is not at its end", %{state: state} do
    assert event(state, "example:feed-post").feed_last == state.feed_last
  end

  test "a dismissed entry leaves the feed", %{state: state} do
    dismissed = event(state, "example:feed-dismiss", %{"entry" => "20"})

    assert Enum.empty?(:feed |> example(dismissed) |> LazyHTML.query("#example-feed-dismiss-20"))
  end

  test "a dismissed mention leaves the others", %{state: state} do
    assert event(state, "example:mention-dismiss", %{"entry" => "1"}).mentions == [2]
  end

  defp load(state, direction),
    do: event(state, "example:feed-load", %{"direction" => direction})

  defp arrive(state, direction), do: state |> load(direction) |> event("example:feed-arrive")
end
