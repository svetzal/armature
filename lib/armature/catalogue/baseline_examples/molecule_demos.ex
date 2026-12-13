defmodule Armature.Catalogue.BaselineExamples.MoleculeDemos do
  @moduledoc false
  # Molecule demonstrations that introduce no state of their own.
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
      page_heading: %{render: &page_heading_demo/1},
      breadcrumb: %{
        description:
          "Each page above Invoice 42 is a link and a Tab stop; the current page is plain text. Narrow the window and the trail wraps between items, and the long warehouse name wraps within its item. The second trail is at the top page.",
        render: &breadcrumb_demo/1
      },
      notice: %{
        description:
          "Static guidance, polite results and error alerts. Each success, warning and error notice shows its tone icon and starts with its tone in words for screen readers; the last three have no title.",
        render: &notice_demo/1
      },
      empty_state: %{
        description:
          "An empty panel with an action, an empty inspector, and a panel whose empty state is one message with no title; activation updates a local count.",
        render: &empty_state_demo/1
      },
      list_row: %{
        description:
          "Four synthetic records as listbox options. Tab into the list, then use the arrow keys, Home and End; selection follows focus.",
        render: &list_row_demo/1
      },
      facts: %{render: &facts_demo/1},
      table_frame: %{
        description: "A native table assembled from headings and ordinary cells.",
        render: &simple_table/1
      },
      table_toolbar: %{description: RecordBrowser.description(), render: &table_toolbar_demo/1},
      pagination: %{description: RecordBrowser.description(), render: &pagination_demo/1},
      record_header: %{render: &record_header_demo/1},
      message: %{
        description:
          "Someone else's messages sit at the start and the reader's at the end; each names its speaker in words. A marker is a quiet centred line, and a time or a link in it stays on that line. The words keep their line breaks, a long link wraps, and a failed message says so in words as well as colour.",
        render: &message_demo/1
      }
    }
  end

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
end
