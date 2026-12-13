defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.Feed do
  @moduledoc false
  # An activity feed that loads in both directions, and a short feed of mentions.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.Layouts
  alias Armature.Components.Organisms

  # Articles arrive four at a time.
  @feed_page 4

  @feed_people ["Ada Lovelace", "Alan Turing", "Grace Hopper", "Radia Perlman", "Edsger Dijkstra"]

  @feed_actions [
    "updated the March invoice",
    "commented on the release plan",
    "closed the billing question",
    "added a contact to Northwind",
    "uploaded the signed agreement",
    "moved the review to Thursday"
  ]

  @impl true
  def examples do
    %{
      feed: %{
        description:
          "Each article is a Tab stop, then its Dismiss button. Page Down and Page Up move between articles and, past either end, ask for more; Ctrl+End and Ctrl+Home leave the feed. Reaching the first or last article by focus or scrolling also asks. Finish loading delivers what was asked for, and Add an entry adds one after the latest. Mentions empties to No items.",
        render: &feed_demo/1
      }
    }
  end

  @impl true
  def init do
    %{
      feed_first: 17,
      feed_last: 24,
      feed_latest: 30,
      feed_loading: nil,
      feed_dismissed: [],
      mentions: [1, 2]
    }
  end

  @impl true
  def events,
    do:
      ~w(example:feed-load example:feed-arrive example:feed-post example:feed-dismiss example:mention-dismiss)

  @impl true
  def handle_event("example:feed-load", %{"direction" => direction}, state)
      when direction in ["before", "after"],
      do: %{state | feed_loading: direction}

  def handle_event("example:feed-arrive", _params, %{feed_loading: "before"} = state),
    do: %{state | feed_first: max(state.feed_first - @feed_page, 1), feed_loading: nil}

  def handle_event("example:feed-arrive", _params, %{feed_loading: "after"} = state),
    do: %{
      state
      | feed_last: min(state.feed_last + @feed_page, state.feed_latest),
        feed_loading: nil
    }

  def handle_event("example:feed-post", _params, state) do
    latest = state.feed_latest + 1
    last = if state.feed_last == state.feed_latest, do: latest, else: state.feed_last
    %{state | feed_latest: latest, feed_last: last}
  end

  def handle_event("example:feed-dismiss", %{"entry" => entry}, state),
    do: %{state | feed_dismissed: [String.to_integer(entry) | state.feed_dismissed]}

  def handle_event("example:mention-dismiss", %{"entry" => entry}, state),
    do: %{state | mentions: List.delete(state.mentions, String.to_integer(entry))}

  def handle_event(_event, _params, state), do: state

  attr(:state, :map, required: true)

  defp feed_demo(assigns) do
    state = assigns.state

    assigns =
      assign(assigns,
        entries:
          feed_entries(Enum.to_list(state.feed_first..state.feed_last//1) -- state.feed_dismissed),
        mention_entries: feed_entries(state.mentions)
      )

    ~H"""
    <Layouts.stack>
      <Organisms.feed
        id="example-feed"
        label="Activity"
        articles={@entries}
        more_before={@state.feed_first > 1}
        more_after={@state.feed_last < @state.feed_latest}
        loading={@state.feed_loading}
        load_event="example:feed-load"
      >
        <:byline :let={entry}>Entry {entry.number}, {entry.person}</:byline>
        <:body :let={entry}>
          <p>{entry.person} {entry.action}.</p>
          <Atoms.button
            id={"example-feed-dismiss-#{entry.number}"}
            variant="secondary"
            phx-click="example:feed-dismiss"
            phx-value-entry={entry.number}
          >
            Dismiss
          </Atoms.button>
        </:body>
      </Organisms.feed>
      <Layouts.cluster>
        <Atoms.button
          id="example-feed-arrive"
          variant="secondary"
          phx-click="example:feed-arrive"
          disabled={is_nil(@state.feed_loading)}
        >
          Finish loading
        </Atoms.button>
        <Atoms.button id="example-feed-post" variant="secondary" phx-click="example:feed-post">
          Add an entry
        </Atoms.button>
      </Layouts.cluster>
      <Organisms.feed id="example-mentions" label="Mentions" articles={@mention_entries}>
        <:byline :let={entry}>Entry {entry.number}, {entry.person}</:byline>
        <:body :let={entry}>
          <p>{entry.person} {entry.action}.</p>
          <Atoms.button
            id={"example-mention-dismiss-#{entry.number}"}
            variant="secondary"
            phx-click="example:mention-dismiss"
            phx-value-entry={entry.number}
          >
            Dismiss
          </Atoms.button>
        </:body>
      </Organisms.feed>
    </Layouts.stack>
    """
  end

  defp feed_entries(numbers) do
    Enum.map(numbers, fn number ->
      %{
        key: "entry-#{number}",
        number: number,
        person: Enum.at(@feed_people, rem(number, length(@feed_people))),
        action: Enum.at(@feed_actions, rem(number, length(@feed_actions)))
      }
    end)
  end
end
