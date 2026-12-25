defmodule Armature.Components.Organisms.Menu do
  @moduledoc false
  # The action menu and its trigger.
  # `Armature.Components.Organisms` declares the contract.
  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.Molecules
  alias Phoenix.LiveView.JS

  def action_menu(%{label: nil, text: nil}) do
    raise ArgumentError,
          "action_menu needs a label for an icon trigger, or text for a text trigger"
  end

  def action_menu(%{label: label, text: text}) when is_binary(label) and is_binary(text) do
    raise ArgumentError,
          "action_menu takes a label or text, not both: a text trigger is named by its words"
  end

  def action_menu(assigns) do
    assigns =
      assign(assigns,
        menu_id: assigns.id <> "-menu",
        groups: Enum.chunk_by(assigns.item, & &1[:group])
      )

    ~H"""
    <div id={@id} class={["armature-action-menu"]} phx-hook="ArmatureMenu" {@rest}>
      <Molecules.icon_button
        :if={!@text}
        id={@id <> "-trigger"}
        label={@label}
        icon={@icon}
        popovertarget={@menu_id}
        aria-haspopup="menu"
        aria-expanded="false"
        aria-controls={@menu_id}
        phx-mounted={JS.ignore_attributes(["aria-expanded"])}
      />
      <Atoms.button
        :if={@text}
        id={@id <> "-trigger"}
        variant="secondary"
        popovertarget={@menu_id}
        aria-haspopup="menu"
        aria-expanded="false"
        aria-controls={@menu_id}
        phx-mounted={JS.ignore_attributes(["aria-expanded"])}
      >
        {@text}<Atoms.icon name="chevron-down" />
      </Atoms.button>
      <div
        id={@menu_id}
        class={["armature-menu"]}
        popover="auto"
        role="menu"
        aria-labelledby={@id <> "-trigger"}
      >
        <%= for {items, index} <- Enum.with_index(@groups) do %>
          <div :if={index > 0} class={["armature-menu-separator"]} role="separator"></div>
          <div
            class={["armature-menu-group"]}
            role={hd(items)[:group] && "group"}
            aria-label={hd(items)[:group]}
          >
            <Atoms.menu_item
              :for={item <- items}
              id={item[:id]}
              tone={item[:tone] || "neutral"}
              disabled={item[:disabled] || false}
              phx-click={!item[:disabled] && item[:event]}
              {menu_values(item)}
            >
              {render_slot(item)}
            </Atoms.menu_item>
          </div>
        <% end %>
      </div>
    </div>
    """
  end

  defp menu_values(%{disabled: true}), do: []

  defp menu_values(item) do
    for {key, value} <- item[:value] || %{}, do: {"phx-value-#{key}", value}
  end
end
