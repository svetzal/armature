defmodule Armature.Components.Organisms.Regions do
  @moduledoc false
  # The headed regions: panel and inspector.
  # `Armature.Components.Organisms` declares the contract.
  use Phoenix.Component

  alias Armature.Components.Layouts

  def panel(assigns) do
    ~H"""
    <section id={@id} class={["armature-panel"]} aria-labelledby={@id <> "-heading"} {@rest}>
      <Layouts.cluster>
        <h2 id={@id <> "-heading"}>{@heading}</h2>
        <div :if={@actions != []}>{render_slot(@actions)}</div>
      </Layouts.cluster>
      {render_slot(@inner_block)}
    </section>
    """
  end

  def inspector(assigns) do
    ~H"""
    <aside id={@id} class={["armature-inspector"]} aria-labelledby={@id <> "-heading"} tabindex="-1">
      <h2 id={@id <> "-heading"}>{@title}</h2>
      {render_slot(@inner_block)}
    </aside>
    """
  end
end
