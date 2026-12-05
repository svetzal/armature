defmodule Armature.Catalogue.BaselineExamples do
  @moduledoc "Neutral, interactive demonstrations of every node in `Armature.UI.Registry`."
  @behaviour Armature.Catalogue.Examples
  use Phoenix.Component
  alias Armature.Components.Atoms
  alias Armature.Components.Layouts
  alias Armature.Components.Molecules
  alias Armature.Components.Organisms
  alias Armature.Components.Templates
  alias Armature.Catalogue.Records
  alias Phoenix.LiveView.JS

  @themes Armature.Components.themes()

  @impl true
  def examples(id) do
    case Enum.find(Armature.UI.Registry.nodes(), &(&1.id == id)) do
      nil ->
        []

      node ->
        [
          %{
            title: "#{id} in use",
            description: description(id),
            render: fn assigns -> demo(assign(assigns, :node, node)) end
          }
        ]
    end
  end

  @impl true
  def init do
    selected = Enum.min_by(Records.all(), & &1.name)

    refresh(%{
      query: "",
      sort_by: "name",
      sort_direction: "asc",
      page: 1,
      page_size: 25,
      selected: selected,
      selected_id: selected.id,
      selection_label: "Selected #{selected.id}, #{selected.name}.",
      form: to_form(%{"name" => "", "accepted" => false}, as: :sample),
      saved: false,
      theme: "auto",
      destination: "",
      count: 0,
      items: 0,
      hidden_shown: false,
      toolbar_status: "No toolbar action yet.",
      menu_status: "No menu action yet.",
      trees: ~w(Alder Birch Cedar),
      confirming: nil,
      confirm_status: "Nothing removed yet.",
      toasts: %{},
      toasts_shown: 0,
      dialog: nil,
      record_name: "Example record",
      rename_form: to_form(%{"name" => "Example record"}, as: :rename),
      sheet_tree: nil,
      filters_open: false,
      updates: false,
      delivery: "standard",
      imported: 1,
      exporting: false,
      exports: 0,
      export_starts: 0,
      disclosed: false,
      open_sections: MapSet.new(["example-shipping"]),
      sections_redrawn: 0,
      tab: "overview",
      tree_tab: "alder",
      tabs_refreshed: 0
    })
  end

  @impl true
  def handle_event("example:theme", %{"theme" => theme}, state) when theme in @themes,
    do: %{state | theme: theme}

  def handle_event("example:choose", %{"destination" => destination}, state),
    do: %{state | destination: destination}

  def handle_event("example:action", _params, state), do: %{state | count: state.count + 1}

  def handle_event("example:toolbar", %{"action" => action}, state),
    do: toolbar_action(action, state)

  def handle_event(event, %{"sample" => params}, state)
      when event in ~w(example:validate example:save) do
    errors =
      if String.trim(params["name"] || "") == "", do: [name: {"Enter a name.", []}], else: []

    %{
      state
      | form: to_form(params, as: :sample, errors: errors),
        saved: event == "example:save" && errors == []
    }
  end

  def handle_event("record_search", %{"query" => query}, state),
    do: refresh(%{state | query: query, page: 1})

  def handle_event("record_sort", %{"key" => key}, state) when key in ~w(name score) do
    direction = if state.sort_by == key && state.sort_direction == "asc", do: "desc", else: "asc"
    refresh(%{state | sort_by: key, sort_direction: direction, page: 1})
  end

  def handle_event("record_page", %{"page" => page}, state) do
    case Integer.parse(page) do
      {number, ""} -> refresh(%{state | page: number})
      _ -> state
    end
  end

  def handle_event("record_size", %{"page_size" => size}, state) when size in ~w(10 25 50),
    do: refresh(%{state | page_size: String.to_integer(size), page: 1})

  def handle_event("record_select", %{"id" => id}, state) do
    case Enum.find(Records.all(), &(&1.id == id)) do
      nil ->
        state

      record ->
        %{
          state
          | selected: record,
            selected_id: id,
            selection_label: "Selected #{id}, #{record.name}."
        }
    end
  end

  def handle_event("example:menu", %{"action" => action}, state)
      when action in ~w(Renamed Duplicated Archived),
      do: %{state | menu_status: "#{action} the example record."}

  def handle_event("example:ask-remove", %{"name" => name}, state),
    do: if(name in state.trees, do: %{state | confirming: name}, else: state)

  def handle_event("example:keep", _params, %{confirming: name} = state) when is_binary(name),
    do: %{state | confirming: nil, confirm_status: "Kept #{name}."}

  def handle_event("example:remove", _params, %{confirming: name} = state) when is_binary(name),
    do: %{
      state
      | trees: List.delete(state.trees, name),
        confirming: nil,
        confirm_status: "Removed #{name}."
    }

  def handle_event("example:restore-trees", _params, state),
    do: %{state | trees: ~w(Alder Birch Cedar), confirm_status: "Restored the trees."}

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

  def handle_event("example:delivery", %{"delivery" => delivery}, state)
      when delivery in ~w(standard express overnight),
      do: %{state | delivery: delivery}

  def handle_event("example:import", _params, state),
    do: %{state | imported: min(state.imported + 1, 4)}

  def handle_event("example:import-reset", _params, state), do: %{state | imported: 0}

  def handle_event("example:export", _params, state),
    do: %{state | exporting: true, export_starts: state.export_starts + 1}

  def handle_event("example:export-finish", _params, state),
    do: %{state | exporting: false, exports: state.exports + 1}

  def handle_event("example:disclosure", _params, state),
    do: %{state | disclosed: !state.disclosed}

  def handle_event("example:section", %{"id" => id}, state)
      when id in ~w(example-shipping example-returns example-care) do
    sections = state.open_sections

    %{
      state
      | open_sections:
          if(MapSet.member?(sections, id),
            do: MapSet.delete(sections, id),
            else: MapSet.put(sections, id)
          )
    }
  end

  def handle_event("example:sections-redraw", _params, state),
    do: %{state | sections_redrawn: state.sections_redrawn + 1}

  def handle_event("example:updates", %{"updates" => updates}, state),
    do: %{state | updates: updates == "true"}

  def handle_event("example:tab", %{"tab" => tab}, state)
      when tab in ~w(overview growth notes),
      do: %{state | tab: tab}

  def handle_event("example:tree-tab", %{"tab" => tab}, state)
      when tab in ~w(alder birch cedar),
      do: %{state | tree_tab: tab}

  def handle_event("example:tabs-refresh", _params, state),
    do: %{state | tabs_refreshed: state.tabs_refreshed + 1}

  def handle_event(_event, _params, state), do: state

  defp toast_message("info"), do: "The example record is open in another tab."
  defp toast_message("success"), do: "Saved the example record."
  defp toast_message("warning"), do: "The example record has unsaved changes."
  defp toast_message("error"), do: "Could not save the example record."

  defp toolbar_action("add", state),
    do: %{
      state
      | items: state.items + 1,
        toolbar_status: "Added an item. Items: #{state.items + 1}."
    }

  defp toolbar_action("edit", state),
    do: %{state | toolbar_status: "Editing is not part of this preview."}

  defp toolbar_action("delete", %{items: items} = state) when items > 0,
    do: %{state | items: items - 1, toolbar_status: "Deleted an item. Items: #{items - 1}."}

  defp toolbar_action("hidden", state) do
    shown = !state.hidden_shown

    %{
      state
      | hidden_shown: shown,
        toolbar_status: if(shown, do: "Hidden items shown.", else: "Hidden items concealed.")
    }
  end

  defp toolbar_action("more", state),
    do: %{state | toolbar_status: "More actions would open here."}

  defp toolbar_action(_action, state), do: state

  defp refresh(state) do
    records = Records.page(state)
    listed = state.query |> Records.matching() |> Enum.sort_by(&{&1.name, &1.id})
    Map.merge(state, %{records: records, page: records.page, listed: listed})
  end

  defp example_nav do
    [
      %{label: "Overview", href: "#catalogue-usage", current: true},
      %{label: "Guidance", href: "#catalogue-used-by", current: false}
    ]
  end

  defp description(:status),
    do: "Neutral, success, warning and error tones each express state in words."

  defp description(:field),
    do:
      "Hint, validation, select, textarea, checkbox and disabled controls. Submit an empty name to see an error. The switch applies at once."

  defp description(:theme_switch),
    do:
      "System, Light and Dark as native radios. The second switch shows its legend; both share one choice."

  defp description(:notice), do: "Static guidance, polite results and error alerts."

  defp description(:list_row),
    do:
      "Four synthetic records as listbox options. Tab into the list, then use the arrow keys, Home and End; selection follows focus."

  defp description(:confirm_dialog),
    do:
      "Each row's menu has a Remove item that asks first; Cancel keeps the tree and Remove takes it out."

  defp description(:empty_state),
    do: "An empty panel with an action and an empty inspector; activation updates a local count."

  defp description(:icon),
    do: "Every vendored glyph by name, and a consumer's own inline SVG, beside a named button."

  defp description(:icon_button),
    do:
      "Secondary, primary, disabled and pressed icon-only buttons, each named in words; activation updates a local count."

  defp description(:dialog),
    do:
      "Rename starts on its field, Details on its first link, and About, with no other control, on Close."

  defp description(:radio_group),
    do:
      "Arrow keys move and choose, and wrap; Collect in store is disabled and skipped. Contact has no choice yet and shows an error."

  defp description(:button),
    do:
      "Primary, secondary and disabled actions; activation updates a local count. Export records is busy until Finish export; while busy it stays a Tab stop and does nothing."

  defp description(:input),
    do:
      "Text, disabled, number, date and time inputs. Seats, Departure and Early start begin outside their bounds, so they are invalid with no error border."

  defp description(:disclosure),
    do: "Enter or Space shows and hides the content it controls; focus stays on the button."

  defp description(:collapsible),
    do:
      "Three sections stacked as an accordion, each its own Tab stop. Enter or Space shows or hides one; Redraw renders the page again and leaves them as they are."

  defp description(:spinner),
    do: "A spinner with its name hidden, and one that shows it."

  defp description(:progress),
    do:
      "Advance fills the import bar a quarter at a time; storage names its own value and the export does not know how far it has to go."

  defp description(:tab),
    do: "A selected and an unselected tab; only the selected tab is a Tab stop."

  defp description(:tabs),
    do:
      "The arrow keys move between tabs without selecting; Enter or Space selects. Refresh redraws the panel while focus stays on a tab."

  defp description(:sheet),
    do:
      "Each tree opens a non-modal sheet beside the list, which stays usable; Filters opens a modal sheet."

  defp description(:toast_group),
    do:
      "Each button sets one flash kind; an error stays until dismissed and the others leave after 8 seconds."

  defp description(:action_menu),
    do:
      "Enter, Space or Down opens the menu on the first action and Up on the last; arrows wrap, a letter jumps to a matching action, Escape closes and Download is disabled but reachable."

  defp description(:toolbar),
    do:
      "One tab stop: arrow keys move between controls, Home and End reach the ends, and Delete is skipped while disabled."

  defp description(id) when id in [:stack, :cluster, :grid, :split],
    do: "Resize the page to explore wrapping and arrangement."

  defp description(:table_inspector),
    do:
      "Synthetic records in compact density with local search, sorting, paging and selection. Search for \"no match\" to see the empty state and clear it. State carries across examples."

  defp description(:list_inspector),
    do:
      "Synthetic records as a searchable list beside their details. Search, select a record, then search for \"no match\" and clear it. State carries across examples."

  defp description(id) when id in [:data_table, :table_toolbar, :pagination],
    do:
      "Synthetic records in compact density with local search, sorting, paging and selection. State carries across examples."

  defp description(_id), do: "A named native control or region using the current theme."

  attr(:state, :map, required: true)
  attr(:node, Armature.Registry.Node, required: true)

  defp demo(assigns) do
    ~H"""
    <%= case @node.level do %>
      <% :atom -> %>
        <.atom_demo id={@node.id} state={@state} />
      <% :layout -> %>
        <.layout_demo id={@node.id} state={@state} />
      <% :molecule -> %>
        <.molecule_demo id={@node.id} state={@state} />
      <% :organism -> %>
        <.organism_demo id={@node.id} state={@state} />
      <% :template -> %>
        <.template_demo id={@node.id} state={@state} />
    <% end %>
    """
  end

  attr(:state, :map, required: true)
  attr(:id, :atom, required: true)

  defp atom_demo(assigns) do
    ~H"""
    <%= case @id do %>
      <% :eyebrow -> %>
        <Atoms.eyebrow>Library / Examples</Atoms.eyebrow>
      <% :button -> %>
        <Layouts.cluster>
          <Atoms.button id="example-action" phx-click="example:action">Activate</Atoms.button>
          <Atoms.button variant="secondary" phx-click="example:action">Secondary action</Atoms.button>
          <Atoms.button disabled>Unavailable</Atoms.button>
          <Atoms.button variant="secondary" disabled>Unavailable secondary</Atoms.button>
        </Layouts.cluster>
        <p role="status">Activated {@state.count} times.</p>
        <Layouts.cluster>
          <Atoms.button id="example-export" phx-click="example:export" busy={@state.exporting}>
            Export records
          </Atoms.button>
          <Atoms.button
            id="example-export-secondary"
            variant="secondary"
            busy={@state.exporting}
          >
            Export as CSV
          </Atoms.button>
          <Atoms.button
            id="example-export-finish"
            variant="secondary"
            phx-click="example:export-finish"
            disabled={!@state.exporting}
          >
            Finish export
          </Atoms.button>
        </Layouts.cluster>
        <p id="example-export-status" role="status">
          {if @state.exporting,
            do: "Exporting… Exports started: #{@state.export_starts}.",
            else: "Exports finished: #{@state.exports}."}
        </p>
      <% :link -> %>
        <Atoms.link href="#catalogue-usage">Read usage notes</Atoms.link>
      <% :icon -> %>
        <Layouts.cluster>
          <Atoms.button phx-click="example:action"><Atoms.icon name="plus" /> Add example</Atoms.button>
          <Atoms.button variant="secondary" phx-click="example:action">
            <Atoms.icon>
              <svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 3 21 12 12 21 3 12Z" /></svg>
            </Atoms.icon>
            Consumer glyph
          </Atoms.button>
        </Layouts.cluster>
        <p role="status">Added {@state.count} examples.</p>
        <h3>Vendored glyphs</h3>
        <ul id="example-icon-gallery" class={["armature-catalogue-icons"]}>
          <li :for={name <- Armature.Icons.names()}>
            <Atoms.icon name={name} /><code>{name}</code>
          </li>
        </ul>
      <% :input -> %>
        <Layouts.grid>
          <div class={["armature-field"]}>
            <Atoms.label for="example-input">Example name</Atoms.label>
            <Atoms.input id="example-input" value="Sample" />
          </div>
          <div class={["armature-field"]}>
            <Atoms.label for="example-input-disabled">Disabled name</Atoms.label>
            <Atoms.input id="example-input-disabled" value="Sample" disabled />
          </div>
          <div class={["armature-field"]}>
            <Atoms.label for="example-input-guests">Guests, 1 to 10 in threes</Atoms.label>
            <Atoms.input id="example-input-guests" type="number" value="4" min="1" max="10" step="3" />
          </div>
          <div class={["armature-field"]}>
            <Atoms.label for="example-input-seats">Seats, 1 to 10 in threes</Atoms.label>
            <Atoms.input id="example-input-seats" type="number" value="12" min="1" max="10" step="3" />
          </div>
          <div class={["armature-field"]}>
            <Atoms.label for="example-input-arrival">Arrival, 2027 to 2029</Atoms.label>
            <Atoms.input
              id="example-input-arrival"
              type="date"
              value="2028-03-15"
              min="2027-01-01"
              max="2029-12-31"
            />
          </div>
          <div class={["armature-field"]}>
            <Atoms.label for="example-input-departure">Departure, 2027 to 2029</Atoms.label>
            <Atoms.input
              id="example-input-departure"
              type="date"
              value="2026-12-31"
              min="2027-01-01"
              max="2029-12-31"
            />
          </div>
          <div class={["armature-field"]}>
            <Atoms.label for="example-input-start">Start, 09:00 to 17:00</Atoms.label>
            <Atoms.input id="example-input-start" type="time" value="10:30" min="09:00" max="17:00" />
          </div>
          <div class={["armature-field"]}>
            <Atoms.label for="example-input-early">Early start, 09:00 to 17:00</Atoms.label>
            <Atoms.input id="example-input-early" type="time" value="08:30" min="09:00" max="17:00" />
          </div>
        </Layouts.grid>
      <% :select -> %>
        <Atoms.label for="example-select">Size</Atoms.label>
        <Atoms.select
          id="example-select"
          options={[{"Small", "s"}, {"Large", "l"}]}
          prompt="Choose a size"
        />
      <% :textarea -> %>
        <Atoms.label for="example-textarea">Notes</Atoms.label>
        <Atoms.textarea id="example-textarea" value="Synthetic notes" />
      <% :label -> %>
        <Atoms.label for="example-labelled">Example name</Atoms.label>
        <Atoms.input id="example-labelled" value="Sample" />
        <Atoms.label for="example-labelled-hidden" visually_hidden>Search examples</Atoms.label>
        <Atoms.input id="example-labelled-hidden" type="search" placeholder="Label hidden visually" />
      <% :menu_item -> %>
        <div role="menu" aria-label="Example actions" class={["armature-menu-group"]}>
          <Atoms.menu_item id="example-menu-item" phx-click="example:menu" phx-value-action="Renamed">
            Rename
          </Atoms.menu_item>
          <Atoms.menu_item id="example-menu-item-disabled" disabled>Download</Atoms.menu_item>
          <Atoms.menu_item
            id="example-menu-item-error"
            tone="error"
            phx-click="example:menu"
            phx-value-action="Archived"
          >
            Archive
          </Atoms.menu_item>
        </div>
        <p role="status">{@state.menu_status}</p>
      <% :tab -> %>
        <div role="tablist" aria-label="Example tabs" class={["armature-tablist"]}>
          <Atoms.tab id="example-tab-first" selected controls="example-tab-first-panel">
            First
          </Atoms.tab>
          <Atoms.tab id="example-tab-second" controls="example-tab-second-panel">Second</Atoms.tab>
        </div>
        <div
          id="example-tab-first-panel"
          class={["armature-tabpanel"]}
          role="tabpanel"
          aria-labelledby="example-tab-first"
          tabindex="0"
        >
          <p>The first tab's panel.</p>
        </div>
        <div
          id="example-tab-second-panel"
          class={["armature-tabpanel"]}
          role="tabpanel"
          aria-labelledby="example-tab-second"
          tabindex="0"
          hidden
        >
        </div>
      <% :progress -> %>
        <Layouts.stack>
          <Atoms.progress id="example-import" label="Import" value={@state.imported} max={4} />
          <Layouts.cluster>
            <Atoms.button
              id="example-import-advance"
              phx-click="example:import"
              disabled={@state.imported == 4}
            >
              Advance
            </Atoms.button>
            <Atoms.button
              id="example-import-reset"
              variant="secondary"
              phx-click="example:import-reset"
            >
              Reset
            </Atoms.button>
          </Layouts.cluster>
          <Atoms.progress
            id="example-storage"
            label="Storage"
            value={3.2}
            max={8}
            value_label="3.2 of 8 GB"
          />
          <Atoms.progress id="example-export" label="Preparing export" />
        </Layouts.stack>
      <% :disclosure -> %>
        <Atoms.disclosure
          id="example-disclosure"
          expanded={@state.disclosed}
          controls="example-disclosure-content"
          phx-click="example:disclosure"
        >
          More options
        </Atoms.disclosure>
        <p :if={@state.disclosed} id="example-disclosure-content">
          Options appear here while the button is expanded.
        </p>
      <% :spinner -> %>
        <Layouts.stack>
          <Atoms.spinner id="example-spinner" />
          <Atoms.spinner id="example-spinner-shown" label="Loading records" show_label />
        </Layouts.stack>
      <% :status -> %>
        <Layouts.cluster>
          <Atoms.status
            :for={tone <- ~w(neutral success warning error)}
            tone={tone}
            label={String.capitalize(tone)}
          />
        </Layouts.cluster>
    <% end %>
    """
  end

  attr(:state, :map, required: true)
  attr(:id, :atom, required: true)

  defp layout_demo(assigns) do
    ~H"""
    <%= case @id do %>
      <% :stack -> %>
        <Layouts.stack>
          <p>First item</p><p>Second item</p><p>Third item</p>
        </Layouts.stack>
      <% :cluster -> %>
        <Layouts.cluster>
          <Atoms.status :for={number <- 1..8} label={"Item #{number}"} />
        </Layouts.cluster>
      <% :grid -> %>
        <Layouts.grid>
          <p :for={number <- 1..6}>Cell {number}</p>
        </Layouts.grid>
      <% :split -> %>
        <Layouts.split>
          <p>Main region</p><:secondary>
            <p>Secondary region</p>
          </:secondary>
        </Layouts.split>
    <% end %>
    """
  end

  attr(:state, :map, required: true)
  attr(:id, :atom, required: true)

  defp molecule_demo(assigns) do
    ~H"""
    <%= case @id do %>
      <% :page_heading -> %>
        <Molecules.page_heading
          id="example-page-heading"
          title="Example page"
          eyebrow="Library / Examples"
          description="A short sentence that says what this page is for."
        >
          <:actions><Atoms.status label="Ready" /></:actions>
        </Molecules.page_heading>
      <% :theme_switch -> %>
        <Layouts.stack>
          <Molecules.theme_switch id="example-theme" value={@state.theme} event="example:theme" />
          <Molecules.theme_switch
            id="example-theme-labelled"
            value={@state.theme}
            label="Appearance"
            label_visible
            event="example:theme"
          />
        </Layouts.stack>
        <p role="status">Selected theme: {@state.theme}</p>
      <% :field -> %>
        <.form
          for={@state.form}
          id="sample-form"
          phx-change="example:validate"
          phx-submit="example:save"
        >
          <Layouts.stack>
            <Molecules.field field={@state.form[:name]} label="Name" hint="The name people will see." />
            <Molecules.field
              field={@state.form[:size]}
              type="select"
              label="Size"
              prompt="Choose a size"
              options={[{"Small", "s"}, {"Large", "l"}]}
            />
            <Molecules.field field={@state.form[:notes]} type="textarea" label="Notes" />
            <Molecules.field field={@state.form[:accepted]} type="checkbox" label="Accept terms" />
            <Molecules.field
              id="example-error"
              label="Invalid example"
              value=""
              errors={["Enter a value."]}
            />
            <Molecules.field id="example-disabled" label="Disabled example" value="Fixed" disabled />
            <Molecules.field
              id="example-checkbox-disabled"
              name="remembered"
              type="checkbox"
              label="Remember this device"
              checked
              disabled
            />
            <Atoms.button type="submit">Save</Atoms.button>
            <Molecules.notice :if={@state.saved} id="example-saved" tone="success" result>
              Saved for this preview.
            </Molecules.notice>
          </Layouts.stack>
        </.form>
        <.form for={%{}} id="example-settings" phx-change="example:updates">
          <Layouts.stack>
            <Molecules.field
              id="example-updates"
              name="updates"
              type="switch"
              label="Email me updates"
              hint="Applies at once."
              checked={@state.updates}
            />
            <Molecules.field
              id="example-switch-disabled"
              name="locked"
              type="switch"
              label="Locked setting"
              checked
              disabled
            />
            <p role="status">Email updates are {if @state.updates, do: "on", else: "off"}.</p>
          </Layouts.stack>
        </.form>
      <% :radio_group -> %>
        <.form for={%{}} id="example-radio-form" phx-change="example:delivery">
          <Layouts.stack>
            <Molecules.radio_group
              id="example-delivery"
              name="delivery"
              label="Delivery"
              hint="Express arrives the next working day."
              value={@state.delivery}
              options={[
                {"Standard", "standard"},
                {"Express", "express"},
                [key: "Collect in store", value: "collect", disabled: true],
                {"Overnight", "overnight"}
              ]}
            />
            <p role="status">Delivery: {@state.delivery}.</p>
          </Layouts.stack>
        </.form>
        <.form for={%{}} id="example-contact-form">
          <Molecules.radio_group
            id="example-contact"
            name="contact"
            label="Contact"
            options={[{"Email", "email"}, {"Phone", "phone"}, {"Post", "post"}]}
            errors={["Choose how to contact you."]}
          />
        </.form>
      <% :collapsible -> %>
        <div>
          <Molecules.collapsible
            id="example-shipping"
            label="Shipping"
            open={MapSet.member?(@state.open_sections, "example-shipping")}
            event="example:section"
          >
            <p>Orders leave the warehouse within two working days.</p>
            <Atoms.link href="#catalogue-usage">Read the shipping terms</Atoms.link>
          </Molecules.collapsible>
          <Molecules.collapsible
            id="example-returns"
            label="Returns"
            open={MapSet.member?(@state.open_sections, "example-returns")}
            event="example:section"
          >
            <p>Return an unused item within thirty days for a refund.</p>
          </Molecules.collapsible>
          <Molecules.collapsible
            id="example-care"
            label="Care"
            open={MapSet.member?(@state.open_sections, "example-care")}
            event="example:section"
          >
            <p>Wipe clean with a damp cloth.</p>
          </Molecules.collapsible>
        </div>
        <Layouts.cluster>
          <Atoms.button
            id="example-sections-redraw"
            variant="secondary"
            phx-click="example:sections-redraw"
          >
            Redraw
          </Atoms.button>
          <p role="status">Redrawn {@state.sections_redrawn} times.</p>
        </Layouts.cluster>
      <% :notice -> %>
        <Layouts.stack>
          <Molecules.notice id="example-static" title="Information">
            Static guidance has no live region.
          </Molecules.notice>
          <Molecules.notice id="example-result" tone="success" result title="Saved">
            Announced politely.
          </Molecules.notice>
          <Molecules.notice id="example-warning" tone="warning" title="Review">
            Check your example values.
          </Molecules.notice>
          <Molecules.notice id="example-failure" tone="error" result title="Could not save">
            An error result is an alert.
          </Molecules.notice>
        </Layouts.stack>
      <% :confirm_dialog -> %>
        <h3 id="example-confirm-heading" tabindex="-1">Trees</h3>
        <ul id="example-confirm-trees">
          <li :for={name <- @state.trees} id={"example-tree-#{String.downcase(name)}"}>
            <Layouts.cluster>
              <span>{name}</span>
              <Organisms.action_menu
                id={"example-tree-#{String.downcase(name)}-menu"}
                label={"Actions for #{name}"}
              >
                <:item
                  id={"example-tree-#{String.downcase(name)}-remove"}
                  tone="error"
                  event="example:ask-remove"
                  value={%{name: name}}
                >
                  Remove…
                </:item>
              </Organisms.action_menu>
            </Layouts.cluster>
          </li>
        </ul>
        <Atoms.button
          :if={length(@state.trees) < 3}
          id="example-restore-trees"
          variant="secondary"
          phx-click="example:restore-trees"
        >
          Restore the trees
        </Atoms.button>
        <p role="status">{@state.confirm_status}</p>
        <Molecules.confirm_dialog
          id="example-confirm"
          open={@state.confirming != nil}
          title={"Remove #{@state.confirming}?"}
          confirm_label="Remove"
          tone="error"
          on_confirm="example:remove"
          on_cancel="example:keep"
          return_focus="example-confirm-heading"
        >
          <p>{@state.confirming} leaves the list. You can restore the trees afterwards.</p>
        </Molecules.confirm_dialog>
      <% :empty_state -> %>
        <Layouts.grid>
          <Organisms.panel id="example-empty-state-panel" heading="Example items">
            <Molecules.empty_state id="example-empty-state" title="No items yet">
              Items you add appear here.
              <:actions>
                <Atoms.button id="example-empty-state-add" phx-click="example:action">
                  Add an item
                </Atoms.button>
              </:actions>
            </Molecules.empty_state>
          </Organisms.panel>
          <Organisms.inspector id="example-empty-state-inspector" title="Item details">
            <Molecules.empty_state title="Nothing selected">
              Select an item to see its details.
            </Molecules.empty_state>
          </Organisms.inspector>
        </Layouts.grid>
        <p role="status">Added {@state.count} items.</p>
      <% :list_row -> %>
        <ul
          id="example-list-rows"
          class={["armature-list"]}
          role="listbox"
          aria-label="Example records"
          phx-hook="ArmatureList"
        >
          <Molecules.list_row
            :for={record <- Enum.take(@state.listed, 4)}
            id={"example-list-row-" <> record.id}
            value={record.id}
            select_event="record_select"
            selected={record.id == @state.selected_id}
          >
            {record.name}
            <:secondary>{record.id} · {record.group}</:secondary>
          </Molecules.list_row>
        </ul>
        <p role="status">{@state.selection_label}</p>
      <% :facts -> %>
        <Molecules.facts>
          <:fact label="Identifier">R-001</:fact>
          <:fact label="Score">42</:fact>
          <:fact label="State"><Atoms.status label="Available" tone="success" /></:fact>
        </Molecules.facts>
      <% :table_toolbar -> %>
        <Molecules.table_toolbar
          id="example-toolbar"
          query={@state.query}
          total={@state.records.total}
          search_event="record_search"
        >
          <:actions><Atoms.button phx-click="example:action">Add example</Atoms.button></:actions>
        </Molecules.table_toolbar>
        <p role="status">Added {@state.count} examples.</p>
      <% :pagination -> %>
        <Molecules.pagination
          id="example-pagination"
          page={@state.page}
          pages={@state.records.pages}
          first={@state.records.first}
          last={@state.records.last}
          total={@state.records.total}
          page_event="record_page"
          page_size={@state.page_size}
          page_sizes={[10, 25, 50]}
          size_event="record_size"
        />
      <% :icon_button -> %>
        <Layouts.cluster>
          <Molecules.icon_button
            id="example-icon-add"
            icon="plus"
            label="Add example"
            phx-click="example:action"
          />
          <Molecules.icon_button
            icon="pencil"
            label="Edit example"
            variant="primary"
            phx-click="example:action"
          />
          <Molecules.icon_button icon="trash-2" label="Delete example" disabled />
          <Molecules.icon_button icon="settings" label="Example settings" variant="primary" disabled />
          <Molecules.icon_button
            id="example-icon-toggle"
            icon="eye"
            label="Show hidden items"
            pressed={@state.hidden_shown}
            phx-click="example:toolbar"
            phx-value-action="hidden"
          />
          <Molecules.icon_button label="Consumer glyph" phx-click="example:action">
            <svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 3 21 12 12 21 3 12Z" /></svg>
          </Molecules.icon_button>
        </Layouts.cluster>
        <p role="status">
          Activated {@state.count} times. Hidden items {if(@state.hidden_shown,
            do: "shown",
            else: "concealed"
          )}.
        </p>
      <% :toolbar -> %>
        <Molecules.toolbar id="example-toolbar-actions" label="Item actions">
          <:group>
            <Molecules.icon_button
              id="example-toolbar-add"
              icon="plus"
              label="Add"
              phx-click="example:toolbar"
              phx-value-action="add"
            />
            <Molecules.icon_button
              id="example-toolbar-edit"
              icon="pencil"
              label="Edit"
              phx-click="example:toolbar"
              phx-value-action="edit"
            />
            <Molecules.icon_button
              id="example-toolbar-delete"
              icon="trash-2"
              label="Delete"
              disabled={@state.items == 0}
              phx-click="example:toolbar"
              phx-value-action="delete"
            />
          </:group>
          <:group label="View">
            <Molecules.icon_button
              id="example-toolbar-hidden"
              icon="eye"
              label="Show hidden items"
              pressed={@state.hidden_shown}
              phx-click="example:toolbar"
              phx-value-action="hidden"
            />
          </:group>
          <:group>
            <Molecules.icon_button
              id="example-toolbar-more"
              icon="ellipsis"
              label="More actions"
              phx-click="example:toolbar"
              phx-value-action="more"
            />
          </:group>
        </Molecules.toolbar>
        <p role="status">{@state.toolbar_status}</p>
        <h3>Vertical</h3>
        <Molecules.toolbar id="example-toolbar-vertical" label="Arrangement" orientation="vertical">
          <:group>
            <Atoms.button variant="secondary" phx-click="example:action">Move up</Atoms.button>
            <Atoms.button variant="secondary" phx-click="example:action">Move down</Atoms.button>
          </:group>
          <:group>
            <Molecules.icon_button icon="copy" label="Duplicate" phx-click="example:action" />
          </:group>
        </Molecules.toolbar>
        <p role="status">Arranged {@state.count} times.</p>
      <% :record_header -> %>
        <Molecules.record_header
          id="example-header"
          title="Example record"
          context="R-001"
          status="Available"
        >
          <:actions><Atoms.button phx-click="example:action">Review</Atoms.button></:actions>
        </Molecules.record_header>
        <p role="status">Reviewed {@state.count} times.</p>
    <% end %>
    """
  end

  attr(:state, :map, required: true)
  attr(:id, :atom, required: true)

  defp organism_demo(assigns) do
    ~H"""
    <%= case @id do %>
      <% :side_nav -> %>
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
      <% :top_bar -> %>
        <Organisms.top_bar context="Library / Examples">
          <:actions><Atoms.button phx-click="example:action">Activate</Atoms.button></:actions>
        </Organisms.top_bar>
        <p role="status">Activated {@state.count} times.</p>
      <% :grouped_nav -> %>
        <Organisms.grouped_nav
          id="example-grouped"
          label="Example components"
          event="example:choose"
          prompt="Choose a component"
          groups={[%{label: "Examples", items: example_nav()}]}
        />
        <p role="status">Selected destination: {@state.destination}</p>
      <% :panel -> %>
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
      <% :data_table -> %>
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
          <.details state={@state} />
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
      <% :dialog -> %>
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
      <% :action_menu -> %>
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
      <% :sheet -> %>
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
      <% :tabs -> %>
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
      <% :toast_group -> %>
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
      <% :inspector -> %>
        <Atoms.button phx-click="record_select" phx-value-id="R-001">Inspect R-001</Atoms.button>
        <Organisms.inspector id="example-inspector" title="Example details">
          <.details state={@state} />
        </Organisms.inspector>
    <% end %>
    """
  end

  attr(:state, :map, required: true)
  attr(:id, :atom, required: true)

  defp template_demo(assigns) do
    ~H"""
    <%= case @id do %>
      <% :app_shell -> %>
        <Templates.app_shell
          id="example-shell"
          title="Library"
          nav_label="Example sections"
          section_label="Sections"
          heading="Example page"
          heading_id="example-shell-heading"
          eyebrow="Library / Examples"
          context="Library / Examples"
          items={example_nav()}
        >
          <:footnote>Synthetic content</:footnote>
          <:top_actions>
            <Molecules.theme_switch
              id="example-shell-theme"
              value={@state.theme}
              event="example:theme"
            />
          </:top_actions>
          <Organisms.panel id="example-shell-panel" heading="Content">
            <p>A recomposable application shell.</p>
          </Organisms.panel>
        </Templates.app_shell>
      <% :table_inspector -> %>
        <Templates.table_inspector
          id="example-records"
          density="compact"
          rows={@state.records.rows}
          caption="Synthetic records"
          query={@state.query}
          search_event="record_search"
          total={@state.records.total}
          sort_by={@state.sort_by}
          sort_direction={@state.sort_direction}
          sort_event="record_sort"
          selected_id={@state.selected_id}
          select_event="record_select"
          selection_label={@state.selection_label}
          page={@state.page}
          pages={@state.records.pages}
          first={@state.records.first}
          last={@state.records.last}
          page_event="record_page"
          page_size={@state.page_size}
          page_sizes={[10, 25, 50]}
          size_event="record_size"
        >
          <:col :let={row} label="Identifier">{row.id}</:col>
          <:col :let={row} label="Name" sort_key="name" row_label>
            {row.name}{" "}<small>{row.group}</small>
          </:col>
          <:col :let={row} label="Score" numeric sort_key="score">{row.score}</:col>
          <:details><.details state={@state} /></:details>
        </Templates.table_inspector>
      <% :list_inspector -> %>
        <Templates.list_inspector
          id="example-list"
          items={@state.listed}
          list_label="Synthetic records"
          query={@state.query}
          search_event="record_search"
          selected_id={@state.selected_id}
          select_event="record_select"
          selection_label={@state.selection_label}
        >
          <:item :let={record}>{record.name}</:item>
          <:secondary :let={record}>{record.id} · {record.group}</:secondary>
          <:details><.details state={@state} rows={@state.listed} /></:details>
        </Templates.list_inspector>
    <% end %>
    """
  end

  attr(:state, :map, required: true)
  attr(:rows, :list, default: nil)

  defp details(assigns) do
    assigns = assign(assigns, :rows, assigns.rows || assigns.state.records.rows)

    ~H"""
    <%= if @state.selected do %>
      <Molecules.record_header
        id="example-selected-record"
        title={@state.selected.name}
        context={@state.selected.id}
        status="Available"
      />
      <Molecules.facts>
        <:fact label="Group">{@state.selected.group}</:fact>
        <:fact label="Score">{@state.selected.score}</:fact>
      </Molecules.facts>
      <p :if={!Enum.any?(@rows, &(&1.id == @state.selected_id))}>
        The selected record is outside the current results.
      </p>
    <% else %>
      <p>Select a record to see its details.</p>
    <% end %>
    """
  end
end
