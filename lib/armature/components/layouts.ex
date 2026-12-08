defmodule Armature.Components.Layouts do
  @moduledoc """
  Baseline layouts. They arrange their children and carry no meaning or styling
  of their own, so moving content between arrangements never changes it.
  """
  use Phoenix.Component

  @doc "Arranges children vertically with consistent spacing and no added meaning."
  attr(:rest, :global)
  slot(:inner_block, required: true)

  def stack(assigns) do
    ~H"""
    <div class={["armature-stack"]} {@rest}>{render_slot(@inner_block)}</div>
    """
  end

  @doc "Arranges an inline group that wraps when space runs out."
  attr(:rest, :global)
  slot(:inner_block, required: true)

  def cluster(assigns) do
    ~H"""
    <div class={["armature-cluster"]} {@rest}>{render_slot(@inner_block)}</div>
    """
  end

  @doc "Arranges responsive columns using the layout-min-width token."
  attr(:rest, :global)
  slot(:inner_block, required: true)

  def grid(assigns) do
    ~H"""
    <div class={["armature-grid"]} {@rest}>
      <div class={["armature-grid-items"]}>{render_slot(@inner_block)}</div>
    </div>
    """
  end

  @doc """
  Arranges two regions side by side, stacking them when their minimum widths no longer fit.

  Setting `resize_event` adds a separator between the regions: the APG
  Window Splitter. The first region, at the inline start, is the primary
  region, and `value` is its share of the split's width, a whole percentage
  from `min` to `max` (default 20 to 80). Left and Right move the separator
  by `step` (default 5), Home and End to `min` and `max`, and a drag moves
  it with the pointer without moving focus. Each settled position, after a
  key or on release after a drag, goes to `resize_event` as
  `%{"value" => value}`. The application keeps it and renders it back as
  `value`. The separator needs `id` and is named by `separator_label`, such
  as "Resize the list". When the split is too narrow for both regions side
  by side it stacks them and hides the separator.

  Register the `ArmatureSplitter` hook from `armature-splitter.js`. Without
  it the separator shows the position but does not move.
  """
  attr(:id, :string, default: nil)
  attr(:resize_event, :string, default: nil)
  attr(:separator_label, :string, default: nil)
  attr(:value, :integer, default: 50)
  attr(:min, :integer, default: 20)
  attr(:max, :integer, default: 80)
  attr(:step, :integer, default: 5)
  attr(:rest, :global)
  slot(:inner_block, required: true)
  slot(:secondary, required: true)

  def split(%{resize_event: nil} = assigns) do
    ~H"""
    <div id={@id} class={["armature-split"]} {@rest}>
      <div>{render_slot(@inner_block)}</div>
      <div>{render_slot(@secondary)}</div>
    </div>
    """
  end

  def split(assigns) do
    check_separator!(assigns)
    assigns = assign(assigns, :value, assigns.value |> max(assigns.min) |> min(assigns.max))

    ~H"""
    <div
      id={@id}
      class={["armature-split", "armature-split-resizable", "armature-split-at-#{@value}"]}
      phx-hook="ArmatureSplitter"
      data-resize-event={@resize_event}
      data-step={@step}
      {@rest}
    >
      <div id={@id <> "-primary"}>{render_slot(@inner_block)}</div>
      <div
        id={@id <> "-separator"}
        class="armature-pane-separator"
        role="separator"
        tabindex="0"
        aria-orientation="vertical"
        aria-label={@separator_label}
        aria-controls={@id <> "-primary"}
        aria-valuenow={@value}
        aria-valuemin={@min}
        aria-valuemax={@max}
      >
      </div>
      <div>{render_slot(@secondary)}</div>
    </div>
    """
  end

  defp check_separator!(%{id: id, separator_label: label, min: min, max: max}) do
    cond do
      is_nil(id) ->
        raise ArgumentError, "split needs an id when it has a resize_event"

      is_nil(label) ->
        raise ArgumentError, "split needs a separator_label when it has a resize_event"

      not (0 <= min and min <= max and max <= 100) ->
        raise ArgumentError, "split needs 0 <= min <= max <= 100"

      true ->
        :ok
    end
  end
end
