defmodule Armature.Components.Molecules.Records do
  @moduledoc false
  # A record in brief: one list row, or its labelled facts.
  # `Armature.Components.Molecules` declares the contract.
  use Phoenix.Component

  def list_row(assigns) do
    ~H"""
    <li
      id={@id}
      class={["armature-list-item", @selected && "armature-row-selected"]}
      role="option"
      aria-selected={to_string(@selected)}
      aria-labelledby={@id <> "-label"}
      aria-describedby={@secondary != [] && @id <> "-secondary"}
      tabindex="0"
      phx-click={@select_event}
      phx-keydown={@select_event}
      phx-key="Enter"
      phx-value-id={@value}
      {@rest}
    >
      <span id={@id <> "-label"} class={["armature-list-label"]}>{render_slot(@inner_block)}</span>
      <span :if={@secondary != []} id={@id <> "-secondary"} class={["armature-list-secondary"]}>{render_slot(
        @secondary
      )}</span>
    </li>
    """
  end

  def facts(assigns) do
    ~H"""
    <dl class={["armature-facts"]}>
      <div :for={fact <- @fact}>
        <dt>{fact.label}</dt>
        <dd>{render_slot(fact)}</dd>
      </div>
    </dl>
    """
  end
end
