defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.ReorderableList do
  @moduledoc false
  # A queue order in which Archive stays last.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.Layouts
  alias Armature.Components.Organisms

  @impl true
  def examples do
    %{
      reorderable_list: %{
        description:
          "Drag a row by its move button, or Tab to it and press Space, then the arrow keys, Home or End, then Space to drop; Escape puts it back. Each step is announced. The server keeps the order and refuses any move that takes Archive off the last place, so that row goes back. Add a queue redraws the list from the server; a picked-up row stays picked up.",
        render: &reorderable_list_demo/1
      }
    }
  end

  @impl true
  def init do
    %{
      queues: ~w(Inbox Invoices Receipts Contracts Reports Drafts Archive),
      queue_note: "Archive stays last."
    }
  end

  @impl true
  def events, do: ~w(example:reorder example:add-queue)

  @impl true
  def handle_event(
        "example:reorder",
        %{"id" => "example-queue-" <> id, "position" => position},
        state
      )
      when is_integer(position) do
    queue = Enum.find(state.queues, &(queue_slug(&1) == id))
    order = state.queues |> List.delete(queue) |> List.insert_at(position - 1, queue)

    cond do
      queue == nil ->
        state

      List.last(order) != "Archive" ->
        %{state | queue_note: "Archive stays last, so that move was refused."}

      true ->
        %{state | queues: order, queue_note: "Moved #{queue} to position #{position}."}
    end
  end

  def handle_event("example:add-queue", _params, state) do
    queue = "Queue #{length(state.queues) - 6}"
    %{state | queues: List.insert_at(state.queues, -2, queue), queue_note: "Added #{queue}."}
  end

  def handle_event(_event, _params, state), do: state

  attr(:state, :map, required: true)

  defp reorderable_list_demo(assigns) do
    ~H"""
    <Layouts.stack>
      <Organisms.reorderable_list
        id="example-queues"
        label="Queue order"
        reorder_event="example:reorder"
      >
        <:item
          :for={queue <- @state.queues}
          id={"example-queue-" <> queue_slug(queue)}
          label={queue}
        >
          {queue}
        </:item>
      </Organisms.reorderable_list>
      <p id="example-queue-note" role="status">{@state.queue_note}</p>
      <Layouts.cluster>
        <Atoms.button id="example-add-queue" variant="secondary" phx-click="example:add-queue">
          Add a queue
        </Atoms.button>
      </Layouts.cluster>
    </Layouts.stack>
    """
  end

  defp queue_slug(queue), do: queue |> String.downcase() |> String.replace(" ", "-")
end
