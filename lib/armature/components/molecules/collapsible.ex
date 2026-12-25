defmodule Armature.Components.Molecules.Collapsible do
  @moduledoc false
  # The disclosure button with the content it shows.
  # `Armature.Components.Molecules` declares the contract.
  use Phoenix.Component

  alias Armature.Components.Atoms

  def collapsible(assigns) do
    ~H"""
    <div id={@id} class={["armature-collapsible"]} {@rest}>
      <Atoms.disclosure
        id={@id <> "-button"}
        expanded={@open}
        controls={@id <> "-content"}
        phx-click={@event}
        phx-value-id={@id}
      >
        {@label}
      </Atoms.disclosure>
      <div :if={@open} id={@id <> "-content"} class={["armature-collapsible-content"]}>
        {render_slot(@inner_block)}
      </div>
    </div>
    """
  end
end
