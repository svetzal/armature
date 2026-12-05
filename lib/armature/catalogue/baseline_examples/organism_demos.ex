defmodule Armature.Catalogue.BaselineExamples.OrganismDemos do
  @moduledoc false
  # Organism demonstrations, with the state and events they introduce.
  use Phoenix.Component
  alias Armature.Catalogue.BaselineExamples.RecordBrowser
  alias Armature.Components.Atoms
  alias Armature.Components.Layouts
  alias Armature.Components.Molecules
  alias Armature.Components.Organisms
  alias Phoenix.LiveView.JS

  @doc false
  def example(:side_nav), do: %{render: &side_nav_demo/1}

  def example(:top_bar), do: %{render: &top_bar_demo/1}

  def example(:grouped_nav), do: %{render: &grouped_nav_demo/1}

  def example(:panel), do: %{render: &panel_demo/1}

  def example(:data_table),
    do: %{description: RecordBrowser.description(), render: &data_table_demo/1}

  def example(:dialog),
    do: %{
      description:
        "Rename starts on its field, Details on its first link, and About, with no other control, on Close.",
      render: &dialog_demo/1
    }

  def example(:action_menu),
    do: %{
      description:
        "Enter, Space or Down opens the menu on the first action and Up on the last; arrows wrap, a letter jumps to a matching action, Escape closes and Download is disabled but reachable.",
      render: &action_menu_demo/1
    }

  def example(:sheet),
    do: %{
      description:
        "Each tree opens a non-modal sheet beside the list, which stays usable; Filters opens a modal sheet.",
      render: &sheet_demo/1
    }

  def example(:tabs),
    do: %{
      description:
        "The arrow keys move between tabs without selecting; Enter or Space selects. Refresh redraws the panel while focus stays on a tab.",
      render: &tabs_demo/1
    }

  def example(:toast_group),
    do: %{
      description:
        "Each button sets one flash kind; an error stays until dismissed and the others leave after 8 seconds.",
      render: &toast_group_demo/1
    }

  def example(:inspector), do: %{render: &inspector_demo/1}

  def example(_id), do: nil

  @doc false
  def init do
    %{
      destination: "",
      toasts: %{},
      toasts_shown: 0,
      dialog: nil,
      record_name: "Example record",
      rename_form: to_form(%{"name" => "Example record"}, as: :rename),
      sheet_tree: nil,
      filters_open: false,
      tab: "overview",
      tree_tab: "alder",
      tabs_refreshed: 0
    }
  end

  @doc false
  def handle_event("example:choose", %{"destination" => destination}, state),
    do: %{state | destination: destination}

  def handle_event("example:toast", %{"kind" => kind}, state)
      when kind in ~w(info success warning error),
      do: %{
        state
        | toasts_shown: state.toasts_shown + 1,
          toasts:
            Map.put(state.toasts, kind, "#{toast_message(kind)} (#{state.toasts_shown + 1})")
      }

  def handle_event("example:clear-toast", %{"key" => kind}, state),
    do: %{state | toasts: Map.delete(state.toasts, kind)}

  def handle_event("example:dialog-open", %{"dialog" => dialog}, state)
      when dialog in ~w(rename details about),
      do: %{
        state
        | dialog: dialog,
          rename_form: to_form(%{"name" => state.record_name}, as: :rename)
      }

  def handle_event("example:dialog-close", _params, state), do: %{state | dialog: nil}

  def handle_event("example:rename", %{"rename" => %{"name" => name} = params}, state) do
    case String.trim(name) do
      "" ->
        %{
          state
          | rename_form: to_form(params, as: :rename, errors: [name: {"Enter a name.", []}])
        }

      trimmed ->
        %{state | record_name: trimmed, dialog: nil}
    end
  end

  def handle_event("example:sheet-open", %{"tree" => tree}, state),
    do: if(tree in ~w(Alder Birch Cedar), do: %{state | sheet_tree: tree}, else: state)

  def handle_event("example:sheet-close", _params, state), do: %{state | sheet_tree: nil}

  def handle_event("example:filters", %{"open" => open}, state),
    do: %{state | filters_open: open == "true"}

  def handle_event("example:tab", %{"tab" => tab}, state)
      when tab in ~w(overview growth notes),
      do: %{state | tab: tab}

  def handle_event("example:tree-tab", %{"tab" => tab}, state)
      when tab in ~w(alder birch cedar),
      do: %{state | tree_tab: tab}

  def handle_event("example:tabs-refresh", _params, state),
    do: %{state | tabs_refreshed: state.tabs_refreshed + 1}

  def handle_event(_event, _params, state), do: state

  @doc "Navigation items the navigation and shell demonstrations share."
  def example_nav do
    [
      %{label: "Overview", href: "#catalogue-usage", current: true},
      %{label: "Guidance", href: "#catalogue-used-by", current: false}
    ]
  end

  defp toast_message("info"), do: "The example record is open in another tab."
  defp toast_message("success"), do: "Saved the example record."
  defp toast_message("warning"), do: "The example record has unsaved changes."
  defp toast_message("error"), do: "Could not save the example record."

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

  defp grouped_nav_demo(assigns) do
    ~H"""
    <Organisms.grouped_nav
      id="example-grouped"
      label="Example components"
      event="example:choose"
      prompt="Choose a component"
      groups={[%{label: "Examples", items: example_nav()}]}
    />
    <p role="status">Selected destination: {@state.destination}</p>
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

  defp data_table_demo(assigns) do
    ~H"""
    <Organisms.data_table
      id="example-table"
      density="compact"
      rows={@state.records.rows}
      caption="Synthetic records"
      sort_by={@state.sort_by}
      sort_direction={@state.sort_direction}
      sort_event="record_sort"
      select_event="record_select"
      selected_id={@state.selected_id}
      inspector_id="example-details"
    >
      <:col :let={row} label="Name" sort_key="name" row_label>
        {row.name}{" "}<small>{row.group}</small>
      </:col>
      <:col :let={row} label="Score" numeric sort_key="score">{row.score}</:col>
    </Organisms.data_table>
    <Organisms.inspector id="example-details" title="Selected record">
      <RecordBrowser.details state={@state} />
    </Organisms.inspector>
    <Organisms.data_table id="example-empty-table" rows={[]} caption="Empty records">
      <:col label="Name" />
    </Organisms.data_table>
    <h3>Default density</h3>
    <Organisms.data_table
      id="example-table-default"
      rows={Enum.take(@state.records.rows, 3)}
      caption="Default density records"
    >
      <:col :let={row} label="Identifier">{row.id}</:col>
      <:col :let={row} label="Name" row_label>{row.name}{" "}<small>{row.group}</small></:col>
      <:col :let={row} label="Score" numeric>{row.score}</:col>
    </Organisms.data_table>
    """
  end

  attr(:state, :map, required: true)

  defp dialog_demo(assigns) do
    ~H"""
    <p id="example-dialog-name">Record name: {@state.record_name}</p>
    <Layouts.cluster>
      <Atoms.button
        id="example-dialog-rename"
        phx-click="example:dialog-open"
        phx-value-dialog="rename"
      >
        Rename…
      </Atoms.button>
      <Atoms.button
        id="example-dialog-details"
        variant="secondary"
        phx-click="example:dialog-open"
        phx-value-dialog="details"
      >
        Details
      </Atoms.button>
      <Atoms.button
        id="example-dialog-about"
        variant="secondary"
        phx-click="example:dialog-open"
        phx-value-dialog="about"
      >
        About
      </Atoms.button>
    </Layouts.cluster>
    <Organisms.dialog
      id="example-rename"
      open={@state.dialog == "rename"}
      title="Rename the record"
      on_close="example:dialog-close"
      initial_focus="example-rename-name"
    >
      <p>
        Names follow the <Atoms.link href="#catalogue-usage">naming guidance</Atoms.link>.
      </p>
      <.form for={@state.rename_form} id="example-rename-form" phx-submit="example:rename">
        <Molecules.field id="example-rename-name" field={@state.rename_form[:name]} label="Name" />
      </.form>
      <:actions>
        <Atoms.button variant="secondary" phx-click="example:dialog-close">Cancel</Atoms.button>
        <Atoms.button id="example-rename-save" type="submit" form="example-rename-form">
          Save
        </Atoms.button>
      </:actions>
    </Organisms.dialog>
    <Organisms.dialog
      id="example-details"
      open={@state.dialog == "details"}
      title="Record details"
      on_close="example:dialog-close"
    >
      <p>The example record belongs to the Examples group and was last changed today.</p>
      <p><Atoms.link href="#catalogue-usage">Read the record's history</Atoms.link></p>
    </Organisms.dialog>
    <Organisms.dialog
      id="example-about"
      open={@state.dialog == "about"}
      title="About records"
      on_close="example:dialog-close"
    >
      <p>A record is one row of example data.</p>
    </Organisms.dialog>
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

  attr(:state, :map, required: true)

  defp sheet_demo(assigns) do
    ~H"""
    <ul id="example-sheet-trees">
      <li :for={tree <- ~w(Alder Birch Cedar)}>
        <Atoms.button
          id={"example-sheet-#{String.downcase(tree)}"}
          variant="secondary"
          phx-click="example:sheet-open"
          phx-value-tree={tree}
        >
          {tree}
        </Atoms.button>
      </li>
    </ul>
    <Atoms.button id="example-sheet-filters" phx-click="example:filters" phx-value-open="true">
      Filters
    </Atoms.button>
    <Organisms.sheet
      id="example-tree-sheet"
      modal={false}
      open={@state.sheet_tree != nil}
      title={@state.sheet_tree || "Tree"}
      on_close="example:sheet-close"
    >
      <p>{@state.sheet_tree} is one of three example trees.</p>
      <p><Atoms.link href="#catalogue-usage">Read about {@state.sheet_tree}</Atoms.link></p>
    </Organisms.sheet>
    <Organisms.sheet
      id="example-filters"
      open={@state.filters_open}
      title="Filters"
      on_close={JS.push("example:filters", value: %{open: "false"})}
    >
      <Molecules.field id="example-filters-evergreen" type="checkbox" label="Evergreen only" />
      <:actions>
        <Atoms.button phx-click="example:filters" phx-value-open="false">Apply</Atoms.button>
      </:actions>
    </Organisms.sheet>
    """
  end

  attr(:state, :map, required: true)

  defp tabs_demo(assigns) do
    ~H"""
    <Layouts.stack>
      <Layouts.cluster>
        <Atoms.button
          id="example-tabs-refresh"
          variant="secondary"
          phx-click="example:tabs-refresh"
        >
          Refresh
        </Atoms.button>
      </Layouts.cluster>
      <Organisms.tabs
        id="example-tabs"
        label="Example record"
        selected={@state.tab}
        event="example:tab"
      >
        <:tab key="overview" label="Overview">
          <p>Refreshed {@state.tabs_refreshed} times.</p>
        </:tab>
        <:tab key="growth" label="Growth">
          <p><Atoms.link href="#catalogue-usage">Read about growth</Atoms.link></p>
        </:tab>
        <:tab key="notes" label="Notes">
          <p>No notes yet.</p>
        </:tab>
      </Organisms.tabs>
      <Organisms.tabs
        id="example-tree-tabs"
        label="Trees"
        selected={@state.tree_tab}
        event="example:tree-tab"
        orientation="vertical"
      >
        <:tab :for={tree <- ~w(Alder Birch Cedar)} key={String.downcase(tree)} label={tree}>
          <p>{tree} is one of three example trees.</p>
        </:tab>
      </Organisms.tabs>
    </Layouts.stack>
    """
  end

  attr(:state, :map, required: true)

  defp toast_group_demo(assigns) do
    ~H"""
    <Layouts.cluster>
      <Atoms.button
        :for={kind <- ~w(info success warning error)}
        id={"example-toast-#{kind}"}
        variant="secondary"
        phx-click="example:toast"
        phx-value-kind={kind}
      >
        Show {kind}
      </Atoms.button>
    </Layouts.cluster>
    <Organisms.toast_group
      id="example-toasts"
      flash={@state.toasts}
      clear_event="example:clear-toast"
    />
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
end
