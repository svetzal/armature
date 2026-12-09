defmodule Armature.Catalogue.BaselineExamples.OrganismDemos do
  @moduledoc false
  # Organism demonstrations, with the state and events they introduce.
  use Phoenix.Component
  alias Armature.Catalogue.BaselineExamples.RecordBrowser
  alias Armature.Catalogue.Records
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
    do: %{
      description:
        RecordBrowser.description() <>
          " The last table takes its rows from a LiveView stream: it sorts, selects and moves by keys the same way, and shows its empty words when every row is removed.",
      render: &data_table_demo/1
    }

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

  def example(:calendar),
    do: %{
      description:
        "Today is 18 March 2027 here. Arrows move by day and week, Home and End to the week's ends, Page Up and Page Down by month and with Shift by year; Enter or Space chooses. Days before 5 March and after 20 June are disabled but reachable, and the calendar stays within March to June: the month buttons are disabled at those months and Page Up and Page Down stop at 5 March and 20 June.",
      render: &calendar_demo/1
    }

  def example(:date_picker),
    do: %{
      description:
        "Type a date, or open the calendar with its button: focus goes to the field's date, else today (18 March 2027 here). Choosing a day fills the field; Escape or a click outside closes the calendar. Dates before 5 March and after 20 June 2027 are out of bounds.",
      render: &date_picker_demo/1
    }

  def example(:combobox),
    do: %{
      description:
        "Type part of a customer's name or email: the catalogue filters the twelve customers on the server. Down and Up move through the options, Enter or a click chooses, and Tab moves on without choosing. Escape closes the list, and a second Escape clears the choice. Leaving puts back the chosen name. Type \"zz\" for no matches.",
      render: &combobox_demo/1
    }

  def example(:tree_view),
    do: %{
      description:
        "Files is single-select: Enter, Space or a click selects. Regions is multi-select: Space toggles, Shift with an arrow or Space selects more, and Ctrl+A selects every visible region. Down and Up move, Right and Left expand, collapse and move between parent and child, Home and End go to the ends, * expands the siblings and a letter jumps. Archive loads its children when you press Finish loading; Scratch is empty.",
      render: &tree_view_demo/1
    }

  def example(:tree_grid),
    do: %{
      description:
        "Rows and cells both take focus. On a row, Down and Up move, Right expands and then enters the first cell, and Left collapses or goes to the parent row. In a cell, the arrows move cell by cell and Left from the first cell returns to the row. Enter or Space selects the row; selection never follows focus. Archive loads its children when you press Finish loading; Scratch is empty.",
      render: &tree_grid_demo/1
    }

  def example(:feed),
    do: %{
      description:
        "Each article is a Tab stop, then its Dismiss button. Page Down and Page Up move between articles and, past either end, ask for more; Ctrl+End and Ctrl+Home leave the feed. Reaching the first or last article by focus or scrolling also asks. Finish loading delivers what was asked for, and Add an entry adds one after the latest. Mentions empties to No items.",
      render: &feed_demo/1
    }

  def example(:conversation),
    do: %{
      description:
        "The log opens at the newest message and is one Tab stop; with focus on it, the arrows, Page Up, Page Down, Home and End scroll it. Receive a reply adds a message: at the newest it stays in view, and after scrolling back the jump control counts what arrived. Send a message always goes to the newest. Quiet has no messages yet.",
      render: &conversation_demo/1
    }

  def example(:reorderable_list),
    do: %{
      description:
        "Drag a row by its move button, or Tab to it and press Space, then the arrow keys, Home or End, then Space to drop; Escape puts it back. Each step is announced. The server keeps the order and refuses any move that takes Archive off the last place, so that row goes back. Add a queue redraws the list from the server; a picked-up row stays picked up.",
      render: &reorderable_list_demo/1
    }

  def example(:drop_zone),
    do: %{
      description:
        "Drop files on the zone, or Tab to Choose files and press Enter or Space. Each file uploads into the attachments below it, with its progress, and its Remove button cancels it. A PDF, image or text file up to 2 MB is accepted, and up to three files; anything else says why.",
      render: &drop_zone_demo/1
    }

  def example(:attachments),
    do: %{
      description:
        "A message carries its files in its note; each name opens the file. In the form's list, each name and Remove button is a Tab stop. Remove a file and focus moves to the same button on the file in its place, then to the group when none is left. Add a file starts an upload with no known amount; Continue uploads moves each upload on until it is ready. One file failed and says why.",
      render: &attachments_demo/1
    }

  def example(:composer),
    do: %{
      description:
        "Enter sends and Shift+Enter starts a new line; Enter does nothing while the message is only spaces. A message that starts with a slash is refused and keeps its words. A reply on its way disables Send, and Enter then does nothing. Once a message is taken the box empties, ready for the next.",
      render: &composer_demo/1
    }

  def example(_id), do: nil

  @attached [
    %{
      id: "example-attached-invoice",
      name: "march-invoice.pdf",
      kind: "PDF",
      size: "2.4 MB",
      state: "ready",
      href: "https://example.com/files/march-invoice.pdf"
    },
    %{
      id: "example-attached-photos",
      name: "north-wall-before-the-panel-upgrade-site-photos-batch-one.jpg",
      kind: "JPEG",
      size: "4.1 MB",
      state: "uploading",
      progress: 40
    },
    %{
      id: "example-attached-schedule",
      name: "panel-schedule.xlsx",
      kind: "Spreadsheet",
      size: "18 MB",
      state: "error",
      error: "Not uploaded. A file can be up to 10 MB."
    }
  ]

  @doc false
  def init do
    %{
      queues: ~w(Inbox Invoices Receipts Contracts Reports Drafts Archive),
      queue_note: "Archive stays last.",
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
      tabs_refreshed: 0,
      calendar_month: ~D[2027-03-01],
      calendar_selected: nil,
      due: "",
      due_month: nil,
      customer_id: "",
      customer_options: customer_options(""),
      files_expanded: ["docs"],
      files_selected: [],
      archive_loaded: false,
      regions_expanded: ["north-america"],
      regions_selected: [],
      grid_expanded: ["docs"],
      grid_selected: nil,
      grid_archive_loaded: false,
      grid_sort_by: "name",
      grid_sort_direction: "asc",
      feed_first: 17,
      feed_last: 24,
      feed_latest: 30,
      feed_loading: nil,
      feed_dismissed: [],
      mentions: [1, 2],
      chat: Enum.map(1..12, &chat_message/1),
      chat_next: 13,
      compose_form: to_form(%{"text" => ""}, as: :compose),
      composed: [],
      compose_waiting: false,
      attached: @attached,
      attached_next: 1,
      streamed_filled: true,
      streamed_sort_by: "name",
      streamed_sort_direction: "asc",
      streamed_selected: "R-001"
    }
  end

  @doc false
  # The streamed table's rows, sorted, as the catalogue streams them. Each
  # carries whether it is selected, so a change of selection changes the
  # items and the catalogue streams them again: a stream redraws only the
  # rows it is given.
  def streams(state) do
    rows =
      if state.streamed_filled do
        key = if state.streamed_sort_by == "score", do: & &1.score, else: & &1.name
        direction = if state.streamed_sort_direction == "desc", do: :desc, else: :asc

        Records.all()
        |> Enum.take(6)
        |> Enum.sort_by(&{key.(&1), &1.id}, direction)
        |> Enum.map(&Map.put(&1, :selected, &1.id == state.streamed_selected))
      else
        []
      end

    [example_stream_records: rows]
  end

  # Articles arrive four at a time.
  @feed_page 4

  @feed_people ["Ada Lovelace", "Alan Turing", "Grace Hopper", "Radia Perlman", "Edsger Dijkstra"]
  @feed_actions [
    "updated the March invoice",
    "commented on the release plan",
    "closed the billing question",
    "added a contact to Northwind",
    "uploaded the signed agreement",
    "moved the review to Thursday"
  ]

  @customers [
    {"Ada Lovelace", "1", "ada@example.com"},
    {"Alan Turing", "2", "alan@example.com"},
    {"Barbara Liskov", "3", "barbara@example.com"},
    {"Claude Shannon", "4", "claude@example.com"},
    {"Donald Knuth", "5", "donald@example.com"},
    {"Edsger Dijkstra", "6", "edsger@example.com"},
    {"Frances Allen", "7", "frances@example.com"},
    {"Grace Hopper", "8", "grace@example.com"},
    {"Hedy Lamarr", "9", "hedy@example.com"},
    {"Katherine Johnson", "10", "katherine@example.com"},
    {"Margaret Hamilton", "11", "margaret@example.com"},
    {"Radia Perlman", "12", "radia@example.com"}
  ]

  defp customer_options(query) do
    words = query |> String.trim() |> String.downcase()

    Enum.filter(@customers, fn {name, _id, email} ->
      String.contains?(String.downcase(name), words) or String.contains?(email, words)
    end)
  end

  defp customer_name(id) do
    Enum.find_value(@customers, fn {name, customer_id, _email} -> customer_id == id && name end)
  end

  @doc false
  def handle_event(
        "example:reorder",
        %{"id" => "example-queue-" <> id, "position" => position},
        state
      )
      when is_integer(position) do
    queue = Enum.find(state.queues, &(queue_slug(&1) == id))
    order = state.queues |> List.delete(queue) |> List.insert_at(position - 1, queue)

    cond do
      queue == nil ->
        state

      List.last(order) != "Archive" ->
        %{state | queue_note: "Archive stays last, so that move was refused."}

      true ->
        %{state | queues: order, queue_note: "Moved #{queue} to position #{position}."}
    end
  end

  def handle_event("example:add-queue", _params, state) do
    queue = "Queue #{length(state.queues) - 6}"
    %{state | queues: List.insert_at(state.queues, -2, queue), queue_note: "Added #{queue}."}
  end

  def handle_event("example:stream-sort", %{"key" => key}, state) when key in ~w(name score) do
    direction =
      if state.streamed_sort_by == key && state.streamed_sort_direction == "asc",
        do: "desc",
        else: "asc"

    %{state | streamed_sort_by: key, streamed_sort_direction: direction}
  end

  def handle_event("example:stream-select", %{"id" => id}, state),
    do: %{state | streamed_selected: id}

  def handle_event("example:stream-fill", %{"filled" => filled}, state),
    do: %{state | streamed_filled: filled == "true"}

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

  def handle_event("example:calendar-choose", %{"date" => date}, state),
    do: with_date(date, state, &%{&2 | calendar_selected: &1})

  def handle_event("example:calendar-month", %{"month" => month}, state),
    do: with_date(month, state, &%{&2 | calendar_month: &1})

  def handle_event("example:due-month", %{"month" => month}, state),
    do: with_date(month, state, &%{&2 | due_month: &1})

  def handle_event("example:due", %{"due" => due}, state),
    do: %{state | due: due, due_month: nil}

  def handle_event("example:customer-search", %{"query" => query}, state),
    do: %{state | customer_options: customer_options(query)}

  def handle_event("example:customer", %{"customer_id" => id}, state),
    do: %{state | customer_id: id}

  def handle_event("example:files-expand", %{"keys" => keys, "expanded" => expanded}, state),
    do: %{state | files_expanded: toggle_keys(state.files_expanded, keys, expanded)}

  def handle_event("example:files-select", %{"keys" => keys}, state),
    do: %{state | files_selected: keys}

  def handle_event("example:files-load", _params, state), do: %{state | archive_loaded: true}

  def handle_event("example:regions-expand", %{"keys" => keys, "expanded" => expanded}, state),
    do: %{state | regions_expanded: toggle_keys(state.regions_expanded, keys, expanded)}

  def handle_event("example:regions-select", %{"keys" => keys, "selected" => selected}, state),
    do: %{state | regions_selected: toggle_keys(state.regions_selected, keys, selected)}

  def handle_event("example:grid-expand", %{"keys" => keys, "expanded" => expanded}, state),
    do: %{state | grid_expanded: toggle_keys(state.grid_expanded, keys, expanded)}

  def handle_event("example:grid-select", %{"keys" => [key]}, state),
    do: %{state | grid_selected: key}

  def handle_event("example:grid-load", _params, state),
    do: %{state | grid_archive_loaded: true}

  def handle_event("example:grid-sort", %{"key" => key}, state) do
    direction =
      if state.grid_sort_by == key and state.grid_sort_direction == "asc",
        do: "desc",
        else: "asc"

    %{state | grid_sort_by: key, grid_sort_direction: direction}
  end

  def handle_event("example:feed-load", %{"direction" => direction}, state)
      when direction in ["before", "after"],
      do: %{state | feed_loading: direction}

  def handle_event("example:feed-arrive", _params, %{feed_loading: "before"} = state),
    do: %{state | feed_first: max(state.feed_first - @feed_page, 1), feed_loading: nil}

  def handle_event("example:feed-arrive", _params, %{feed_loading: "after"} = state),
    do: %{
      state
      | feed_last: min(state.feed_last + @feed_page, state.feed_latest),
        feed_loading: nil
    }

  def handle_event("example:feed-post", _params, state) do
    latest = state.feed_latest + 1
    last = if state.feed_last == state.feed_latest, do: latest, else: state.feed_last
    %{state | feed_latest: latest, feed_last: last}
  end

  def handle_event("example:feed-dismiss", %{"entry" => entry}, state),
    do: %{state | feed_dismissed: [String.to_integer(entry) | state.feed_dismissed]}

  def handle_event("example:mention-dismiss", %{"entry" => entry}, state),
    do: %{state | mentions: List.delete(state.mentions, String.to_integer(entry))}

  def handle_event("example:chat-receive", _params, state), do: chat_add(state, :start)
  def handle_event("example:chat-send", _params, state), do: chat_add(state, :end)

  def handle_event("example:compose-change", %{"compose" => params}, state),
    do: %{state | compose_form: to_form(params, as: :compose)}

  def handle_event("example:compose-send", %{"compose" => %{"text" => text} = params}, state) do
    cond do
      String.trim(text) == "" ->
        state

      String.starts_with?(text, "/") ->
        errors = [text: {"Commands are not available here. Write the message as words.", []}]
        %{state | compose_form: to_form(params, as: :compose, errors: errors)}

      true ->
        %{
          state
          | composed: state.composed ++ [text],
            compose_form: to_form(%{"text" => ""}, as: :compose)
        }
    end
  end

  def handle_event("example:compose-wait", _params, state),
    do: %{state | compose_waiting: !state.compose_waiting}

  def handle_event("example:attachment-remove", %{"id" => id}, state),
    do: %{state | attached: Enum.reject(state.attached, &(&1.id == id))}

  def handle_event("example:attachment-add", _params, state) do
    file = %{
      id: "example-attached-new-#{state.attached_next}",
      name: "scan-#{state.attached_next}.pdf",
      kind: "PDF",
      size: "1.2 MB",
      state: "uploading",
      progress: nil
    }

    %{state | attached: state.attached ++ [file], attached_next: state.attached_next + 1}
  end

  def handle_event("example:attachment-continue", _params, state),
    do: %{state | attached: Enum.map(state.attached, &continue_upload/1)}

  def handle_event(_event, _params, state), do: state

  defp with_date(iso, state, update) do
    case Date.from_iso8601(iso) do
      {:ok, date} -> update.(date, state)
      {:error, _reason} -> state
    end
  end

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
  # A catalogue whose examples module does not pass on streams/1 gives no
  # stream; the table then takes the same rows as a list.
  attr(:streams, :map, default: %{})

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
    <h3>Rows from a stream</h3>
    <Layouts.cluster>
      <Atoms.button
        id="example-stream-remove"
        variant="secondary"
        phx-click="example:stream-fill"
        phx-value-filled="false"
      >
        Remove every row
      </Atoms.button>
      <Atoms.button
        id="example-stream-restore"
        variant="secondary"
        phx-click="example:stream-fill"
        phx-value-filled="true"
      >
        Put the rows back
      </Atoms.button>
    </Layouts.cluster>
    <Organisms.data_table
      id="example-stream-table"
      density="compact"
      rows={@streams[:example_stream_records] || streams(@state)[:example_stream_records]}
      caption="Streamed records"
      sort_by={@state.streamed_sort_by}
      sort_direction={@state.streamed_sort_direction}
      sort_event="example:stream-sort"
      select_event="example:stream-select"
      selected_id={@state.streamed_selected}
      inspector_id="example-stream-details"
    >
      <:col :let={row} label="Name" sort_key="name" row_label>{row.name}</:col>
      <:col :let={row} label="Score" numeric sort_key="score">{row.score}</:col>
    </Organisms.data_table>
    <Organisms.inspector id="example-stream-details" title="Selected streamed record">
      <p>{@state.streamed_selected}</p>
    </Organisms.inspector>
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

  @example_today ~D[2027-03-18]

  defp calendar_demo(assigns) do
    assigns = assign(assigns, :today, @example_today)

    ~H"""
    <Layouts.stack>
      <Organisms.calendar
        id="example-calendar"
        month={@state.calendar_month}
        today={@today}
        selected={@state.calendar_selected}
        min={~D[2027-03-05]}
        max={~D[2027-06-20]}
        event="example:calendar-choose"
        navigate_event="example:calendar-month"
      />
      <p id="example-calendar-status" role="status">
        {if @state.calendar_selected,
          do: "Chosen: #{Date.to_iso8601(@state.calendar_selected)}.",
          else: "No day chosen yet."}
      </p>
    </Layouts.stack>
    """
  end

  defp date_picker_demo(assigns) do
    assigns = assign(assigns, :today, @example_today)

    ~H"""
    <.form for={%{}} id="example-due-form" phx-change="example:due">
      <Layouts.stack>
        <Organisms.date_picker
          id="example-due"
          name="due"
          value={@state.due}
          label="Due date"
          hint="Between 5 March and 20 June 2027."
          min="2027-03-05"
          max="2027-06-20"
          today={@today}
          month={@state.due_month}
          navigate_event="example:due-month"
        />
        <p id="example-due-status" role="status">
          {if @state.due == "", do: "No due date yet.", else: "Due: #{@state.due}."}
        </p>
      </Layouts.stack>
    </.form>
    """
  end

  defp combobox_demo(assigns) do
    assigns = assign(assigns, :customer, customer_name(assigns.state.customer_id))

    ~H"""
    <.form for={%{}} id="example-customer-form" phx-change="example:customer">
      <Layouts.stack>
        <Organisms.combobox
          id="example-customer"
          name="customer_id"
          value={@state.customer_id}
          selected_label={@customer}
          label="Customer"
          hint="Search by name or email."
          options={@state.customer_options}
          search_event="example:customer-search"
        />
        <p id="example-customer-chosen">
          {if @customer, do: "Customer: #{@customer}.", else: "No customer yet."}
        </p>
      </Layouts.stack>
    </.form>
    """
  end

  defp toggle_keys(keys, changed, "true"), do: Enum.uniq(keys ++ changed)
  defp toggle_keys(keys, changed, "false"), do: keys -- changed

  defp file_nodes(archive_loaded) do
    [
      %{
        key: "docs",
        label: "docs",
        children: [
          %{
            key: "guides",
            label: "guides",
            children: [
              %{key: "install", label: "install.md"},
              %{key: "usage", label: "usage.md"}
            ]
          },
          %{key: "readme", label: "README.md"}
        ]
      },
      %{
        key: "lib",
        label: "lib",
        children: [
          %{key: "armature", label: "armature.ex"},
          %{
            key: "components",
            label: "components",
            children: [
              %{key: "atoms", label: "atoms.ex"},
              %{key: "molecules", label: "molecules.ex"}
            ]
          }
        ]
      },
      %{key: "archive", label: "archive", children: archive_children(archive_loaded)},
      %{key: "scratch", label: "scratch", children: []},
      %{key: "mix", label: "mix.exs"}
    ]
  end

  defp archive_children(true),
    do: [%{key: "2025", label: "2025.md"}, %{key: "2026", label: "2026.md"}]

  defp archive_children(false), do: :not_loaded

  @regions [
    %{
      key: "north-america",
      label: "North America",
      children: [
        %{key: "canada", label: "Canada"},
        %{key: "mexico", label: "Mexico"},
        %{key: "united-states", label: "United States"}
      ]
    },
    %{
      key: "europe",
      label: "Europe",
      children: [
        %{key: "france", label: "France"},
        %{key: "germany", label: "Germany"},
        %{key: "spain", label: "Spain"}
      ]
    },
    %{
      key: "oceania",
      label: "Oceania",
      children: [
        %{key: "australia", label: "Australia"},
        %{key: "new-zealand", label: "New Zealand"}
      ]
    }
  ]

  # The labels of the selected nodes, in the tree's order.
  defp node_labels(nodes, keys) do
    nodes
    |> tree_flat()
    |> Enum.filter(&(&1.key in keys))
    |> Enum.map_join(", ", & &1.label)
  end

  defp tree_view_demo(assigns) do
    files = file_nodes(assigns.state.archive_loaded)

    assigns =
      assign(assigns,
        files: files,
        regions: @regions,
        file: node_labels(files, assigns.state.files_selected),
        chosen_regions: node_labels(@regions, assigns.state.regions_selected)
      )

    ~H"""
    <Layouts.stack>
      <Organisms.tree_view
        id="example-files"
        label="Files"
        nodes={@files}
        expanded={@state.files_expanded}
        selected={@state.files_selected}
        expand_event="example:files-expand"
        select_event="example:files-select"
      />
      <Layouts.cluster>
        <Atoms.button
          id="example-files-load"
          variant="secondary"
          phx-click="example:files-load"
          disabled={@state.archive_loaded}
        >
          Finish loading
        </Atoms.button>
      </Layouts.cluster>
      <p id="example-files-chosen">
        {if @file == "", do: "No file selected.", else: "Selected: #{@file}."}
      </p>
      <Organisms.tree_view
        id="example-regions"
        label="Regions"
        nodes={@regions}
        multiple
        expanded={@state.regions_expanded}
        selected={@state.regions_selected}
        expand_event="example:regions-expand"
        select_event="example:regions-select"
      />
      <p id="example-regions-chosen">
        {if @chosen_regions == "",
          do: "No regions selected.",
          else: "Selected: #{@chosen_regions}."}
      </p>
    </Layouts.stack>
    """
  end

  @file_sizes %{
    "install" => 4_200,
    "usage" => 9_800,
    "readme" => 2_100,
    "armature" => 1_400,
    "atoms" => 18_600,
    "molecules" => 31_200,
    "2025" => 6_300,
    "2026" => 5_100,
    "mix" => 1_900
  }

  defp grid_nodes(state) do
    state.grid_archive_loaded
    |> file_nodes()
    |> sort_nodes(state.grid_sort_by, state.grid_sort_direction)
  end

  # Sorts the rows within each parent; children stay under their parent.
  defp sort_nodes(nodes, by, direction) do
    nodes
    |> Enum.map(fn node ->
      case Map.get(node, :children) do
        children when is_list(children) -> %{node | children: sort_nodes(children, by, direction)}
        _ -> node
      end
    end)
    |> Enum.sort_by(&sort_value(&1, by), direction_sorter(direction))
  end

  defp sort_value(node, "size"), do: node_size(node)
  defp sort_value(node, _name), do: node.label

  defp direction_sorter("asc"), do: :asc
  defp direction_sorter("desc"), do: :desc

  # A folder's size is the size of what it holds that has loaded.
  defp node_size(%{children: children}) when is_list(children),
    do: children |> Enum.map(&node_size/1) |> Enum.sum()

  defp node_size(%{key: key}), do: Map.get(@file_sizes, key, 0)

  defp file_kind(%{children: _children}), do: "Folder"
  defp file_kind(_node), do: "File"

  defp tree_grid_demo(assigns) do
    nodes = grid_nodes(assigns.state)

    assigns =
      assign(assigns,
        nodes: nodes,
        file: node_labels(nodes, List.wrap(assigns.state.grid_selected))
      )

    ~H"""
    <Layouts.stack>
      <Organisms.tree_grid
        id="example-grid"
        caption="Project files"
        nodes={@nodes}
        expanded={@state.grid_expanded}
        selected={@state.grid_selected}
        expand_event="example:grid-expand"
        select_event="example:grid-select"
        sort_event="example:grid-sort"
        sort_by={@state.grid_sort_by}
        sort_direction={@state.grid_sort_direction}
      >
        <:col :let={node} label="Name" sort_key="name">{node.label}</:col>
        <:col :let={node} label="Kind">{file_kind(node)}</:col>
        <:col :let={node} label="Size" numeric sort_key="size">
          {node_size(node)} B
        </:col>
      </Organisms.tree_grid>
      <Layouts.cluster>
        <Atoms.button
          id="example-grid-load"
          variant="secondary"
          phx-click="example:grid-load"
          disabled={@state.grid_archive_loaded}
        >
          Finish loading
        </Atoms.button>
      </Layouts.cluster>
      <p id="example-grid-chosen">
        {if @file == "", do: "No file selected.", else: "Selected: #{@file}."}
      </p>
    </Layouts.stack>
    """
  end

  defp tree_flat(nodes),
    do: Enum.flat_map(nodes, &[&1 | tree_flat(child_list(Map.get(&1, :children)))])

  defp child_list(children) when is_list(children), do: children
  defp child_list(_children), do: []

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

  @chat_replies [
    "The March invoice is ready.",
    "Northwind asked for the panel quote again.",
    "Thursday works for the review.",
    "I added the signed agreement to the folder.",
    "Can you check the April totals?\nThe second page looks short."
  ]

  defp chat_message(number) do
    side = if rem(number, 3) == 0, do: :end, else: :start
    chat_message(number, side)
  end

  defp chat_message(number, side) do
    minute = number |> rem(60) |> Integer.to_string() |> String.pad_leading(2, "0")

    %{
      key: "message-#{number}",
      number: number,
      side: Atom.to_string(side),
      from: if(side == :end, do: "You", else: "Ada Lovelace"),
      time: "10:#{minute}",
      datetime: "2026-12-08T10:#{minute}:00Z",
      body:
        if(side == :end,
          do: "Noted, thanks (message #{number}).",
          else: Enum.at(@chat_replies, rem(number, length(@chat_replies)))
        )
    }
  end

  defp chat_add(state, side),
    do: %{
      state
      | chat: state.chat ++ [chat_message(state.chat_next, side)],
        chat_next: state.chat_next + 1
    }

  # An upload with no known amount learns it on the next step; a finished
  # upload becomes a ready file that opens.
  defp continue_upload(%{state: "uploading"} = file) do
    case (file.progress || 0) + 30 do
      done when done >= 100 ->
        file
        |> Map.merge(%{state: "ready", href: "https://example.com/files/" <> file.name})
        |> Map.delete(:progress)

      progress ->
        %{file | progress: progress}
    end
  end

  defp continue_upload(file), do: file

  attr(:state, :map, required: true)

  defp composer_demo(assigns) do
    ~H"""
    <Layouts.stack>
      <Layouts.stack :if={@state.composed != []} id="example-composed">
        <Molecules.message
          :for={{text, number} <- Enum.with_index(@state.composed, 1)}
          id={"example-composed-#{number}"}
          side="end"
          from="You"
          body={text}
        />
      </Layouts.stack>
      <.form
        for={@state.compose_form}
        id="example-compose-form"
        phx-change="example:compose-change"
        phx-submit="example:compose-send"
      >
        <Organisms.composer
          field={@state.compose_form[:text]}
          label="Message to Ada Lovelace"
          send_disabled={@state.compose_waiting}
          rows="3"
        />
      </.form>
      <Molecules.field
        id="example-compose-waiting"
        name="waiting"
        type="switch"
        label="A reply is on its way"
        checked={@state.compose_waiting}
        phx-click="example:compose-wait"
      />
    </Layouts.stack>
    """
  end

  attr(:state, :map, required: true)

  defp reorderable_list_demo(assigns) do
    ~H"""
    <Layouts.stack>
      <Organisms.reorderable_list
        id="example-queues"
        label="Queue order"
        reorder_event="example:reorder"
      >
        <:item
          :for={queue <- @state.queues}
          id={"example-queue-" <> queue_slug(queue)}
          label={queue}
        >
          {queue}
        </:item>
      </Organisms.reorderable_list>
      <p id="example-queue-note" role="status">{@state.queue_note}</p>
      <Layouts.cluster>
        <Atoms.button id="example-add-queue" variant="secondary" phx-click="example:add-queue">
          Add a queue
        </Atoms.button>
      </Layouts.cluster>
    </Layouts.stack>
    """
  end

  defp queue_slug(queue), do: queue |> String.downcase() |> String.replace(" ", "-")

  defp drop_zone_demo(assigns) do
    ~H"""
    <.form for={%{}} id="example-upload-form" phx-change="catalogue:upload-validate">
      <Layouts.stack>
        <Organisms.drop_zone
          id="example-drop-zone"
          upload={@uploads.catalogue_files}
          title="Drop files to attach"
          hint="PDF, image or text, up to 2 MB each and three files."
          errors={Enum.map(upload_errors(@uploads.catalogue_files), &upload_words/1)}
        />
        <Organisms.attachments
          id="example-uploads"
          label="Files to attach"
          remove_event="catalogue:upload-cancel"
        >
          <:file
            :for={entry <- @uploads.catalogue_files.entries}
            id={"example-upload-" <> entry.ref}
            name={entry.client_name}
            size={upload_size(entry.client_size)}
            state={upload_state(@uploads.catalogue_files, entry)}
            progress={entry.progress}
            error={
              @uploads.catalogue_files |> upload_errors(entry) |> Enum.map_join(" ", &upload_words/1)
            }
          />
        </Organisms.attachments>
      </Layouts.stack>
    </.form>
    """
  end

  defp upload_state(upload, entry) do
    cond do
      upload_errors(upload, entry) != [] -> "error"
      entry.done? -> "ready"
      true -> "uploading"
    end
  end

  defp upload_size(1), do: "1 byte"
  defp upload_size(bytes) when bytes < 1_000, do: "#{bytes} bytes"
  defp upload_size(bytes) when bytes < 1_000_000, do: "#{round(bytes / 1_000)} KB"
  defp upload_size(bytes), do: "#{Float.round(bytes / 1_000_000, 1)} MB"

  defp upload_words(:not_accepted), do: "Only a PDF, image or text file can be attached."
  defp upload_words(:too_large), do: "This file is larger than 2 MB."
  defp upload_words(:too_many_files), do: "Attach up to three files."
  defp upload_words(_error), do: "This file could not be attached."

  defp attachments_demo(assigns) do
    ~H"""
    <Layouts.stack>
      <Molecules.message
        id="example-attachments-message"
        side="start"
        from="Ada Lovelace"
        time="10:42"
        datetime="2027-03-04T10:42:00Z"
        body="Here are the signed agreement and the quote."
      >
        <:note>
          <Organisms.attachments id="example-message-files" label="Files from Ada Lovelace">
            <:file
              id="example-message-file-agreement"
              name="signed-agreement.pdf"
              kind="PDF"
              size="310 KB"
              href="https://example.com/files/signed-agreement.pdf"
            />
            <:file
              id="example-message-file-quote"
              name="panel-quote.pdf"
              kind="PDF"
              size="96 KB"
              href="https://example.com/files/panel-quote.pdf"
            />
          </Organisms.attachments>
        </:note>
      </Molecules.message>
      <Organisms.attachments
        id="example-attachments"
        label="Files to send"
        remove_event="example:attachment-remove"
      >
        <:file
          :for={file <- @state.attached}
          id={file.id}
          name={file.name}
          kind={file.kind}
          size={file.size}
          state={file.state}
          href={file[:href]}
          progress={file[:progress]}
          error={file[:error]}
        />
      </Organisms.attachments>
      <Layouts.cluster>
        <Atoms.button
          id="example-attachment-add"
          variant="secondary"
          phx-click="example:attachment-add"
        >
          Add a file
        </Atoms.button>
        <Atoms.button
          id="example-attachment-continue"
          variant="secondary"
          phx-click="example:attachment-continue"
        >
          Continue uploads
        </Atoms.button>
      </Layouts.cluster>
    </Layouts.stack>
    """
  end

  attr(:state, :map, required: true)

  defp conversation_demo(assigns) do
    ~H"""
    <Layouts.stack>
      <Organisms.conversation
        :let={message}
        id="example-conversation"
        label="Messages with Ada Lovelace"
        messages={@state.chat}
        row_id={&("example-conversation-" <> &1.key)}
      >
        <Molecules.message
          id={"example-" <> message.key}
          side={message.side}
          from={message.from}
          time={message.time}
          datetime={message.datetime}
          body={message.body}
        />
      </Organisms.conversation>
      <Layouts.cluster>
        <Atoms.button
          id="example-chat-receive"
          variant="secondary"
          phx-click="example:chat-receive"
        >
          Receive a reply
        </Atoms.button>
        <Atoms.button
          id="example-chat-send"
          phx-click={JS.push("example:chat-send") |> Organisms.show_newest("example-conversation")}
        >
          Send a message
        </Atoms.button>
      </Layouts.cluster>
      <Organisms.conversation
        :let={message}
        id="example-quiet"
        label="Quiet"
        messages={[]}
      >
        {message}
      </Organisms.conversation>
    </Layouts.stack>
    """
  end

  attr(:state, :map, required: true)

  defp feed_demo(assigns) do
    state = assigns.state

    assigns =
      assign(assigns,
        entries:
          feed_entries(Enum.to_list(state.feed_first..state.feed_last//1) -- state.feed_dismissed),
        mention_entries: feed_entries(state.mentions)
      )

    ~H"""
    <Layouts.stack>
      <Organisms.feed
        id="example-feed"
        label="Activity"
        articles={@entries}
        more_before={@state.feed_first > 1}
        more_after={@state.feed_last < @state.feed_latest}
        loading={@state.feed_loading}
        load_event="example:feed-load"
      >
        <:byline :let={entry}>Entry {entry.number}, {entry.person}</:byline>
        <:body :let={entry}>
          <p>{entry.person} {entry.action}.</p>
          <Atoms.button
            id={"example-feed-dismiss-#{entry.number}"}
            variant="secondary"
            phx-click="example:feed-dismiss"
            phx-value-entry={entry.number}
          >
            Dismiss
          </Atoms.button>
        </:body>
      </Organisms.feed>
      <Layouts.cluster>
        <Atoms.button
          id="example-feed-arrive"
          variant="secondary"
          phx-click="example:feed-arrive"
          disabled={is_nil(@state.feed_loading)}
        >
          Finish loading
        </Atoms.button>
        <Atoms.button id="example-feed-post" variant="secondary" phx-click="example:feed-post">
          Add an entry
        </Atoms.button>
      </Layouts.cluster>
      <Organisms.feed id="example-mentions" label="Mentions" articles={@mention_entries}>
        <:byline :let={entry}>Entry {entry.number}, {entry.person}</:byline>
        <:body :let={entry}>
          <p>{entry.person} {entry.action}.</p>
          <Atoms.button
            id={"example-mention-dismiss-#{entry.number}"}
            variant="secondary"
            phx-click="example:mention-dismiss"
            phx-value-entry={entry.number}
          >
            Dismiss
          </Atoms.button>
        </:body>
      </Organisms.feed>
    </Layouts.stack>
    """
  end

  defp feed_entries(numbers) do
    Enum.map(numbers, fn number ->
      %{
        key: "entry-#{number}",
        number: number,
        person: Enum.at(@feed_people, rem(number, length(@feed_people))),
        action: Enum.at(@feed_actions, rem(number, length(@feed_actions)))
      }
    end)
  end
end
