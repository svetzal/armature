defmodule Armature.Catalogue.BaselineExamples.OrganismDemos do
  @moduledoc false
  # Organism demonstrations that introduce no state of their own.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Catalogue.BaselineExamples.RecordBrowser
  alias Armature.Components.Atoms
  alias Armature.Components.Layouts
  alias Armature.Components.Molecules
  alias Armature.Components.Organisms

  @impl true
  def examples do
    %{
      side_nav: %{render: &side_nav_demo/1},
      top_bar: %{render: &top_bar_demo/1},
      panel: %{render: &panel_demo/1},
      inspector: %{render: &inspector_demo/1},
      action_menu: %{
        description:
          "Enter, Space or Down opens the menu on the first action and Up on the last; arrows wrap, a letter jumps to a matching action, Escape closes and Download is disabled but reachable.",
        render: &action_menu_demo/1
      }
    }
  end

  @doc "Navigation items the navigation and shell demonstrations share."
  def example_nav do
    [
      %{label: "Overview", href: "#catalogue-usage", current: true},
      %{label: "Guidance", href: "#catalogue-used-by", current: false}
    ]
  end

  defp side_nav_demo(assigns) do
    ~H"""
    <Organisms.side_nav
      id="example-rail"
      title="Library"
      subtitle="Example application"
      label="Example sections"
      section_label="Sections"
      items={example_nav()}
    >
      <:mark>
        <svg viewBox="0 0 2 5" fill="currentColor"><path d="M1 0 2 2.5 1 5 0 2.5Z" /></svg>
      </:mark>
      <:footnote>Synthetic content</:footnote>
    </Organisms.side_nav>
    """
  end

  attr(:state, :map, required: true)

  defp top_bar_demo(assigns) do
    ~H"""
    <Organisms.top_bar context="Library / Examples">
      <:actions><Atoms.button phx-click="example:action">Activate</Atoms.button></:actions>
    </Organisms.top_bar>
    <p role="status">Activated {@state.count} times.</p>
    """
  end

  attr(:state, :map, required: true)

  defp panel_demo(assigns) do
    ~H"""
    <Layouts.grid>
      <Organisms.panel id="example-panel" heading="Example panel">
        <:actions><Atoms.button phx-click="example:action">Activate</Atoms.button></:actions>
        <p role="status">Activated {@state.count} times.</p>
      </Organisms.panel>
      <Organisms.panel id="example-empty-panel" heading="Empty panel">
        <Molecules.empty_state id="example-empty-panel-state" title="No items">
          Add an item to begin.
        </Molecules.empty_state>
      </Organisms.panel>
    </Layouts.grid>
    """
  end

  attr(:state, :map, required: true)

  defp inspector_demo(assigns) do
    ~H"""
    <Atoms.button phx-click="record_select" phx-value-id="R-001">Inspect R-001</Atoms.button>
    <Organisms.inspector id="example-inspector" title="Example details">
      <RecordBrowser.details state={@state} />
    </Organisms.inspector>
    """
  end

  attr(:state, :map, required: true)

  defp action_menu_demo(assigns) do
    ~H"""
    <Layouts.cluster>
      <Organisms.action_menu id="example-menu" label="Actions for the example record">
        <:item
          id="example-menu-rename"
          group="Edit"
          event="example:menu"
          value={%{action: "Renamed"}}
        >
          Rename
        </:item>
        <:item
          id="example-menu-duplicate"
          group="Edit"
          event="example:menu"
          value={%{action: "Duplicated"}}
        >
          Duplicate
        </:item>
        <:item id="example-menu-download" group="Edit" disabled>Download</:item>
        <:item
          id="example-menu-archive"
          group="Remove"
          tone="error"
          event="example:menu"
          value={%{action: "Archived"}}
        >
          Archive
        </:item>
      </Organisms.action_menu>
      <Organisms.action_menu id="example-menu-text" text="Sort">
        <:item event="example:menu" value={%{action: "Renamed"}}>By name</:item>
        <:item event="example:menu" value={%{action: "Duplicated"}}>By score</:item>
      </Organisms.action_menu>
    </Layouts.cluster>
    <p role="status">{@state.menu_status}</p>
    """
  end
end
