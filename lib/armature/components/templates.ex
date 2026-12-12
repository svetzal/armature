defmodule Armature.Components.Templates do
  @moduledoc """
  Baseline templates: whole-page and whole-workflow arrangements of organisms,
  molecules, layouts and atoms. The caller owns every piece of state.
  """
  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.Attributes
  alias Armature.Components.Layouts
  alias Armature.Components.Molecules
  alias Armature.Components.Organisms
  alias Phoenix.LiveView.JS

  @column_attributes Attributes.columns()
  @paging_attributes Attributes.paging()
  @toolbar_attributes Attributes.toolbar()
  @ordering_attributes Attributes.ordering()
  @inspector_attributes Attributes.inspector()

  @doc """
  An application shell with a skip link, side navigation, context bar and page heading.
  Supply globally unique `id` and `heading_id`. Item navigation and theme state
  belong to the consumer. `title`, `subtitle`, `nav_label`, `section_label` and
  `home_label` pass to `side_nav/1`, which renders a brand and caption only when given.
  The optional `mark` slot passes to `side_nav/1`'s `mark`, a decorative logo
  or symbol before the title.
  The rail narrows below 800px and stacks below 520px of the shell's own inline size.

  The skip link reads `skip_label` (default "Skip to main content"). It is an
  ordinary `href` fragment to the h1, which has
  `tabindex="-1"`, so it moves focus on pages without LiveView. Its
  `JS.focus/1` command is an enhancement for LiveView pages. `heading_rest`
  forwards LiveView focus commands to the h1 after patch navigation.
  """
  attr(:id, :string, required: true)
  attr(:title, :string, default: nil)
  attr(:subtitle, :string, default: nil)
  attr(:nav_label, :string, default: "Main")
  attr(:section_label, :string, default: nil)
  attr(:skip_label, :string, default: "Skip to main content")
  attr(:items, :list, required: true)
  attr(:context, :string, required: true)
  attr(:heading, :string, required: true)
  attr(:heading_id, :string, required: true)
  attr(:heading_rest, :map, default: %{})
  attr(:home_patch, :string, default: nil)
  attr(:home_label, :string, default: nil)
  attr(:eyebrow, :string, default: nil)
  attr(:rest, :global)
  slot(:mark)
  slot(:footnote)
  slot(:top_actions)
  slot(:heading_actions)
  slot(:inner_block, required: true)

  def app_shell(assigns) do
    ~H"""
    <div id={@id} class={["armature-app-shell"]} {@rest}>
      <Atoms.link
        href={"#" <> @heading_id}
        class={["armature-skip-link"]}
        phx-click={JS.focus(to: "#" <> @heading_id)}
      >{@skip_label}</Atoms.link>
      <div class={["armature-app-shell-grid"]}>
        <Organisms.side_nav
          id={@id <> "-rail"}
          title={@title}
          subtitle={@subtitle}
          label={@nav_label}
          section_label={@section_label}
          home_patch={@home_patch}
          home_label={@home_label}
          items={@items}
        >
          <:mark :if={@mark != []}>{render_slot(@mark)}</:mark>
          <:footnote :if={@footnote != []}>{render_slot(@footnote)}</:footnote>
        </Organisms.side_nav>
        <div class={["armature-app-shell-main"]}>
          <Organisms.top_bar context={@context}>
            <:actions>{render_slot(@top_actions)}</:actions>
          </Organisms.top_bar>
          <main aria-labelledby={@heading_id}>
            <Molecules.page_heading
              id={@heading_id}
              title={@heading}
              eyebrow={@eyebrow}
              {@heading_rest}
            >
              <:actions>{render_slot(@heading_actions)}</:actions>
            </Molecules.page_heading>
            <div class={["armature-app-shell-content"]}>{render_slot(@inner_block)}</div>
          </main>
        </div>
      </div>
    </div>
    """
  end

  @doc """
  A table-and-details template composing the complete data browsing workflow.

  The caller owns filtering, ordering, paging and persistent selection. `col`
  slots are forwarded unchanged to `data_table/1`, which defines their contract,
  and the paging attributes follow `pagination/1`, including its `label`,
  `previous_label`, `next_label`, `page_size_label` and `range_label`. `details` holds
  the selected record's content. Update
  `selection_label` on selection changes to announce them without moving focus.
  The skip link targets the inspector and reads `skip_label` (default "Skip to "
  followed by `inspector_title`); narrow layouts place the inspector below the table.
  `search_label`, `clear_label` and `count_label` pass to `table_toolbar/1`, and
  `sort_label` passes to `data_table/1`.

  When a search finds nothing (`rows` is empty and `query` is not), the table
  region shows an `empty_state/1` in place of the table. Its title reads
  `no_results_title` (default "No matching records"), its explanation is
  `no_results_label`, a function from the query to the text (default "No
  records match “query”."), and its one action reads `clear_label` and sends
  an empty `query` to `search_event`, as the toolbar's clear button does.
  It is a clear action for the toolbar's search, so the `ArmatureSearch`
  hook returns focus to the emptied search input. An empty collection with no search keeps
  the table's own empty words.

  `rows` is a list or a LiveView stream, as for `data_table/1`, which says
  how a stream sorts, selects and shows its empty state. `total` and the
  paging attributes come from the caller in either case, so the count and
  the pages do not depend on the rows the table holds.

      <.table_inspector id="trees" caption="Trees" rows={@streams.trees}
        page={@page} pages={@pages} first={@first} last={@last} total={@total}
        page_event="page" sort_event="sort" search_event="search"
        search_debounce={250} query={@query} select_event="select" selected_id={@selected_id}>
        <:col :let={tree} label="Name" row_label>{tree.name}</:col>
        <:details>{@description}</:details>
      </.table_inspector>
  """
  attr(:id, :string, required: true)
  attr(:rows, :any, required: true, doc: "a list, or a stream from `@streams`")
  attr(:caption, :string, required: true)
  attr(:search_event, :string, required: true)
  attr(:sort_event, :string, required: true)
  attr(:row_id, :any, default: nil)
  attr(:select_event, :string, required: true)
  attr(:selected_id, :any, default: nil)
  for {name, type, opts} <- @inspector_attributes, do: attr(name, type, opts)
  for {name, type, opts} <- @toolbar_attributes, do: attr(name, type, opts)
  for {name, type, opts} <- @ordering_attributes, do: attr(name, type, opts)
  for {name, type, opts} <- @paging_attributes, do: attr(name, type, opts)

  slot :col, required: true do
    for {name, type, opts} <- @column_attributes, do: attr(name, type, opts)
  end

  slot(:actions)
  slot(:details, required: true)

  def table_inspector(assigns) do
    ~H"""
    <.inspector_workflow
      id={@id}
      class="armature-table-inspector"
      selection_label={@selection_label}
      inspector_title={@inspector_title}
      skip_label={@skip_label}
    >
      <Molecules.table_toolbar
        id={@id <> "-toolbar"}
        search_event={@search_event}
        search_label={@search_label}
        search_debounce={@search_debounce}
        search_placeholder={@search_placeholder}
        search_maxlength={@search_maxlength}
        clear_label={@clear_label}
        count_label={@count_label}
        query={@query}
        total={@total}
      >
        <:actions>{render_slot(@actions)}</:actions>
      </Molecules.table_toolbar>
      <Organisms.data_table
        id={@id <> "-table"}
        rows={@rows}
        caption={@caption}
        density={@density}
        sort_by={@sort_by}
        sort_direction={@sort_direction}
        sort_event={@sort_event}
        sort_label={@sort_label}
        row_id={@row_id}
        select_event={@select_event}
        selected_id={@selected_id}
        inspector_id={@id <> "-inspector"}
      >
        <:col :let={row} :for={col <- @col} {Map.drop(col, [:__slot__, :inner_block])}>
          {render_slot(col, row)}
        </:col>
        <:empty :if={@query != ""}>
          <.no_results
            id={@id <> "-no-results"}
            search_id={@id <> "-toolbar-search"}
            query={@query}
            search_event={@search_event}
            title={@no_results_title}
            label={@no_results_label}
            clear_label={@clear_label}
          />
        </:empty>
      </Organisms.data_table>
      <Molecules.pagination
        id={@id <> "-pagination"}
        page={@page}
        pages={@pages}
        first={@first}
        last={@last}
        total={@total}
        page_event={@page_event}
        page_size={@page_size}
        page_sizes={@page_sizes}
        size_event={@size_event}
        label={@label}
        previous_label={@previous_label}
        next_label={@next_label}
        page_size_label={@page_size_label}
        range_label={@range_label}
      />
      <:details>{render_slot(@details)}</:details>
    </.inspector_workflow>
    """
  end

  @doc """
  A searchable list of records beside the details of the selected one.

  It is `table_inspector/1` for records that need no columns, sorting or
  paging. The caller owns `items`, `query` and selection, as there. The
  toolbar's search sends `%{"query" => query}` to `search_event` on change
  and an empty `query` when cleared. The items form a single-select
  `listbox` named by `list_label` that controls the inspector. Each item is
  an `option` whose `aria-selected` shows the selection; a click or Enter
  sends `%{"id" => id}` to `select_event`. The `item` slot is the option's
  label and accessible name; the optional `secondary` slot is a muted second
  line that describes it. Both receive the item.

  Register the `ArmatureList` hook from `armature-list.js` to make the list
  one tab stop with selection following focus: Up and Down move to the
  previous and next option and select it, Home and End go to the first and
  last, there is no wrap, and Space also selects. Tab enters the list on the
  selected option, or the first when none is selected. Without the hook every
  option is a Tab stop and Enter selects it. `item_id` is a function from an
  item to its unique, DOM-safe identifier (default: its `:id`); match
  `selected_id` to its return type. Selected rows use the same surface and
  marker bar as selected `data_table/1` rows.

  The skip link, selection announcement and narrow-layout stacking follow
  `table_inspector/1`, with the same `selection_label`, `inspector_title` and
  `skip_label`. So does the no-results empty state: `no_results_title`,
  `no_results_label` and a clear action reading `clear_label`, after which
  focus returns to the search input. With no query and no items the list
  shows `empty_label` (default "No records to display.").
  """
  attr(:id, :string, required: true)
  attr(:items, :list, required: true)
  attr(:list_label, :string, required: true)
  attr(:search_event, :string, required: true)
  attr(:select_event, :string, required: true)
  attr(:item_id, :any, default: nil)
  attr(:selected_id, :any, default: nil)
  attr(:empty_label, :string, default: "No records to display.")
  for {name, type, opts} <- @inspector_attributes, do: attr(name, type, opts)
  for {name, type, opts} <- @toolbar_attributes, do: attr(name, type, opts)
  slot(:item, required: true)
  slot(:secondary)
  slot(:actions)
  slot(:details, required: true)

  def list_inspector(assigns) do
    assigns = assign(assigns, :item_id, item_identity(assigns))

    ~H"""
    <.inspector_workflow
      id={@id}
      class="armature-list-inspector"
      selection_label={@selection_label}
      inspector_title={@inspector_title}
      skip_label={@skip_label}
    >
      <Molecules.table_toolbar
        id={@id <> "-toolbar"}
        search_event={@search_event}
        search_label={@search_label}
        search_debounce={@search_debounce}
        search_placeholder={@search_placeholder}
        search_maxlength={@search_maxlength}
        clear_label={@clear_label}
        count_label={@count_label}
        query={@query}
        total={length(@items)}
      >
        <:actions>{render_slot(@actions)}</:actions>
      </Molecules.table_toolbar>
      <div id={@id <> "-list"} class={["armature-list-scroll"]}>
        <ul
          :if={@items != []}
          id={@id <> "-items"}
          class={["armature-list"]}
          role="listbox"
          aria-label={@list_label}
          aria-controls={@id <> "-inspector"}
          phx-hook="ArmatureList"
        >
          <Molecules.list_row
            :for={item <- @items}
            id={"#{@id}-item-#{@item_id.(item)}"}
            value={@item_id.(item)}
            select_event={@select_event}
            selected={@selected_id == @item_id.(item)}
          >
            {render_slot(@item, item)}
            <:secondary :if={@secondary != []}>{render_slot(@secondary, item)}</:secondary>
          </Molecules.list_row>
        </ul>
        <.no_results
          :if={@items == [] && @query != ""}
          id={@id <> "-no-results"}
          search_id={@id <> "-toolbar-search"}
          query={@query}
          search_event={@search_event}
          title={@no_results_title}
          label={@no_results_label}
          clear_label={@clear_label}
        />
        <p :if={@items == [] && @query == ""} id={@id <> "-empty"} class={["armature-list-empty"]}>
          {@empty_label}
        </p>
      </div>
      <:details>{render_slot(@details)}</:details>
    </.inspector_workflow>
    """
  end

  attr(:id, :string, required: true)
  attr(:class, :string, required: true)
  attr(:selection_label, :string, required: true)
  attr(:inspector_title, :string, required: true)
  attr(:skip_label, :string, required: true)
  slot(:inner_block, required: true)
  slot(:details, required: true)

  # The frame the inspector templates share: a skip link to the inspector, a
  # polite selection status, and the browsing region beside the inspector.
  defp inspector_workflow(assigns) do
    assigns =
      assign(assigns, :skip_label, assigns.skip_label || "Skip to " <> assigns.inspector_title)

    ~H"""
    <div id={@id} class={["armature-inspector-workflow", @class]}>
      <Atoms.link href={"##{@id}-inspector"} class={["armature-skip-link"]}>
        {@skip_label}
      </Atoms.link>
      <p
        id={@id <> "-selection"}
        class={["armature-sr-only"]}
        role="status"
        aria-live="polite"
        aria-atomic="true"
      >
        {@selection_label}
      </p>
      <Layouts.split>
        {render_slot(@inner_block)}
        <:secondary>
          <Organisms.inspector id={@id <> "-inspector"} title={@inspector_title}>
            {render_slot(@details)}
          </Organisms.inspector>
        </:secondary>
      </Layouts.split>
    </div>
    """
  end

  attr(:id, :string, required: true)
  attr(:search_id, :string, required: true)
  attr(:query, :string, required: true)
  attr(:search_event, :string, required: true)
  attr(:title, :string, required: true)
  attr(:label, :any, required: true)
  attr(:clear_label, :string, required: true)

  # What the inspector templates show when a search finds nothing. Its action
  # clears the query as the toolbar's clear button does; that button leaves in
  # the same render and returns focus to the search input.
  defp no_results(assigns) do
    assigns = assign(assigns, :label, assigns.label || (&default_no_results_label/1))

    ~H"""
    <Molecules.empty_state id={@id} title={@title}>
      {@label.(@query)}
      <:actions>
        <Atoms.button
          id={@id <> "-clear"}
          variant="secondary"
          phx-click={@search_event}
          phx-value-query=""
          data-clears={@search_id}
        >{@clear_label}</Atoms.button>
      </:actions>
    </Molecules.empty_state>
    """
  end

  defp item_identity(%{item_id: item_id}) when is_function(item_id, 1), do: item_id

  defp item_identity(assigns) do
    if Enum.all?(assigns.items, &(is_map(&1) and Map.has_key?(&1, :id))) do
      & &1.id
    else
      raise ArgumentError,
            "list_inspector needs an item identifier: pass item_id, or give every item an :id"
    end
  end

  defp default_no_results_label(query), do: "No records match “#{query}”."
end
