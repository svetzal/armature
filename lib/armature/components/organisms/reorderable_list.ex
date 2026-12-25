defmodule Armature.Components.Organisms.ReorderableList do
  @moduledoc false
  # The list whose items people put in order.
  # `Armature.Components.Organisms` declares the contract.
  use Phoenix.Component

  alias Armature.Components.Molecules

  def reorderable_list(assigns) do
    assigns = assign(assigns, :items, Enum.with_index(assigns.item, 1))

    ~H"""
    <div
      id={@id}
      class={["armature-reorderable"]}
      phx-hook="ArmatureReorderableList"
      data-reorder-event={@reorder_event}
      data-picked={@picked_text}
      data-moved={@moved_text}
      data-dropped={@dropped_text}
      data-cancelled={@cancelled_text}
      {@rest}
    >
      <p id={@id <> "-hint"} class={["armature-hint"]}>{@hint_text}</p>
      <ol
        id={@id <> "-list"}
        class={["armature-reorderable-list"]}
        role="list"
        aria-label={@label}
        aria-describedby={@id <> "-hint"}
      >
        <li
          :for={{item, position} <- @items}
          id={item.id}
          class={["armature-reorderable-item"]}
          data-armature-position={position}
          data-label={item.label}
        >
          <Molecules.icon_button
            id={item.id <> "-move"}
            label={String.replace(@move_text, "%{label}", item.label)}
            icon="grip-vertical"
            pressed={false}
            aria-describedby={@id <> "-hint"}
            data-armature-move
          />
          <div class={["armature-reorderable-content"]}>{render_slot(item)}</div>
        </li>
      </ol>
      <div
        id={@id <> "-status"}
        class={["armature-sr-only"]}
        role="status"
        aria-live="polite"
        phx-update="ignore"
      >
      </div>
    </div>
    """
  end
end
