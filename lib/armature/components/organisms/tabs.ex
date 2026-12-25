defmodule Armature.Components.Organisms.Tabs do
  @moduledoc false
  # Tabs and their panels.
  # `Armature.Components.Organisms` declares the contract.
  use Phoenix.Component

  alias Armature.Components.Atoms

  def tabs(assigns) do
    unless Enum.any?(assigns.tab, &(&1.key == assigns.selected)) do
      raise ArgumentError,
            "tabs has no tab with the selected key #{inspect(assigns.selected)}"
    end

    ~H"""
    <div
      id={@id}
      class={["armature-tabs", @orientation == "vertical" && "armature-tabs-vertical"]}
      phx-hook="ArmatureTabs"
      {@rest}
    >
      <div
        class={["armature-tablist"]}
        role="tablist"
        aria-label={@label}
        aria-orientation={@orientation}
      >
        <Atoms.tab
          :for={tab <- @tab}
          id={tab_id(@id, tab)}
          selected={tab.key == @selected}
          controls={tab_panel_id(@id, tab)}
          phx-click={@event}
          phx-value-tab={tab.key}
        >
          {tab.label}
        </Atoms.tab>
      </div>
      <div
        :for={tab <- @tab}
        id={tab_panel_id(@id, tab)}
        class={["armature-tabpanel"]}
        role="tabpanel"
        aria-labelledby={tab_id(@id, tab)}
        tabindex="0"
        hidden={tab.key != @selected}
      >
        <%= if tab.key == @selected do %>
          {render_slot(tab)}
        <% end %>
      </div>
    </div>
    """
  end

  defp tab_id(id, tab), do: "#{id}-tab-#{tab.key}"

  defp tab_panel_id(id, tab), do: "#{id}-panel-#{tab.key}"
end
