defmodule Armature.Catalogue.BaselineExamples.MoleculeDemos do
  @moduledoc false
  # Molecule demonstrations, with the state and events they introduce.
  use Phoenix.Component
  alias Armature.Catalogue.BaselineExamples.RecordBrowser
  alias Armature.Components.Atoms
  alias Armature.Components.Layouts
  alias Armature.Components.Molecules
  alias Armature.Components.Organisms

  @editable ~w(Alder Birch)
  @themes Armature.Components.themes()

  @doc false
  def example(:page_heading), do: %{render: &page_heading_demo/1}

  def example(:theme_switch),
    do: %{
      description:
        "System, Light and Dark as native radios. The second switch shows its legend; both share one choice.",
      render: &theme_switch_demo/1
    }

  def example(:field),
    do: %{
      description:
        "Hint, validation, select, textarea, checkbox and disabled controls. Submit an empty name to see an error. The switch applies at once. The sliders move with Right and Up, Left and Down, Page Up and Page Down by a tenth, and Home and End; a distance past 40 km shows an error.",
      render: &field_demo/1
    }

  def example(:radio_group),
    do: %{
      description:
        "Arrow keys move and choose, and wrap; Collect in store is disabled and skipped. Plan is the cards layout: each card describes its choice, a click anywhere on it checks it, and Enterprise is disabled. Reminders describes one option in the list layout. Contact has no choice yet and shows an error.",
      render: &radio_group_demo/1
    }

  def example(:breadcrumb),
    do: %{
      description:
        "Each page above Invoice 42 is a link and a Tab stop; the current page is plain text. Narrow the window and the trail wraps between items, and the long warehouse name wraps within its item. The second trail is at the top page.",
      render: &breadcrumb_demo/1
    }

  def example(:collapsible),
    do: %{
      description:
        "Three sections stacked as an accordion, each its own Tab stop. Enter or Space shows or hides one; Redraw renders the page again and leaves them as they are.",
      render: &collapsible_demo/1
    }

  def example(:notice),
    do: %{
      description:
        "Static guidance, polite results and error alerts. Each success, warning and error notice shows its tone icon and starts with its tone in words for screen readers; the last three have no title.",
      render: &notice_demo/1
    }

  def example(:confirm_dialog),
    do: %{
      description:
        "Each row's menu has a Remove item that asks first; Cancel keeps the tree and Remove takes it out.",
      render: &confirm_dialog_demo/1
    }

  def example(:empty_state),
    do: %{
      description:
        "An empty panel with an action, an empty inspector, and a panel whose empty state is one message with no title; activation updates a local count.",
      render: &empty_state_demo/1
    }

  def example(:list_row),
    do: %{
      description:
        "Four synthetic records as listbox options. Tab into the list, then use the arrow keys, Home and End; selection follows focus.",
      render: &list_row_demo/1
    }

  def example(:facts), do: %{render: &facts_demo/1}

  def example(:table_frame),
    do: %{
      description: "A native table assembled from headings and ordinary cells.",
      render: &simple_table/1
    }

  def example(:table_heading),
    do: %{
      description: "Sort by name without changing the Tab order inside a row.",
      render: &editable_table/1
    }

  def example(:table_detail),
    do: %{
      description: "Open several notes. Each form belongs to its own row. Cedar is read-only.",
      render: &editable_table/1
    }

  def example(:table_toolbar),
    do: %{description: RecordBrowser.description(), render: &table_toolbar_demo/1}

  def example(:pagination),
    do: %{description: RecordBrowser.description(), render: &pagination_demo/1}

  def example(:icon_button),
    do: %{
      description:
        "Secondary, primary, disabled and pressed icon-only buttons, each named in words; activation updates a local count.",
      render: &icon_button_demo/1
    }

  def example(:toolbar),
    do: %{
      description:
        "One tab stop: arrow keys move between controls, Home and End reach the ends, and Delete is skipped while disabled.",
      render: &toolbar_demo/1
    }

  def example(:record_header), do: %{render: &record_header_demo/1}

  def example(:message),
    do: %{
      description:
        "Someone else's messages sit at the start and the reader's at the end; each names its speaker in words. A marker is a quiet centred line, and a time or a link in it stays on that line. The words keep their line breaks, a long link wraps, and a failed message says so in words as well as colour.",
      render: &message_demo/1
    }

  def example(:trace),
    do: %{
      description:
        "A reply carries the trace of its steps in its note, collapsed until opened. Each step with details is a disclosure of its own; one step failed and says so in words. The second trace is still working: Next step finishes the running step and starts the next, and its words follow along.",
      render: &trace_demo/1
    }

  def example(:step_list),
    do: %{
      description:
        "A numbered launch in every state: done with a time in its detail, running and announced, waiting, and one that failed and says why. Advance moves the launch on a stage. Below it, a flow a person moves through, unnumbered, with the step they are on; checks whose steps say their state in their own words; and ordered stages with no state at all.",
      render: &step_list_demo/1
    }

  def example(:identifier),
    do: %{
      description:
        "A record ID inline, a commit SHA and a long address with copy buttons, each named for what it copies. A copy says Copied, or says it could not copy and selects the text; Next record redraws the example without clearing those words. The narrow column shows the address wrapping beside its button.",
      render: &identifier_demo/1
    }

  def example(_id), do: nil

  @doc false
  def init do
    %{
      form: to_form(%{"name" => "", "accepted" => false}, as: :sample),
      saved: false,
      theme: "auto",
      items: 0,
      hidden_shown: false,
      toolbar_status: "No toolbar action yet.",
      note_rows: ~w(Alder Birch Cedar),
      open_notes: MapSet.new(),
      notes: %{},
      drafts: %{},
      note_order: "asc",
      trees: ~w(Alder Birch Cedar),
      confirming: nil,
      confirm_status: "Nothing removed yet.",
      updates: false,
      delivery: "standard",
      open_sections: MapSet.new(["example-shipping"]),
      sections_redrawn: 0,
      brightness: "40",
      distance: "12",
      identifier_record: 142,
      launch_stage: 1,
      plan: "starter",
      working_steps: [
        %{id: "example-working-request", title: "Read the request", state: "done"},
        %{id: "example-working-customer", title: "Look up the customer", state: "running"}
      ]
    }
  end

  @doc false
  def handle_event("example:order-notes", %{"key" => "name"}, state) do
    order = if state.note_order == "asc", do: "desc", else: "asc"
    %{state | note_order: order, note_rows: Enum.reverse(state.note_rows)}
  end

  def handle_event("example:toggle-note", %{"id" => id}, state) when id in @editable do
    open = state.open_notes
    next = if MapSet.member?(open, id), do: MapSet.delete(open, id), else: MapSet.put(open, id)
    %{state | open_notes: next}
  end

  def handle_event("example:draft-note", %{"record" => id, "note" => note}, state)
      when id in @editable do
    %{state | drafts: Map.put(state.drafts, id, note)}
  end

  def handle_event("example:save-note", %{"record" => id, "note" => note}, state)
      when id in @editable do
    %{state | notes: Map.put(state.notes, id, note), drafts: Map.delete(state.drafts, id)}
  end

  def handle_event("example:theme", %{"theme" => theme}, state) when theme in @themes,
    do: %{state | theme: theme}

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

  def handle_event("example:delivery", %{"delivery" => delivery}, state)
      when delivery in ~w(standard express overnight),
      do: %{state | delivery: delivery}

  def handle_event("example:section", %{"id" => id}, state)
      when id in ~w(example-shipping example-returns example-care),
      do: %{state | open_sections: toggle(state.open_sections, id)}

  def handle_event("example:sections-redraw", _params, state),
    do: %{state | sections_redrawn: state.sections_redrawn + 1}

  def handle_event("example:updates", %{"updates" => updates}, state),
    do: %{state | updates: updates == "true"}

  def handle_event(
        "example:sliders",
        %{"brightness" => brightness, "distance" => distance},
        state
      ),
      do: %{state | brightness: brightness, distance: distance}

  def handle_event("example:trace-toggle", %{"id" => id}, state)
      when id in ~w(example-trace example-trace-invoices example-trace-quote example-trace-bank example-working) do
    %{state | open_sections: toggle(state.open_sections, id)}
  end

  def handle_event("example:trace-next", _params, state),
    do: %{state | working_steps: next_working_step(state.working_steps)}

  def handle_event("example:plan", %{"plan" => plan}, state)
      when plan in ~w(starter team),
      do: %{state | plan: plan}

  def handle_event("example:launch-advance", _params, state),
    do: %{state | launch_stage: rem(state.launch_stage + 1, 4)}

  def handle_event("example:next-record", _params, state),
    do: %{state | identifier_record: state.identifier_record + 1}

  def handle_event(_event, _params, state), do: state

  defp toggle(set, id),
    do: if(MapSet.member?(set, id), do: MapSet.delete(set, id), else: MapSet.put(set, id))

  @working_titles ["Look up the customer", "Check the open invoices", "Draft the reply"]

  # Finish the running step and start the next, until every title is done.
  defp next_working_step(steps) do
    finished = Enum.map(steps, &%{&1 | state: "done"})

    case Enum.at(@working_titles, length(steps) - 1) do
      nil ->
        finished

      title ->
        id = "example-working-" <> (title |> String.downcase() |> String.replace(" ", "-"))
        finished ++ [%{id: id, title: title, state: "running"}]
    end
  end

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

  defp page_heading_demo(assigns) do
    ~H"""
    <Molecules.page_heading
      id="example-page-heading"
      title="Example page"
      eyebrow="Library / Examples"
      description="A short sentence that says what this page is for."
    >
      <:actions><Atoms.status label="Ready" /></:actions>
    </Molecules.page_heading>
    """
  end

  attr(:state, :map, required: true)

  defp theme_switch_demo(assigns) do
    ~H"""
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
    """
  end

  attr(:state, :map, required: true)

  defp field_demo(assigns) do
    ~H"""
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
    <.form for={%{}} id="example-sliders" phx-change="example:sliders">
      <Layouts.stack>
        <Molecules.field
          id="example-brightness"
          name="brightness"
          type="range"
          label="Brightness"
          unit="%"
          step="5"
          hint="Applies to every screen."
          value={@state.brightness}
        />
        <Molecules.field
          id="example-distance"
          name="distance"
          type="range"
          label="Search distance"
          unit=" km"
          min="0"
          max="50"
          value={@state.distance}
          errors={distance_errors(@state.distance)}
        />
        <Molecules.field
          id="example-volume"
          name="volume"
          type="range"
          label="Volume"
          unit="%"
          value="70"
          disabled
        />
        <p id="example-sliders-received">
          The server has brightness {@state.brightness}% and distance {@state.distance} km.
        </p>
      </Layouts.stack>
    </.form>
    """
  end

  defp distance_errors(distance) do
    case Integer.parse(distance) do
      {km, ""} when km > 40 -> ["Choose 40 km or less."]
      _ -> []
    end
  end

  attr(:state, :map, required: true)

  defp radio_group_demo(assigns) do
    ~H"""
    <Layouts.stack>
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
      <.form for={%{}} id="example-plan-form" phx-change="example:plan">
        <Layouts.stack>
          <Molecules.radio_group
            id="example-plan"
            name="plan"
            label="Plan"
            layout="cards"
            value={@state.plan}
            options={[
              [key: "Starter", value: "starter", description: "One site and email support."],
              [
                key: "Team",
                value: "team",
                description: "Five sites, shared logins and phone support."
              ],
              [
                key: "Enterprise",
                value: "enterprise",
                description: "Talk to us first; it needs a contract.",
                disabled: true
              ]
            ]}
          />
          <p role="status">Plan: {@state.plan}.</p>
        </Layouts.stack>
      </.form>
      <.form for={%{}} id="example-reminder-form">
        <Molecules.radio_group
          id="example-reminder"
          name="reminder"
          label="Reminders"
          value="day"
          options={[
            [key: "A day before", value: "day", description: "Sent at 9:00 the day before."],
            [key: "An hour before", value: "hour"]
          ]}
        />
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
    </Layouts.stack>
    """
  end

  defp breadcrumb_demo(assigns) do
    ~H"""
    <Molecules.breadcrumb id="example-breadcrumb">
      <:item href="#example-breadcrumb-home">Home</:item>
      <:item href="#example-breadcrumb-warehouses">Warehouses</:item>
      <:item href="#example-breadcrumb-warehouse">
        Northern Ontario Regional Distribution Warehouse
      </:item>
      <:item href="#example-breadcrumb-invoices">Invoices</:item>
      <:item>Invoice 42</:item>
    </Molecules.breadcrumb>
    <Molecules.breadcrumb id="example-breadcrumb-top" label="Breadcrumb at the top page">
      <:item>Home</:item>
    </Molecules.breadcrumb>
    """
  end

  attr(:state, :map, required: true)

  defp collapsible_demo(assigns) do
    ~H"""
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
    """
  end

  defp notice_demo(assigns) do
    ~H"""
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
      <Molecules.notice id="example-untitled-success" tone="success">
        Your changes are saved.
      </Molecules.notice>
      <Molecules.notice id="example-untitled-warning" tone="warning">
        This address has not been checked yet.
      </Molecules.notice>
      <Molecules.notice id="example-untitled-error" tone="error">
        The file could not be read. Choose another file.
      </Molecules.notice>
    </Layouts.stack>
    """
  end

  attr(:state, :map, required: true)

  defp confirm_dialog_demo(assigns) do
    ~H"""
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
    """
  end

  attr(:state, :map, required: true)

  defp empty_state_demo(assigns) do
    ~H"""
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
      <Organisms.panel id="example-empty-state-untitled-panel" heading="Example enquiries">
        <Molecules.empty_state id="example-empty-state-untitled">
          Enquiries appear here as they arrive.
        </Molecules.empty_state>
      </Organisms.panel>
    </Layouts.grid>
    <p role="status">Added {@state.count} items.</p>
    """
  end

  attr(:state, :map, required: true)

  defp list_row_demo(assigns) do
    ~H"""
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
    """
  end

  defp facts_demo(assigns) do
    ~H"""
    <Molecules.facts>
      <:fact label="Identifier">R-001</:fact>
      <:fact label="Score">42</:fact>
      <:fact label="State"><Atoms.status label="Available" tone="success" /></:fact>
    </Molecules.facts>
    """
  end

  defp simple_table(assigns) do
    ~H"""
    <Molecules.table_frame id="example-simple" caption="Trees">
      <:head>
        <Molecules.table_heading label="Name" />
        <Molecules.table_heading label="Group" />
      </:head>
      <tbody>
        <tr>
          <td>Alder</td><td>Deciduous</td>
        </tr>
        <tr>
          <td>Cedar</td><td>Evergreen</td>
        </tr>
      </tbody>
    </Molecules.table_frame>
    """
  end

  defp editable_table(assigns) do
    assigns = assign(assigns, :editable, @editable)

    ~H"""
    <Molecules.table_frame id="example-notes" caption="Field notes">
      <:head>
        <Molecules.table_heading
          label="Name"
          sort_key="name"
          sort_event="example:order-notes"
          sort_by="name"
          sort_direction={@state.note_order}
        />
        <Molecules.table_heading label="Access" class="armature-note-access" />
        <Molecules.table_heading label="Actions" />
      </:head>
      <tbody :for={name <- @state.note_rows} :key={name} id={"notes-#{name}"}>
        <% expanded = MapSet.member?(@state.open_notes, name) %>
        <tr>
          <th scope="row"><Atoms.link href={"#notes-#{name}"}>{name}</Atoms.link></th>
          <td class="armature-note-access">{if name in @editable, do: "Editor", else: "Reader"}</td>
          <td>
            <Atoms.disclosure
              :if={name in @editable}
              controls={"note-#{name}"}
              expanded={expanded}
              phx-click="example:toggle-note"
              phx-value-id={name}
            >
              Notes for {name}
            </Atoms.disclosure>
          </td>
        </tr>
        <Molecules.table_detail
          :if={name in @editable}
          id={"note-#{name}"}
          colspan={3}
          expanded={expanded}
        >
          <form id={"edit-#{name}"} phx-change="example:draft-note" phx-submit="example:save-note">
            <input type="hidden" name="record" value={name} />
            <Layouts.cluster>
              <Atoms.label for={"text-#{name}"}>Note for {name}</Atoms.label>
              <Atoms.input
                id={"text-#{name}"}
                name="note"
                value={@state.drafts[name] || @state.notes[name]}
              />
              <Atoms.button type="submit">Save note</Atoms.button>
            </Layouts.cluster>
            <p :if={Map.has_key?(@state.notes, name)} role="status">
              Saved for {name}: {@state.notes[name]}
            </p>
          </form>
        </Molecules.table_detail>
      </tbody>
    </Molecules.table_frame>
    """
  end

  attr(:state, :map, required: true)

  defp table_toolbar_demo(assigns) do
    ~H"""
    <Molecules.table_toolbar
      id="example-toolbar"
      search_debounce={250}
      search_placeholder="Name or identifier"
      search_maxlength={80}
      query={@state.query}
      total={@state.records.total}
      search_event="record_search"
    >
      <:actions><Atoms.button phx-click="example:action">Add example</Atoms.button></:actions>
    </Molecules.table_toolbar>
    <p role="status">Added {@state.count} examples.</p>
    """
  end

  attr(:state, :map, required: true)

  defp pagination_demo(assigns) do
    ~H"""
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
    """
  end

  attr(:state, :map, required: true)

  defp icon_button_demo(assigns) do
    ~H"""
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
    """
  end

  attr(:state, :map, required: true)

  defp toolbar_demo(assigns) do
    ~H"""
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
    """
  end

  attr(:state, :map, required: true)

  defp record_header_demo(assigns) do
    ~H"""
    <Molecules.record_header
      id="example-header"
      title="Example record"
      context="R-001"
      status="Available"
    >
      <:actions><Atoms.button phx-click="example:action">Review</Atoms.button></:actions>
    </Molecules.record_header>
    <p role="status">Reviewed {@state.count} times.</p>
    """
  end

  defp trace_demo(assigns) do
    assigns =
      assign(assigns,
        open: &MapSet.member?(assigns.state.open_sections, &1),
        working_label: working_label(assigns.state.working_steps)
      )

    ~H"""
    <Layouts.stack>
      <Molecules.message
        id="example-trace-message"
        from="Bookkeeping assistant"
        time="10:46"
        datetime="2027-03-04T10:46:00Z"
        body="Northwind owes $4,800 for the panel upgrade. I used last week's bank balance, because the bank feed did not answer."
      >
        <:note>
          <Molecules.trace
            id="example-trace"
            label="Worked through 3 steps"
            open={@open.("example-trace")}
            event="example:trace-toggle"
            step_event="example:trace-toggle"
          >
            <:step
              id="example-trace-invoices"
              title="Searched the March invoices"
              state="done"
              open={@open.("example-trace-invoices")}
            >
              <p>Found 14 invoices; 2 are unpaid.</p>
            </:step>
            <:step
              id="example-trace-quote"
              title="Read the Northwind quote"
              state="done"
              open={@open.("example-trace-quote")}
            >
              <p>Quote Q-2207: panel upgrade, $4,800, accepted on 2 March.</p>
            </:step>
            <:step
              id="example-trace-bank"
              title="Checked the bank feed"
              state="error"
              open={@open.("example-trace-bank")}
            >
              <p>The bank feed did not answer within 30 seconds.</p>
            </:step>
          </Molecules.trace>
        </:note>
      </Molecules.message>
      <Molecules.trace
        id="example-working"
        label={@working_label}
        open={@open.("example-working")}
        event="example:trace-toggle"
      >
        <:step :for={step <- @state.working_steps} id={step.id} title={step.title} state={step.state} />
      </Molecules.trace>
      <div>
        <Atoms.button id="example-trace-next" variant="secondary" phx-click="example:trace-next">
          Next step
        </Atoms.button>
      </div>
    </Layouts.stack>
    """
  end

  defp working_label(steps) do
    case Enum.find(steps, &(&1.state == "running")) do
      nil -> "Worked through #{length(steps)} steps"
      step -> "Working: " <> step.title
    end
  end

  attr(:state, :map, required: true)

  defp message_demo(assigns) do
    ~H"""
    <Layouts.stack>
      <Molecules.message id="example-message-day" side="center" body="Today" />
      <Molecules.message
        id="example-message-ada"
        from="Ada Lovelace"
        time="10:42"
        datetime="2026-12-08T10:42:00Z"
        body={invoice_words()}
      />
      <Molecules.message
        id="example-message-sent"
        side="end"
        from="You"
        time="10:44"
        datetime="2026-12-08T10:44:00Z"
        body="Thanks, sending it today."
        status="Sent"
      />
      <Molecules.message
        id="example-message-failed"
        side="end"
        from="You"
        time="10:45"
        datetime="2026-12-08T10:45:00Z"
        body="And the April one?"
        status="Not sent. The connection dropped."
        status_tone="error"
      >
        <:note>
          <Atoms.button id="example-message-retry" variant="secondary">Try again</Atoms.button>
        </:note>
      </Molecules.message>
      <%!-- phx-no-format: a marker's line breaks show, so its markup stays on one line --%>
      <Molecules.message id="example-message-photos" side="center" phx-no-format>3 photos added to <Atoms.link href="#catalogue-usage">Our work</Atoms.link></Molecules.message>
      <%!-- phx-no-format: a marker's line breaks show, so its markup stays on one line --%>
      <Molecules.message id="example-message-joined" side="center" phx-no-format><Atoms.timestamp at="2026-12-08T10:50:00Z">10:50</Atoms.timestamp> Grace Hopper joined</Molecules.message>
    </Layouts.stack>
    """
  end

  # Two lines and a long link, so the example shows both.
  defp invoice_words,
    do:
      "The March invoice is ready.\nThe draft is at https://example.com/invoices/2026/03/drafts/northwind-panel-upgrade-final"

  defp identifier_demo(assigns) do
    ~H"""
    <Layouts.stack>
      <div>
        Record
        <Molecules.identifier id="example-identifier-record" value={"R-#{@state.identifier_record}"} />
        was updated.
      </div>
      <div>
        Commit
        <Molecules.identifier
          id="example-identifier-sha"
          value="9f2c4e1a7b3d5f60812a4c6e8b0d2f4a6c8e0b1d"
          copy
          label="commit SHA"
        />
      </div>
      <div style="max-inline-size: var(--armature-search-width);">
        <Molecules.identifier
          id="example-identifier-address"
          value="storage-account-7f3a.region-north.example.com/archive/2026/09/26"
          copy
          label="archive address"
        />
      </div>
      <Layouts.cluster>
        <Atoms.button id="example-identifier-next" variant="secondary" phx-click="example:next-record">
          Next record
        </Atoms.button>
      </Layouts.cluster>
    </Layouts.stack>
    """
  end

  @launch_stages [
    {"example-launch-copy", "Copy the system"},
    {"example-launch-agent", "Start the agent"},
    {"example-launch-check", "Check the address"},
    {"example-launch-open", "Open to visitors"}
  ]

  defp step_list_demo(assigns) do
    assigns =
      assign(assigns,
        stages:
          @launch_stages
          |> Enum.with_index()
          |> Enum.map(fn {{id, title}, index} ->
            %{id: id, title: title, state: launch_state(index, assigns.state.launch_stage)}
          end)
      )

    ~H"""
    <Layouts.stack>
      <Molecules.step_list id="example-launch" label="Launch stages" numbered>
        <:step :for={stage <- @stages} id={stage.id} title={stage.title} state={stage.state}>
          <%= case stage.state do %>
            <% "done" -> %>
              Finished <Atoms.timestamp at={~U[2026-09-26 14:05:09Z]} />
            <% "running" -> %>
              Waiting for its first report.
            <% "error" -> %>
              The address did not answer within 30 seconds.
            <% _ -> %>
          <% end %>
        </:step>
      </Molecules.step_list>
      <Layouts.cluster>
        <Atoms.button
          id="example-launch-advance"
          variant="secondary"
          phx-click="example:launch-advance"
        >
          Advance
        </Atoms.button>
      </Layouts.cluster>
      <Molecules.step_list id="example-signup" label="Getting a number">
        <:step id="example-signup-area" title="Choose an area" state="done" />
        <:step id="example-signup-number" title="Pick a number" state="current" />
        <:step id="example-signup-confirm" title="Confirm" state="waiting" />
      </Molecules.step_list>
      <Molecules.step_list id="example-checks" label="Site checks">
        <:step id="example-checks-address" title="Point the address" state="done" />
        <:step
          id="example-checks-mail"
          title="Send a test email"
          state="error"
          state_text="Needs attention"
        >
          The mail server refused the message.
        </:step>
        <:step
          id="example-checks-renew"
          title="Renew the certificate"
          state="waiting"
          state_text="Waiting for attention"
        />
        <:step
          id="example-checks-backup"
          title="Restore a backup"
          state="waiting"
          state_text="Not yet verified"
        />
      </Molecules.step_list>
      <Molecules.step_list id="example-stages" label="How a site takes shape" numbered>
        <:step id="example-stages-describe" title="Describe the work">
          What you do and where you do it.
        </:step>
        <:step id="example-stages-shape" title="Shape the pages" />
        <:step id="example-stages-publish" title="Publish" />
      </Molecules.step_list>
    </Layouts.stack>
    """
  end

  # Stages before the launch's place are done and the one at it runs; the
  # third stage fails when the launch reaches it.
  defp launch_state(index, stage) when index < stage, do: "done"
  defp launch_state(2, 2), do: "error"
  defp launch_state(index, index), do: "running"
  defp launch_state(_index, _stage), do: "waiting"
end
