defmodule Armature.Components.Molecules.Toolbar do
  @moduledoc false
  # The toolbar and its groups.
  # `Armature.Components.Molecules` declares the contract.
  use Phoenix.Component

  def toolbar(assigns) do
    assigns =
      assign(assigns,
        separator_orientation:
          if(assigns.orientation == "vertical", do: "horizontal", else: "vertical")
      )

    ~H"""
    <div
      id={@id}
      class={["armature-toolbar"]}
      role="toolbar"
      aria-label={@label}
      aria-orientation={@orientation}
      phx-hook="ArmatureToolbar"
      {@rest}
    >
      <%= for {group, index} <- Enum.with_index(@group) do %>
        <div
          :if={index > 0}
          class={["armature-toolbar-separator"]}
          role="separator"
          aria-orientation={@separator_orientation}
        >
        </div>
        <div
          class={["armature-toolbar-group"]}
          role={group[:label] && "group"}
          aria-label={group[:label]}
        >
          {render_slot(group)}
        </div>
      <% end %>
    </div>
    """
  end
end
