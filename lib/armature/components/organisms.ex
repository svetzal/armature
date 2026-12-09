defmodule Armature.Components.Organisms do
  @moduledoc """
  Baseline organisms: complete regions such as navigation, panels, tables and
  inspectors, composed from atoms, layouts and molecules.
  """
  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.Attributes
  alias Armature.Components.Layouts
  alias Armature.Components.Molecules
  alias Phoenix.LiveView.JS
  alias Phoenix.LiveView.LiveStream

  @column_attributes Attributes.columns()
  @ordering_attributes Attributes.ordering()

  @doc """
  A named navigation landmark with an optional brand, section links and footnote.

  Each item has `:label` and one of `:href`, `:patch` or `:navigate`, with optional
  `:id` and `:current`. `label` names the navigation landmark; it defaults to
  "Main", so give a second rail on the same page its own name. `title` and
  `subtitle` form the brand, and `section_label` adds a caption above the links.
  Each renders only when given. Optional `home_patch` links the wordmark to an
  index; `home_label` is that link's accessible name (default: the title
  followed by " home"). The optional `mark` slot puts a logo or symbol, such as an `<img>` or
  an inline SVG, on the same row before the title and inside its link. It
  renders only with a title, which names the brand, so the mark is hidden from
  assistive technology. Its height is `--armature-brand-mark-size` and its width
  follows the image's aspect ratio. The caller owns the current page. The rail
  becomes a wrapping row on small screens; its subtitle, caption and footnote
  then hide.
  """
  attr(:id, :string, required: true)
  attr(:title, :string, default: nil)
  attr(:subtitle, :string, default: nil)
  attr(:label, :string, default: "Main")
  attr(:section_label, :string, default: nil)
  attr(:home_patch, :string, default: nil)
  attr(:home_label, :string, default: nil)
  attr(:items, :list, required: true)
  slot(:mark)
  slot(:footnote)

  def side_nav(assigns) do
    assigns =
      assign(
        assigns,
        :home_label,
        assigns.home_label || (assigns.title && assigns.title <> " home")
      )

    ~H"""
    <div id={@id} class={["armature-side-nav"]}>
      <div :if={@title || @subtitle} class={["armature-side-nav-brand"]}>
        <Atoms.link :if={@title && @home_patch} patch={@home_patch} aria-label={@home_label}>
          <.brand_mark mark={@mark} />{@title}
        </Atoms.link>
        <span :if={@title && !@home_patch}><.brand_mark mark={@mark} />{@title}</span>
        <small :if={@subtitle}>{@subtitle}</small>
      </div>
      <Atoms.eyebrow :if={@section_label}>{@section_label}</Atoms.eyebrow>
      <nav aria-label={@label}>
        <.nav_links items={@items} />
      </nav>
      <div :if={@footnote != []} class={["armature-side-nav-footnote"]}>{render_slot(@footnote)}</div>
    </div>
    """
  end

  attr(:mark, :list, required: true)

  defp brand_mark(assigns) do
    ~H"""
    <span :if={@mark != []} class={["armature-side-nav-mark"]} aria-hidden="true">{render_slot(@mark)}</span>
    """
  end

  @doc "A context band with an optional actions slot. The context is a visible brand path."
  attr(:context, :string, required: true)
  slot(:actions)

  def top_bar(assigns) do
    ~H"""
    <header class={["armature-top-bar"]} aria-label={@context}>
      <Layouts.cluster>
        <span>{@context}</span><div>{render_slot(@actions)}</div>
      </Layouts.cluster>
    </header>
    """
  end

  @doc """
  Grouped navigation links with a labelled native select on narrow screens.

  Groups contain `:label` and `:items`; items follow `side_nav/1`'s contract.
  The picker submits `destination` to the caller's `event` when the person
  presses its Go button, or Enter in the select. Changing the select does not
  navigate by itself, so arrowing through a closed select is safe. Validate
  that destination against the supplied items before navigating. The caller
  owns selection and navigation; the component retains no state.
  `prompt` is the select's empty option (default "Choose a destination"),
  `hint` describes it (default "Choose a page, then Go.") and `go_label` is
  the button's text (default "Go").
  """
  attr(:id, :string, required: true)
  attr(:label, :string, required: true)
  attr(:groups, :list, required: true)
  attr(:event, :string, required: true)
  attr(:prompt, :string, default: "Choose a destination")
  attr(:hint, :string, default: "Choose a page, then Go.")
  attr(:go_label, :string, default: "Go")

  slot(:inner_block)

  def grouped_nav(assigns) do
    assigns =
      assign(assigns,
        picker_options: picker_options(assigns.groups),
        current_destination: current_destination(assigns.groups)
      )

    ~H"""
    <div id={@id} class={["armature-grouped-nav"]}>
      <nav aria-label={@label} class={["armature-grouped-nav-links"]}>
        <section :for={group <- @groups} data-level={Map.get(group, :level)}>
          <Atoms.eyebrow>{group.label}</Atoms.eyebrow>
          <.nav_links items={group.items} />
        </section>
      </nav>
      <form
        id={@id <> "-form"}
        class={["armature-grouped-nav-picker"]}
        phx-submit={@event}
      >
        <Atoms.label for={@id <> "-choice"}>{@label}</Atoms.label>
        <div class={["armature-grouped-nav-choice"]}>
          <Atoms.select
            id={@id <> "-choice"}
            name="destination"
            prompt={@prompt}
            value={@current_destination}
            options={@picker_options}
            aria-describedby={@id <> "-hint"}
            phx-keydown={JS.dispatch("submit", to: "#" <> @id <> "-form")}
            phx-key="Enter"
          />
          <Atoms.button id={@id <> "-go"} type="submit" variant="secondary">{@go_label}</Atoms.button>
        </div>
        <p id={@id <> "-hint"}>{@hint}</p>
      </form>
      {render_slot(@inner_block)}
    </div>
    """
  end

  @doc """
  A button that opens a short menu of actions, following the ARIA menu
  button pattern.

  Give it `label` or `text`, not both. With `label`, the trigger is an
  `Armature.Components.Molecules.icon_button/1` showing `icon` (default
  `"ellipsis"`), and `label` names the trigger and the menu, such as
  "Actions for Example 001". With `text`, the trigger shows those words and a
  chevron, and the words alone name the trigger and the menu, so the
  accessible name matches the visible label (WCAG 2.5.3). Each `item` slot is one action: its content is the action's
  words, `event` is its `phx-click` (an event name or a `JS` command) and
  `value` a map sent as `phx-value-*` attributes. `disabled` keeps the item
  focusable with `aria-disabled="true"` and sends nothing. `tone="error"`
  marks a destructive action. Consecutive items with the same `group` form a
  group, named by that text, and a separator divides one group from the next.

  The menu is a native popover, so a click outside or Escape closes it and
  focus returns to the trigger even without JavaScript. Register the
  `ArmatureMenu` hook from `armature-menu.js` for the keyboard model: Enter,
  Space or Down on the trigger opens the menu on the first item and Up on the
  last; Down and Up move and wrap; Home and End go to the first and last item;
  a character moves to the next item that starts with it; Enter or Space
  activates and closes; Escape closes and returns focus to the trigger; Tab
  closes and moves on. The menu holds no application state.
  """
  attr(:id, :string, required: true)
  attr(:label, :string, default: nil)
  attr(:text, :string, default: nil)
  attr(:icon, :string, default: "ellipsis", values: Armature.Icons.names())
  attr(:rest, :global)

  slot :item, required: true do
    attr(:id, :string)
    attr(:event, :any)
    attr(:value, :map)
    attr(:disabled, :boolean)
    attr(:tone, :string, values: ~w(neutral error))
    attr(:group, :string)
  end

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

  @doc """
  A tab list with one panel per tab; the caller owns which tab is selected.

  Each `tab` slot has a `key` and a `label`. Keys must be unique and DOM-safe.
  The slot's content is the tab's panel, rendered only while the tab is
  selected, so a panel that needs work on the server costs nothing until a
  person chooses it. `selected` is the selected tab's key; a key that matches
  no tab raises `ArgumentError`. A click, Enter or Space on a tab sends
  `event` with the tab's key as `tab`. `label` names the tab list.
  `orientation="vertical"` stands the tab list at the panel's inline start.

  The `ArmatureTabs` hook from `armature-tabs.js` adds the keyboard model of
  the APG tabs pattern with manual activation: the tab list is one Tab stop,
  on the selected tab; Left and Right (Up and Down when vertical) move focus
  and wrap; Home and End go to the first and last tab; Tab moves into the
  panel. Moving focus does not select. Without the hook, Tab reaches the
  selected tab and a click selects.
  """
  attr(:id, :string, required: true)
  attr(:label, :string, required: true)
  attr(:selected, :string, required: true)
  attr(:event, :string, required: true)
  attr(:orientation, :string, default: "horizontal", values: ~w(horizontal vertical))
  attr(:rest, :global)

  slot :tab, required: true do
    attr(:key, :string, required: true)
    attr(:label, :string, required: true)
  end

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

  @month_names ~w(January February March April May June July August September October November December)
  @weekday_names ~w(Monday Tuesday Wednesday Thursday Friday Saturday Sunday)
  @weekday_abbreviations ~w(Mo Tu We Th Fr Sa Su)

  @doc """
  A month grid for choosing a day, following the grid of the APG Date Picker
  Dialog.

  The application owns the month shown and the selected day. `month` is any
  date in the month to show; `selected` is the chosen date or nil; `today`
  marks the current date, which the application passes in so the grid never
  reads the clock. Days before `min` or after `max` are disabled: they are
  focusable and cannot be chosen. The grid never shows a month with no day
  between `min` and `max`: a `month` outside them shows the month of the
  nearer bound, and the previous-month button is disabled in the month of
  `min`, the next-month button in the month of `max`. A disabled month
  button stays focusable and does nothing. `week_start` is the ISO day the week starts
  on, 7 (Sunday) by default.

  Choosing an enabled day sends `event` with `%{"id" => id, "date" => iso}`;
  without `event` the days carry no action, as in `date_picker/1`. The
  previous-month and next-month buttons send `navigate_event` with
  `%{"id" => id, "month" => iso}`, the first of the month to show; handle it
  by setting `month`.

  Register the `ArmatureCalendar` hook from `armature-calendar.js` for the
  grid's keys: the arrows move by day and week, Home and End to the ends of
  the week, Page Up and Page Down by month and with Shift by year. When focus
  moves to a day in another month, the hook sends `navigate_event` and
  focuses the day once that month renders. Page Up and Page Down stop at the
  month of `min` or `max`, on that bound's day; the arrows, Home and End do
  nothing where they would leave for a month outside the bounds. Without the hook the grid is one
  Tab stop on the selected day, today or the first enabled day, and the
  month buttons work.

  `month_names` (January to December), `weekday_names` and
  `weekday_abbreviations` (Monday to Sunday, whatever the week start),
  `previous_label` and `next_label` set the words.
  """
  attr(:id, :string, required: true)
  attr(:month, Date, required: true)
  attr(:today, Date, required: true)
  attr(:selected, Date, default: nil)
  attr(:min, Date, default: nil)
  attr(:max, Date, default: nil)
  attr(:week_start, :integer, default: 7, values: 1..7)
  attr(:event, :string, default: nil)
  attr(:navigate_event, :string, required: true)
  attr(:month_names, :list, default: @month_names)
  attr(:weekday_names, :list, default: @weekday_names)
  attr(:weekday_abbreviations, :list, default: @weekday_abbreviations)
  attr(:previous_label, :string, default: "Previous month")
  attr(:next_label, :string, default: "Next month")
  attr(:rest, :global)

  def calendar(assigns) do
    month = Armature.Calendar.bound_month(assigns.month, assigns.min, assigns.max)

    assigns =
      assign(assigns,
        month: month,
        first_month: Armature.Calendar.boundary_month?(month, assigns.min, :min),
        last_month: Armature.Calendar.boundary_month?(month, assigns.max, :max),
        weeks: Armature.Calendar.weeks(month, assigns.week_start),
        columns: Armature.Calendar.weekday_order(assigns.week_start),
        tab_stop:
          Armature.Calendar.tab_stop(
            month,
            assigns.selected,
            assigns.today,
            assigns.min,
            assigns.max
          ),
        heading: "#{Enum.at(assigns.month_names, month.month - 1)} #{month.year}"
      )

    ~H"""
    <div
      id={@id}
      class={["armature-calendar"]}
      phx-hook="ArmatureCalendar"
      data-navigate-event={@navigate_event}
      data-week-start={@week_start}
      data-month={Date.to_iso8601(@month)}
      data-min={@min && Date.to_iso8601(@min)}
      data-max={@max && Date.to_iso8601(@max)}
      {@rest}
    >
      <div class={["armature-calendar-header"]}>
        <Molecules.icon_button
          id={@id <> "-previous"}
          icon="chevron-left"
          label={@previous_label}
          phx-click={!@first_month && @navigate_event}
          phx-value-id={!@first_month && @id}
          phx-value-month={
            !@first_month && Date.to_iso8601(Armature.Calendar.shift_month(@month, -1))
          }
          aria-disabled={@first_month && "true"}
        />
        <h2 id={@id <> "-heading"} class={["armature-calendar-heading"]} aria-live="polite">
          {@heading}
        </h2>
        <Molecules.icon_button
          id={@id <> "-next"}
          icon="chevron-right"
          label={@next_label}
          phx-click={!@last_month && @navigate_event}
          phx-value-id={!@last_month && @id}
          phx-value-month={!@last_month && Date.to_iso8601(Armature.Calendar.shift_month(@month, 1))}
          aria-disabled={@last_month && "true"}
        />
      </div>
      <table
        id={@id <> "-grid"}
        role="grid"
        aria-labelledby={@id <> "-heading"}
        class={["armature-calendar-grid"]}
      >
        <thead>
          <tr>
            <th
              :for={day <- @columns}
              scope="col"
              abbr={Enum.at(@weekday_names, day - 1)}
              class={["armature-calendar-weekday"]}
            >
              {Enum.at(@weekday_abbreviations, day - 1)}
            </th>
          </tr>
        </thead>
        <tbody>
          <tr :for={week <- @weeks}>
            <%= for date <- week do %>
              <% enabled = Armature.Calendar.in_range?(date, @min, @max) %>
              <Atoms.calendar_day
                date={date}
                outside={date.month != @month.month}
                selected={date == @selected}
                today={date == @today}
                disabled={!enabled}
                tab_stop={date == @tab_stop}
                phx-click={enabled && @event}
                phx-value-id={enabled && @event && @id}
                phx-value-date={enabled && @event && Date.to_iso8601(date)}
              />
            <% end %>
          </tr>
        </tbody>
      </table>
    </div>
    """
  end

  @doc """
  A field for choosing one option, such as a related record, from options the
  application filters as a person types: the APG Combobox with a listbox
  popup and list autocomplete with manual selection.

  Use `field={@form[:name]}` or supply `id`, `name` and `value`. `value` is the
  chosen option's value and `selected_label` its words, which the input shows;
  the form submits `value` under `name` from a hidden input, never the typed
  words. `options` are the options for the current words, as `{label, value}`
  or `{label, value, detail}`, where `detail` is a muted second line, such as
  an email under a name.

  Register the `ArmatureCombobox` hook. As the words change it sends
  `search_event` with `%{"id" => id, "query" => words}`; handle it by setting
  `options`. Down and Up open the popup and move through the options; Enter
  or a click chooses one, which sets the hidden input and sends its input and
  change events, so handle the form's `phx-change` by setting `value` and
  `selected_label`. Tab never chooses. Escape closes the popup, and on a
  closed popup empties the input and clears the choice. Leaving the field
  puts back the chosen option's words, and an emptied input clears the
  choice. A polite status announces the number of options.

  `no_matches_text` ("No matches"), `clear_label` ("Clear") and
  `results_text`, a function of the count ("1 result", "3 results"), are the
  default words.
  """
  attr(:field, Phoenix.HTML.FormField, default: nil)
  attr(:id, :string, default: nil)
  attr(:name, :string, default: nil)
  attr(:value, :any, default: nil)
  attr(:selected_label, :string, default: nil)
  attr(:label, :string, required: true)
  attr(:hint, :string, default: nil)
  attr(:errors, :list, default: [])
  attr(:translate_error, :any, default: nil)
  attr(:options, :list, required: true)
  attr(:search_event, :string, required: true)
  attr(:no_matches_text, :string, default: "No matches")
  attr(:clear_label, :string, default: "Clear")
  attr(:results_text, :any, default: nil)
  attr(:rest, :global, include: ~w(disabled form readonly required placeholder))

  def combobox(assigns) do
    field = assigns.field
    id = assigns.id || (field && field.id)
    value = if is_nil(assigns.value) && field, do: field.value, else: assigns.value
    count = length(assigns.options)

    assigns =
      assign(assigns,
        id: id,
        name: assigns.name || (field && field.name),
        value: value,
        field_errors: combobox_errors(assigns),
        chosen?: value not in [nil, ""],
        options: Enum.with_index(assigns.options, &combobox_option/2),
        results: combobox_results(count, assigns)
      )

    ~H"""
    <div
      id={@id <> "-combobox"}
      class={["armature-combobox"]}
      phx-hook="ArmatureCombobox"
      data-search-event={@search_event}
      data-selected-label={@selected_label}
      data-results={@results}
    >
      <Molecules.field
        id={@id}
        value={@selected_label}
        label={@label}
        hint={@hint}
        errors={@field_errors}
        role="combobox"
        aria-autocomplete="list"
        aria-expanded="false"
        aria-controls={@id <> "-listbox"}
        autocomplete="off"
        phx-mounted={JS.ignore_attributes(["aria-expanded", "aria-activedescendant"])}
        {@rest}
      >
        <:trailing>
          <Molecules.icon_button
            id={@id <> "-clear"}
            icon="x"
            label={@clear_label}
            tabindex="-1"
            hidden={!@chosen? && @selected_label in [nil, ""]}
            phx-mounted={JS.ignore_attributes(["hidden"])}
          />
          <input type="hidden" id={@id <> "-value"} name={@name} value={@value || ""} />
          <div
            id={@id <> "-popup"}
            class={["armature-combobox-popup"]}
            popover="manual"
            phx-mounted={JS.ignore_attributes(["style"])}
          >
            <ul id={@id <> "-listbox"} role="listbox" aria-label={@label}>
              <li
                :for={option <- @options}
                id={"#{@id}-option-#{option.index}"}
                role="option"
                aria-selected="false"
                aria-describedby={option.detail && "#{@id}-option-#{option.index}-detail"}
                data-value={option.value}
                data-label={option.label}
              >
                <span>{option.label}</span>
                <span
                  :if={option.detail}
                  id={"#{@id}-option-#{option.index}-detail"}
                  class={["armature-combobox-detail"]}
                >
                  {option.detail}
                </span>
              </li>
            </ul>
            <p :if={@options == []} class={["armature-combobox-empty"]}>{@no_matches_text}</p>
          </div>
        </:trailing>
      </Molecules.field>
      <div id={@id <> "-status"} role="status" class={["armature-sr-only"]} phx-update="ignore"></div>
    </div>
    """
  end

  defp combobox_results(0, assigns), do: assigns.no_matches_text
  defp combobox_results(1, %{results_text: nil}), do: "1 result"
  defp combobox_results(count, %{results_text: nil}), do: "#{count} results"
  defp combobox_results(count, assigns), do: assigns.results_text.(count)

  defp combobox_option({label, value}, index), do: combobox_option({label, value, nil}, index)

  defp combobox_option({label, value, detail}, index),
    do: %{label: label, value: value, detail: detail, index: index}

  defp combobox_errors(%{field: %Phoenix.HTML.FormField{} = field} = assigns),
    do: Molecules.field_errors(field, assigns.translate_error)

  defp combobox_errors(assigns), do: assigns.errors

  @doc """
  A tree of nodes that a person moves through and selects from: the APG Tree
  View, vertical, single-select or, with `multiple`, multi-select.

  `nodes` are maps with a `key`, a unique string, and a `label`, the node's
  words. A parent has `children`, a list of nodes, or `:not_loaded` while the
  application has not yet loaded them; an end node has no `children`. The
  application owns `expanded` and `selected`, each a list of keys, and sends
  them back on each render; a redraw keeps focus on its node.

  Register the `ArmatureTree` hook. It sends `expand_event` with
  `%{"keys" => keys, "expanded" => "true" | "false"}` when a person expands
  or collapses parents, and `select_event` with
  `%{"keys" => keys, "selected" => "true" | "false"}`. In a single-select
  tree `select_event` names one key with `"selected" => "true"`: make it the
  selection. In a multi-select tree, add the keys to the selection or remove
  them. Expanding a parent whose children are `:not_loaded` shows it busy
  until the application sets its `children`.

  `loading_text` ("Loading"), `empty_text` ("Empty") and `no_items_text`
  ("No items") are the default words. A tree with no nodes shows
  `no_items_text` in place of the tree.
  """
  attr(:id, :string, required: true)
  attr(:label, :string, required: true)
  attr(:nodes, :list, required: true)
  attr(:expanded, :list, default: [])
  attr(:selected, :list, default: [])
  attr(:multiple, :boolean, default: false)
  attr(:expand_event, :string, required: true)
  attr(:select_event, :string, required: true)
  attr(:loading_text, :string, default: "Loading")
  attr(:empty_text, :string, default: "Empty")
  attr(:no_items_text, :string, default: "No items")
  attr(:rest, :global)

  def tree_view(assigns) do
    state = %{
      expanded: MapSet.new(assigns.expanded, &to_string/1),
      selected: MapSet.new(assigns.selected, &to_string/1)
    }

    nodes = tree_nodes(assigns.nodes, 1, state)
    assigns = assign(assigns, nodes: nodes, tab_stop: tree_tab_stop(nodes))

    ~H"""
    <ul
      :if={@nodes != []}
      id={@id}
      class={["armature-tree"]}
      role="tree"
      aria-label={@label}
      aria-multiselectable={@multiple && "true"}
      phx-hook="ArmatureTree"
      data-expand-event={@expand_event}
      data-select-event={@select_event}
      {@rest}
    >
      <.tree_item
        :for={node <- @nodes}
        node={node}
        tree_id={@id}
        tab_stop={@tab_stop}
        loading_text={@loading_text}
        empty_text={@empty_text}
      />
    </ul>
    <p :if={@nodes == []} id={@id} class={["armature-tree-none"]} {@rest}>{@no_items_text}</p>
    """
  end

  attr(:node, :map, required: true)
  attr(:tree_id, :string, required: true)
  attr(:tab_stop, :string, required: true)
  attr(:loading_text, :string, required: true)
  attr(:empty_text, :string, required: true)

  defp tree_item(assigns) do
    assigns = assign(assigns, :node_id, "#{assigns.tree_id}-node-#{assigns.node.key}")

    ~H"""
    <li
      id={@node_id}
      role="treeitem"
      aria-labelledby={@node_id <> "-words"}
      aria-describedby={tree_description(@node, @node_id)}
      aria-level={@node.level}
      aria-posinset={@node.position}
      aria-setsize={@node.size}
      aria-selected={to_string(@node.selected?)}
      aria-expanded={@node.parent? && to_string(@node.expanded?)}
      aria-busy={@node.busy? && "true"}
      tabindex={if @node.key == @tab_stop, do: "0", else: "-1"}
      data-key={@node.key}
      phx-mounted={JS.ignore_attributes(["tabindex"])}
    >
      <div class={["armature-tree-row"]}>
        <.tree_indent levels={@node.level - 1} />
        <span class={["armature-tree-toggle"]} aria-hidden="true">
          <span :if={@node.busy?} class={["armature-spinner-ring"]}></span>
          <Atoms.icon
            :if={@node.parent? && !@node.busy?}
            name={if @node.expanded?, do: "chevron-down", else: "chevron-right"}
          />
        </span>
        <span id={@node_id <> "-words"} class={["armature-tree-words"]}>{@node.label}</span>
      </div>
      <span :if={@node.busy?} id={@node_id <> "-loading"} hidden>{@loading_text}</span>
      <p :if={@node.empty?} id={@node_id <> "-empty"} class={["armature-tree-empty"]}>
        <.tree_indent levels={@node.level} />
        <span class={["armature-tree-toggle"]} aria-hidden="true"></span>
        <span>{@empty_text}</span>
      </p>
      <ul :if={@node.children != []} role="group">
        <.tree_item
          :for={child <- @node.children}
          node={child}
          tree_id={@tree_id}
          tab_stop={@tab_stop}
          loading_text={@loading_text}
          empty_text={@empty_text}
        />
      </ul>
    </li>
    """
  end

  @doc """
  A table whose rows form a tree, for records that hold other records, such
  as folders and files with their sizes: the APG Treegrid, single-select on
  rows.

  `nodes` are maps with a `key`, a unique string, and whatever the columns
  render. A parent has `children`, a list of nodes, or `:not_loaded` while
  the application has not yet loaded them; an end node has no `children`.
  Each `col` renders a node through `:let`; the first column carries the
  tree's indent and chevron and names the row. A `sort_key` column sorts
  through `sort_event`, as in `data_table/1`; sort the rows within each
  parent.

  The application owns `expanded`, a list of keys, and `selected`, one key
  or nil. Register the `ArmatureTreegrid` hook. It sends `expand_event` with
  `%{"keys" => keys, "expanded" => "true" | "false"}` and `select_event` with
  `%{"keys" => [key], "selected" => "true"}`; make that key the selection.
  Expanding a parent whose children are `:not_loaded` shows it busy until
  the application sets its `children`.

  `loading_text` ("Loading"), `empty_text` ("Empty") and `empty_label`
  ("No records to display.") are the default words; `caption` names the
  treegrid and `caption_hidden` hides it visually.
  """
  attr(:id, :string, required: true)
  attr(:caption, :string, required: true)
  attr(:caption_hidden, :boolean, default: false)
  attr(:nodes, :list, required: true)
  attr(:expanded, :list, default: [])
  attr(:selected, :string, default: nil)
  attr(:expand_event, :string, required: true)
  attr(:select_event, :string, required: true)
  attr(:sort_event, :string, default: nil)
  attr(:sort_by, :string, default: nil)
  attr(:sort_direction, :string, default: "asc", values: ~w(asc desc))
  attr(:sort_label, :any, default: nil)
  attr(:loading_text, :string, default: "Loading")
  attr(:empty_text, :string, default: "Empty")
  attr(:empty_label, :string, default: "No records to display.")

  slot :col, required: true do
    attr(:label, :string, required: true)
    attr(:numeric, :boolean)
    attr(:sort_key, :string)
  end

  def tree_grid(assigns) do
    state = %{
      expanded: MapSet.new(assigns.expanded, &to_string/1),
      selected: MapSet.new(List.wrap(assigns.selected), &to_string/1)
    }

    nodes = tree_nodes(assigns.nodes, 1, state)

    assigns =
      assign(assigns,
        rows: tree_visible(nodes),
        tab_stop: tree_tab_stop(nodes),
        sort_label: assigns.sort_label || (&default_sort_label/1)
      )

    ~H"""
    <div id={@id <> "-scroll"} class={["armature-table-scroll"]} role="region" aria-label={@caption}>
      <p :if={@rows == []} id={@id <> "-empty"} class={["armature-table-empty"]}>
        {@empty_label}
      </p>
      <table
        :if={@rows != []}
        id={@id}
        class={["armature-table", "armature-treegrid"]}
        role="treegrid"
        aria-labelledby={@id <> "-caption"}
        phx-hook="ArmatureTreegrid"
        data-expand-event={@expand_event}
        data-select-event={@select_event}
      >
        <caption id={@id <> "-caption"} class={[@caption_hidden && "armature-sr-only"]}>
          {@caption}
        </caption>
        <thead>
          <tr>
            <th
              :for={col <- @col}
              scope="col"
              class={[col[:numeric] && "armature-numeric"]}
              tabindex={!(@sort_event && col[:sort_key]) && "-1"}
              aria-sort={
                if(@sort_event && col[:sort_key] && @sort_by == col[:sort_key],
                  do: sort_description(@sort_direction)
                )
              }
            >
              <Atoms.button
                :if={@sort_event && col[:sort_key]}
                variant="secondary"
                phx-click={@sort_event}
                phx-value-key={col.sort_key}
                aria-label={@sort_label.(col.label)}
              >
                {col.label}<Atoms.icon name={sort_icon(@sort_by == col.sort_key, @sort_direction)} />
              </Atoms.button>
              <span :if={!@sort_event || !col[:sort_key]}>{col.label}</span>
            </th>
          </tr>
        </thead>
        <tbody>
          <tr
            :for={row <- @rows}
            :key={row.key}
            id={"#{@id}-row-#{row.key}"}
            class={[row.selected? && "armature-row-selected"]}
            aria-labelledby={"#{@id}-row-#{row.key}-words"}
            aria-describedby={tree_description(row, "#{@id}-row-#{row.key}")}
            aria-level={row.level}
            aria-posinset={row.position}
            aria-setsize={row.size}
            aria-selected={to_string(row.selected?)}
            aria-expanded={row.parent? && to_string(row.expanded?)}
            aria-busy={row.busy? && "true"}
            tabindex={if row.key == @tab_stop, do: "0", else: "-1"}
            data-key={row.key}
            phx-mounted={JS.ignore_attributes(["tabindex"])}
          >
            <%= for {col, index} <- Enum.with_index(@col) do %>
              <th
                :if={index == 0}
                scope="row"
                class={[col[:numeric] && "armature-numeric"]}
                tabindex="-1"
                phx-mounted={JS.ignore_attributes(["tabindex"])}
              >
                <div class={["armature-treegrid-name"]}>
                  <.tree_indent levels={row.level - 1} />
                  <span class={["armature-tree-toggle"]} aria-hidden="true">
                    <span :if={row.busy?} class={["armature-spinner-ring"]}></span>
                    <Atoms.icon
                      :if={row.parent? && !row.busy?}
                      name={if row.expanded?, do: "chevron-down", else: "chevron-right"}
                    />
                  </span>
                  <span id={"#{@id}-row-#{row.key}-words"} class={["armature-tree-words"]}>
                    {render_slot(col, row.node)}
                  </span>
                </div>
                <span :if={row.busy?} id={"#{@id}-row-#{row.key}-loading"} hidden>
                  {@loading_text}
                </span>
                <p
                  :if={row.empty?}
                  id={"#{@id}-row-#{row.key}-empty"}
                  class={["armature-treegrid-name", "armature-treegrid-empty"]}
                >
                  <.tree_indent levels={row.level} />
                  <span class={["armature-tree-toggle"]} aria-hidden="true"></span>
                  <span>{@empty_text}</span>
                </p>
              </th>
              <td
                :if={index > 0}
                class={[col[:numeric] && "armature-numeric"]}
                tabindex="-1"
                phx-mounted={JS.ignore_attributes(["tabindex"])}
              >
                {render_slot(col, row.node)}
              </td>
            <% end %>
          </tr>
        </tbody>
      </table>
    </div>
    """
  end

  attr(:levels, :integer, required: true)

  # One space-4 spacer for each level, so the indent needs no inline style.
  defp tree_indent(assigns) do
    ~H"""
    <span :for={_level <- 1..@levels//1} class={["armature-tree-indent"]} aria-hidden="true"></span>
    """
  end

  defp tree_nodes(nodes, level, state) do
    size = length(nodes)

    nodes
    |> Enum.with_index(1)
    |> Enum.map(fn {node, position} -> tree_node(node, level, position, size, state) end)
  end

  defp tree_node(node, level, position, size, state) do
    key = to_string(node.key)
    children = Map.get(node, :children)
    parent? = children != nil
    expanded? = parent? and MapSet.member?(state.expanded, key)

    %{
      node: node,
      key: key,
      label: node[:label],
      level: level,
      position: position,
      size: size,
      parent?: parent?,
      expanded?: expanded?,
      busy?: expanded? and children == :not_loaded,
      empty?: expanded? and children == [],
      selected?: MapSet.member?(state.selected, key),
      children: tree_children(expanded? and is_list(children), children, level, state)
    }
  end

  defp tree_children(true, children, level, state), do: tree_nodes(children, level + 1, state)
  defp tree_children(false, _children, _level, _state), do: []

  # Tab reaches the first visible selected node, else the first node.
  defp tree_tab_stop([]), do: ""

  defp tree_tab_stop([first | _] = nodes) do
    visible = tree_visible(nodes)
    Enum.find(visible, first, & &1.selected?).key
  end

  defp tree_visible(nodes), do: Enum.flat_map(nodes, &[&1 | tree_visible(&1.children)])

  defp tree_description(%{busy?: true}, node_id), do: node_id <> "-loading"
  defp tree_description(%{empty?: true}, node_id), do: node_id <> "-empty"
  defp tree_description(_node, _node_id), do: nil

  @doc """
  A scrolling list of articles that loads more at either end as a person
  reads, such as an activity stream or a conversation: the APG Feed.

  `articles` are maps with a `key`, a unique string, and whatever the slots
  render. `byline` renders the words that tell an article apart, such as its
  author and time, and labels it; `body` renders its main content, which
  describes it and may hold controls. Both take the article through `:let`.

  The application owns the articles. `more_before` and `more_after` say
  whether it has more in each direction. Register the `ArmatureFeed` hook: when
  focus or scrolling reaches the first or last article, or Page Up or Page
  Down goes past it, it sends `load_event` with
  `%{"direction" => "before" | "after"}`. Set `loading` to that direction
  until the articles arrive; the feed is busy and shows a spinner at that
  end. Focus stays where it is, the articles in view stay in place, and the
  feed follows an article added after the last only when its end was in
  view. When the focused article leaves, focus moves to the next one.

  `label` names the feed. `loading_text` ("Loading") and `empty_text`
  ("No items") are the default words.
  """
  attr(:id, :string, required: true)
  attr(:label, :string, required: true)
  attr(:articles, :list, required: true)
  attr(:more_before, :boolean, default: false)
  attr(:more_after, :boolean, default: false)
  attr(:loading, :string, default: nil, values: [nil, "before", "after"])
  attr(:load_event, :string, default: nil)
  attr(:loading_text, :string, default: "Loading")
  attr(:empty_text, :string, default: "No items")

  slot(:byline, required: true)
  slot(:body, required: true)

  def feed(assigns) do
    assigns =
      assign(assigns,
        size: feed_size(assigns),
        empty?: assigns.articles == [] and not assigns.more_before and not assigns.more_after
      )

    ~H"""
    <div
      id={@id}
      class={["armature-feed"]}
      phx-hook="ArmatureFeed"
      data-load-event={@load_event}
      data-more-before={to_string(@more_before)}
      data-more-after={to_string(@more_after)}
    >
      <.feed_loading :if={@loading == "before"} id={@id <> "-loading-before"} text={@loading_text} />
      <div
        id={@id <> "-articles"}
        class={["armature-feed-articles"]}
        role="feed"
        aria-label={@label}
        aria-busy={@loading && "true"}
      >
        <article
          :for={{article, position} <- Enum.with_index(@articles, 1)}
          :key={article.key}
          id={"#{@id}-article-#{article.key}"}
          class={["armature-feed-article"]}
          tabindex="0"
          aria-labelledby={"#{@id}-article-#{article.key}-byline"}
          aria-describedby={"#{@id}-article-#{article.key}-body"}
          aria-posinset={position}
          aria-setsize={@size}
          data-key={article.key}
        >
          <div id={"#{@id}-article-#{article.key}-byline"} class={["armature-feed-byline"]}>
            {render_slot(@byline, article)}
          </div>
          <div id={"#{@id}-article-#{article.key}-body"} class={["armature-feed-body"]}>
            {render_slot(@body, article)}
          </div>
        </article>
      </div>
      <.feed_loading :if={@loading == "after"} id={@id <> "-loading-after"} text={@loading_text} />
      <p :if={@empty?} id={@id <> "-empty"} class={["armature-feed-empty"]}>{@empty_text}</p>
    </div>
    """
  end

  attr(:id, :string, required: true)
  attr(:text, :string, required: true)

  defp feed_loading(assigns) do
    ~H"""
    <p id={@id} class={["armature-feed-loading"]}>
      <Atoms.spinner label={@text} show_label />
    </p>
    """
  end

  # The feed's size, or -1 (unknown) while more can load at either end.
  defp feed_size(%{more_before: false, more_after: false, articles: articles}),
    do: length(articles)

  defp feed_size(_assigns), do: -1

  @doc """
  A conversation as it happens: a scrolling log of messages, oldest first
  and newest last, that keeps the newest in view while the reader is at it.

  `messages` is a list or a LiveView stream. The slot renders one message,
  usually as `Armature.Components.Molecules.message/1`, inside a row that
  carries its DOM id: a stream's own id, or `row_id` applied to a list item.
  `label` names the log. Until the first message arrives the log shows
  `empty_text`.

  Register the `ArmatureConversation` hook. It opens the log at the newest
  message and follows each new one while the reader is at the newest; a
  reader who has scrolled back stays where they are and sees a jump control
  with a count of the messages that arrived since. To send the log to the
  newest wherever the reader was, such as when the reader sends a message,
  add `show_newest/2` to the control's JS command.

  `jump_text` ("Jump to newest"), `new_message_text` ("1 new message") and
  `new_messages_text` ("%{count} new messages", with `%{count}` replaced by
  the grouped count) are the jump control's words.
  """
  attr(:id, :string, required: true)
  attr(:label, :string, required: true)
  attr(:messages, :any, required: true)
  attr(:row_id, :any, default: nil)
  attr(:empty_text, :string, default: "Nothing has been said yet.")
  attr(:jump_text, :string, default: "Jump to newest")
  attr(:new_message_text, :string, default: "1 new message")
  attr(:new_messages_text, :string, default: "%{count} new messages")
  attr(:rest, :global)
  slot(:inner_block, required: true)

  def conversation(assigns) do
    stream? = match?(%Phoenix.LiveView.LiveStream{}, assigns.messages)

    assigns =
      assign(assigns,
        stream?: stream?,
        row_id: if(stream?, do: fn {id, _item} -> id end, else: assigns.row_id),
        row_item: if(stream?, do: fn {_id, item} -> item end, else: & &1)
      )

    ~H"""
    <div
      id={@id}
      class={["armature-conversation"]}
      phx-hook="ArmatureConversation"
      data-jump-text={@jump_text}
      data-new-message-text={@new_message_text}
      data-new-messages-text={@new_messages_text}
    >
      <div
        id={@id <> "-log"}
        class={["armature-conversation-log"]}
        role="log"
        aria-label={@label}
        tabindex="0"
        phx-update={@stream? && "stream"}
        {@rest}
      >
        <p id={@id <> "-empty"} class={["armature-conversation-empty"]}>{@empty_text}</p>
        <div
          :for={row <- @messages}
          id={@row_id && @row_id.(row)}
          class={["armature-conversation-row"]}
        >
          {render_slot(@inner_block, @row_item.(row))}
        </div>
      </div>
      <div
        id={@id <> "-jump-bar"}
        class={["armature-conversation-jump"]}
        hidden
        phx-mounted={JS.ignore_attributes(["hidden"])}
      >
        <Atoms.button id={@id <> "-jump"} variant="secondary">
          <Atoms.icon name="arrow-down" />
          <span id={@id <> "-jump-words"} phx-update="ignore">{@jump_text}</span>
        </Atoms.button>
      </div>
    </div>
    """
  end

  @doc """
  Sends the conversation `id` to its newest message and makes it follow
  again, wherever the reader was. Add it to the JS command of the control
  that sends a message, such as a form's `phx-submit`:
  `JS.push("send") |> Organisms.show_newest("messages")`.
  """
  def show_newest(js \\ %JS{}, id), do: JS.dispatch(js, "armature:show-newest", to: "#" <> id)

  @doc """
  Where the reader writes their next message in a conversation: a labelled
  text area, where Enter sends, and a send button. Put it inside your form.

  Use `field={@form[:text]}` or supply `id`, `name` and `value`, as for
  `Armature.Components.Molecules.field/1`; errors show the same way.
  `label` names the text area and `hint_text` describes it ("Enter sends.
  Shift+Enter starts a new line."). The send button says `send_text`
  ("Send"), submits the form and has the id `<id>-send`; `send_disabled`
  disables it, such as while a reply is on its way.

  Register the `ArmatureComposer` hook. Enter, Ctrl+Enter or Cmd+Enter
  submits the form through the send button; Shift+Enter and Alt+Enter
  start a new line. Enter does nothing while an input method is composing,
  when the message is only spaces, or while the send button is disabled.

  To clear the composer when you take a message, reset the form in the
  submit handler. LiveView blurs the box while the submit is on its way, so
  the reset reaches it, and the hook makes sure focus returns to the box
  when it was in the composer, even after a click on Send. A message you
  reject keeps its words when you keep them in the form. Handle the form's
  `phx-change` so the words survive a redraw while the box does not have
  focus.
  """
  attr(:field, Phoenix.HTML.FormField, default: nil)
  attr(:id, :string, default: nil)
  attr(:name, :string, default: nil)
  attr(:value, :any, default: nil)
  attr(:label, :string, required: true)
  attr(:errors, :list, default: [])
  attr(:translate_error, :any, default: nil)
  attr(:hint_text, :string, default: "Enter sends. Shift+Enter starts a new line.")
  attr(:send_text, :string, default: "Send")
  attr(:send_disabled, :boolean, default: false)
  attr(:rest, :global, include: ~w(autocomplete disabled maxlength placeholder required rows))

  def composer(assigns) do
    box_id = assigns.id || (assigns.field && assigns.field.id)

    unless box_id,
      do: raise(ArgumentError, "composer requires an id when no FormField is supplied")

    assigns = assign(assigns, :box_id, box_id)

    ~H"""
    <div class={["armature-composer"]}>
      <Molecules.field
        field={@field}
        id={@box_id}
        name={@name}
        value={@value}
        type="textarea"
        label={@label}
        hint={@hint_text}
        errors={@errors}
        translate_error={@translate_error}
        phx-hook="ArmatureComposer"
        {@rest}
      />
      <div class={["armature-composer-actions"]}>
        <Atoms.button id={@box_id <> "-send"} type="submit" disabled={@send_disabled}>
          {@send_text}
        </Atoms.button>
      </div>
    </div>
    """
  end

  @doc """
  Files that go with a message, or with a form that sends them: a named
  group that holds a list of files.

  Each `file` slot is one file. `id` and `name` are required; `kind` and
  `size` are the application's words, such as "PDF" and "2.4 MB". `state`
  is `"ready"` (the default), `"uploading"` or `"error"`. A ready file with
  an `href` names a link that opens it. An uploading file shows progress
  named by `uploading_text`, with `progress` as the percentage done, or a
  moving segment while `progress` is nil. An error file shows its `error`
  words. `label` names the group.

  With `remove_event`, every file has a remove button named by
  `remove_text` that sends the event with `%{"id" => id}`. Register the
  `ArmatureAttachments` hook: when a file leaves while focus is inside it,
  focus moves to the same control on the file that takes its place, or the
  file before it, and to the group when no file is left. With no files the
  group shows `empty_text`.

  `uploading_text` ("Uploading %{name}") and `remove_text`
  ("Remove %{name}") take the file's name in place of `%{name}`. Nothing
  here is a live region; report the outcome of an upload yourself, such as
  with a toast.
  """
  attr(:id, :string, required: true)
  attr(:label, :string, required: true)
  attr(:remove_event, :any, default: nil)
  attr(:uploading_text, :string, default: "Uploading %{name}")
  attr(:remove_text, :string, default: "Remove %{name}")
  attr(:empty_text, :string, default: "No files attached.")
  attr(:rest, :global)

  slot :file do
    attr(:id, :string, required: true)
    attr(:name, :string, required: true)
    attr(:kind, :string)
    attr(:size, :string)
    attr(:href, :string)
    attr(:state, :string, values: ~w(ready uploading error))
    attr(:progress, :any)
    attr(:error, :string)
  end

  def attachments(assigns) do
    ~H"""
    <div
      id={@id}
      class={["armature-attachments"]}
      role="group"
      aria-label={@label}
      tabindex="-1"
      phx-hook="ArmatureAttachments"
      {@rest}
    >
      <ul :if={@file != []} class={["armature-attachment-list"]} role="list">
        <li
          :for={file <- @file}
          id={file.id}
          class={["armature-attachment", "armature-attachment-#{attachment_state(file)}"]}
        >
          <Atoms.icon name={if attachment_state(file) == "error", do: "circle-alert", else: "file"} />
          <div class={["armature-attachment-words"]}>
            <Atoms.progress
              :if={attachment_state(file) == "uploading"}
              id={file.id <> "-progress"}
              label={fill_name(@uploading_text, file.name)}
              value={file[:progress]}
            />
            <Atoms.link
              :if={attachment_state(file) == "ready" && file[:href]}
              id={file.id <> "-name"}
              href={file.href}
              class="armature-attachment-name"
              data-armature-attachment-control="open"
            >
              {file.name}
            </Atoms.link>
            <span
              :if={
                attachment_state(file) != "uploading" &&
                  !(attachment_state(file) == "ready" && file[:href])
              }
              id={file.id <> "-name"}
              class={["armature-attachment-name"]}
            >
              {file.name}
            </span>
            <span :if={file[:kind] || file[:size]} class={["armature-attachment-details"]}>
              <span :if={file[:kind]}>{file.kind}</span>
              <span :if={file[:size]}>{file.size}</span>
            </span>
            <span
              :if={attachment_state(file) == "error" && file[:error]}
              class={["armature-attachment-error-words"]}
            >
              {file.error}
            </span>
          </div>
          <Molecules.icon_button
            :if={@remove_event}
            id={file.id <> "-remove"}
            label={fill_name(@remove_text, file.name)}
            icon="x"
            phx-click={@remove_event}
            phx-value-id={file.id}
            data-armature-attachment-control="remove"
          />
        </li>
      </ul>
      <p :if={@file == []} id={@id <> "-empty"} class={["armature-attachments-empty"]}>
        {@empty_text}
      </p>
    </div>
    """
  end

  @doc """
  Where a person drops files to upload, with a "Choose files" control for
  everyone who does not drag: a named group that holds the upload icon, the
  title, "or" and the control.

  `upload` is the upload's config, such as `@uploads.documents`, from
  `Phoenix.LiveView.allow_upload/3`; what it accepts, how many files and how
  large is the application's, and the control opens the system's file
  chooser for it. Files dropped anywhere on the zone are added as if chosen.
  Put the zone inside the form that has the upload's `phx-change`, and list
  the files with `attachments/1`, which shows each one's progress, errors
  and remove button.

  `hint` says what the upload accepts, and `errors` are the application's
  words for a refusal, such as from `Phoenix.Component.upload_errors/1`.
  Both describe the group and the control, and the control is invalid
  while errors show.

  Register the `ArmatureDropZone` hook: while files are dragged over the
  zone it carries `data-armature-dragover`, and the zone shows that a drop
  adds them. `title` ("Drop files here"), `or_text` ("or") and
  `choose_text` ("Choose files") are the words.
  """
  attr(:id, :string, required: true)
  attr(:upload, Phoenix.LiveView.UploadConfig, required: true)
  attr(:title, :string, default: "Drop files here")
  attr(:or_text, :string, default: "or")
  attr(:choose_text, :string, default: "Choose files")
  attr(:hint, :string, default: nil)
  attr(:errors, :list, default: [])
  attr(:rest, :global)

  def drop_zone(assigns) do
    descriptions =
      [assigns.hint && assigns.id <> "-hint", assigns.errors != [] && assigns.id <> "-errors"]
      |> Enum.filter(& &1)
      |> Enum.join(" ")

    assigns =
      assign(assigns,
        describedby: if(descriptions == "", do: nil, else: descriptions),
        invalid: if(assigns.errors != [], do: "true", else: nil)
      )

    ~H"""
    <div
      id={@id}
      class={["armature-drop-zone"]}
      role="group"
      aria-labelledby={@id <> "-title"}
      aria-describedby={@describedby}
      phx-drop-target={@upload.ref}
      phx-hook="ArmatureDropZone"
      {@rest}
    >
      <Atoms.icon name="upload" />
      <p id={@id <> "-title"} class={["armature-drop-zone-title"]}>{@title}</p>
      <p class={["armature-drop-zone-or"]}>{@or_text}</p>
      <label class={["armature-button", "armature-button-secondary", "armature-drop-zone-choose"]}>
        {@choose_text}
        <.live_file_input
          upload={@upload}
          class="armature-sr-only"
          aria-describedby={@describedby}
          aria-invalid={@invalid}
        />
      </label>
      <p :if={@hint} id={@id <> "-hint"} class={["armature-hint"]}>{@hint}</p>
      <div :if={@errors != []} id={@id <> "-errors"} class={["armature-errors"]}>
        <p :for={error <- @errors}>{error}</p>
      </div>
    </div>
    """
  end

  @doc """
  A list a person puts in order, by dragging an item's move button or with
  the keys: Space or Enter on the button picks its item up, the Up and Down
  arrow keys (and Home and End) move it, Space or Enter drops it, and
  Escape puts it back. Every pick-up, move, drop and cancel is announced in
  a polite status, such as "Moved Invoices to position 3 of 7."

  Each `item` slot is one item, in the order you keep: `id` is its DOM id
  and `label` its name in the move button and the announcements; the slot
  holds what the row shows. `label` names the list, and a visible hint
  above it says how to move an item with the keys.

  A drop where the item started sends nothing. Any other drop sends
  `reorder_event` with `%{"id" => id, "position" => position}`, counted
  from 1. Redraw the list in the order you keep: that order is the truth,
  so when you refuse a move, the item goes back, and you say why, such as
  with a toast. A redraw while an item is picked up keeps it picked up.

  Register the `ArmatureReorderableList` hook; without it the move buttons
  do nothing. The words are `move_text` ("Move %{label}"), `hint_text`,
  `picked_text`, `moved_text`, `dropped_text` and `cancelled_text`, which
  take the item's `%{label}`, its `%{position}` and the `%{count}` of items.
  """
  attr(:id, :string, required: true)
  attr(:label, :string, required: true)
  attr(:reorder_event, :string, required: true)
  attr(:move_text, :string, default: "Move %{label}")

  attr(:hint_text, :string,
    default:
      "To move an item, press Space or Enter on its move button, use the Up and Down arrow keys, then press Space or Enter to drop it. Escape puts it back."
  )

  attr(:picked_text, :string, default: "Picked up %{label}. Position %{position} of %{count}.")
  attr(:moved_text, :string, default: "Moved %{label} to position %{position} of %{count}.")
  attr(:dropped_text, :string, default: "Dropped %{label} at position %{position} of %{count}.")

  attr(:cancelled_text, :string,
    default: "Cancelled. %{label} is back at position %{position} of %{count}."
  )

  attr(:rest, :global)

  slot :item, required: true do
    attr(:id, :string, required: true)
    attr(:label, :string, required: true)
  end

  def reorderable_list(assigns) do
    assigns = assign(assigns, :items, Enum.with_index(assigns.item, 1))

    ~H"""
    <div
      id={@id}
      class={["armature-reorderable"]}
      phx-hook="ArmatureReorderableList"
      data-reorder-event={@reorder_event}
      data-picked={@picked_text}
      data-moved={@moved_text}
      data-dropped={@dropped_text}
      data-cancelled={@cancelled_text}
      {@rest}
    >
      <p id={@id <> "-hint"} class={["armature-hint"]}>{@hint_text}</p>
      <ol
        id={@id <> "-list"}
        class={["armature-reorderable-list"]}
        role="list"
        aria-label={@label}
        aria-describedby={@id <> "-hint"}
      >
        <li
          :for={{item, position} <- @items}
          id={item.id}
          class={["armature-reorderable-item"]}
          data-armature-position={position}
          data-label={item.label}
        >
          <Molecules.icon_button
            id={item.id <> "-move"}
            label={String.replace(@move_text, "%{label}", item.label)}
            icon="grip-vertical"
            pressed={false}
            aria-describedby={@id <> "-hint"}
            data-armature-move
          />
          <div class={["armature-reorderable-content"]}>{render_slot(item)}</div>
        </li>
      </ol>
      <div
        id={@id <> "-status"}
        class={["armature-sr-only"]}
        role="status"
        aria-live="polite"
        phx-update="ignore"
      >
      </div>
    </div>
    """
  end

  defp attachment_state(file), do: file[:state] || "ready"

  defp fill_name(text, name), do: String.replace(text, "%{name}", name)

  @doc """
  A date field: the native date input with a calendar button that opens a
  `calendar/1` in a dialog.

  Use `field={@form[:due]}` or `id`, `name` and `value`, with `label`, `hint`
  and `errors` as for `Armature.Components.Molecules.field/1`. `min` and
  `max` are ISO dates; they bound the input and disable the calendar's days
  outside them. `today` is the current date, passed in by the application.
  `month` is the month the calendar shows; it defaults to the month of the
  input's date, else today's. The calendar's month buttons, and keys that
  leave the month, send `navigate_event` with `%{"id" => calendar_id,
  "month" => iso}`; handle it by setting `month`. The calendar's id is
  `<id>-calendar`.

  The input keeps the browser's keys and validation. The browser's own picker
  indicator is hidden. Register the `ArmatureDatePicker` and
  `ArmatureCalendar` hooks: the calendar button opens the dialog with focus
  on the input's date, else today; choosing a day fills the input, sends its
  input and change events so a form's `phx-change` sees it, closes the
  dialog and returns focus to the button. Escape closes the dialog without a
  change, a click outside closes it, and Tab and Shift+Tab wrap inside it.
  `picker_label` names the button and the dialog ("Choose date").
  `week_start` and the calendar's words pass through.
  """
  attr(:field, Phoenix.HTML.FormField, default: nil)
  attr(:id, :string, default: nil)
  attr(:name, :string, default: nil)
  attr(:value, :any, default: nil)
  attr(:label, :string, required: true)
  attr(:hint, :string, default: nil)
  attr(:errors, :list, default: [])
  attr(:translate_error, :any, default: nil)
  attr(:min, :string, default: nil)
  attr(:max, :string, default: nil)
  attr(:today, Date, required: true)
  attr(:month, Date, default: nil)
  attr(:navigate_event, :string, required: true)
  attr(:week_start, :integer, default: 7, values: 1..7)
  attr(:picker_label, :string, default: "Choose date")
  attr(:month_names, :list, default: @month_names)
  attr(:weekday_names, :list, default: @weekday_names)
  attr(:weekday_abbreviations, :list, default: @weekday_abbreviations)
  attr(:previous_label, :string, default: "Previous month")
  attr(:next_label, :string, default: "Next month")
  attr(:rest, :global, include: ~w(disabled form readonly required))

  def date_picker(assigns) do
    id = assigns.id || (assigns.field && assigns.field.id)
    value = assigns.value || (assigns.field && assigns.field.value)
    selected = parse_date(value)

    assigns =
      assign(assigns,
        picker_id: id,
        selected: selected,
        shown_month: assigns.month || selected || assigns.today,
        min_date: parse_date(assigns.min),
        max_date: parse_date(assigns.max)
      )

    ~H"""
    <div id={@picker_id <> "-picker"} class={["armature-date-picker"]} phx-hook="ArmatureDatePicker">
      <Molecules.field
        field={@field}
        id={@id}
        name={@name}
        value={@value}
        type="date"
        label={@label}
        hint={@hint}
        errors={@errors}
        translate_error={@translate_error}
        min={@min}
        max={@max}
        {@rest}
      >
        <:trailing>
          <Molecules.icon_button
            id={@picker_id <> "-open"}
            icon="calendar"
            label={@picker_label}
            popovertarget={@picker_id <> "-dialog"}
            aria-haspopup="dialog"
            aria-expanded="false"
            aria-controls={@picker_id <> "-dialog"}
            phx-mounted={JS.ignore_attributes(["aria-expanded"])}
          />
          <div
            id={@picker_id <> "-dialog"}
            class={["armature-date-picker-dialog"]}
            phx-mounted={JS.ignore_attributes(["style"])}
            popover="auto"
            role="dialog"
            aria-modal="true"
            aria-label={@picker_label}
          >
            <.calendar
              id={@picker_id <> "-calendar"}
              month={@shown_month}
              today={@today}
              selected={@selected}
              min={@min_date}
              max={@max_date}
              week_start={@week_start}
              navigate_event={@navigate_event}
              month_names={@month_names}
              weekday_names={@weekday_names}
              weekday_abbreviations={@weekday_abbreviations}
              previous_label={@previous_label}
              next_label={@next_label}
            />
          </div>
        </:trailing>
      </Molecules.field>
    </div>
    """
  end

  defp parse_date(%Date{} = date), do: date

  defp parse_date(value) when is_binary(value) do
    case Date.from_iso8601(value) do
      {:ok, date} -> date
      {:error, _reason} -> nil
    end
  end

  defp parse_date(_value), do: nil

  defp tab_id(id, tab), do: "#{id}-tab-#{tab.key}"
  defp tab_panel_id(id, tab), do: "#{id}-panel-#{tab.key}"

  @doc """
  A named paper-surface region with an h2, optional actions and caller-owned content.
  Place panels in `grid/1` for responsive tiling. Use notices and status labels in
  the content to express loading, empty, invalid or error states in words.
  """
  attr(:id, :string, required: true)
  attr(:heading, :string, required: true)
  attr(:rest, :global)
  slot(:actions)
  slot(:inner_block, required: true)

  def panel(assigns) do
    ~H"""
    <section id={@id} class={["armature-panel"]} aria-labelledby={@id <> "-heading"} {@rest}>
      <Layouts.cluster>
        <h2 id={@id <> "-heading"}>{@heading}</h2>
        <div :if={@actions != []}>{render_slot(@actions)}</div>
      </Layouts.cluster>
      {render_slot(@inner_block)}
    </section>
    """
  end

  @doc """
  A native table with scoped headings and caller-owned ordering and selection.

  Columns render each row through `:let`; `sort_key` buttons send `key` to
  `sort_event`. Mark exactly one column `row_label` to render its visible content
  as the selection button, sending `id` to `select_event`. Supply an existing
  `inspector_id` when enabling selection. `row_id` returns a row's identifier;
  without it, rows that all have an `:id` use it. Selection requires one or the
  other and raises an error otherwise. A table without selection needs neither:
  its rows then take DOM ids from their position. Identifiers must be unique and DOM-safe.
  A selectable row contains exactly one interactive element: its row-label button.
  Other column content must be non-interactive; declared `interactive` columns
  raise an error. For additional actions use a non-selectable table with explicit
  links or a details pattern. Selection also works by clicking anywhere on the row.
  `density="compact"` reduces cell padding and row height on fine pointers.
  `caption_hidden` hides only the caption visually. Empty results use words:
  `empty_label` by default, or the optional `empty` slot, such as an
  `empty_state/1`, in its place, inside the table's scroll region.

  `rows` is a list or a LiveView stream. A stream's rows keep the stream's
  DOM ids, and `row_id` (default: the item's `:id`) applies to each item for
  selection. Only the browser knows whether a stream has rows left, so the
  table always renders, with a hidden marker row in its body and the empty
  words beside it; the stylesheet shows the words in place of the table while
  the marker is the body's only row. To sort a stream, stream the rows again
  in the new order with `reset: true`. A stream redraws only the rows you
  insert, so when the selection changes, insert the rows that were and are
  now selected again, so their selected state is redrawn. The table never
  counts its rows, so a stream changes nothing about counts and paging,
  which the caller supplies.
  The sort button's name is `sort_label`, a function from the column label
  (default "Sort by Name"), so a translation controls word order.

  A table that sorts or selects is a `grid` with the `ArmatureGrid` hook from
  `armature-grid.js`: one Tab stop, arrow keys cell by cell, and, when
  selectable, selection that follows focus between rows. Selectable rows carry
  `aria-selected`. A table with neither stays a plain table whose scroll
  region is the Tab stop.
  """
  attr(:id, :string, required: true)
  attr(:rows, :any, required: true, doc: "a list, or a stream from `@streams`")
  attr(:caption, :string, required: true)
  for {name, type, opts} <- @ordering_attributes, do: attr(name, type, opts)
  attr(:caption_hidden, :boolean, default: false)
  attr(:empty_label, :string, default: "No records to display.")
  attr(:striped, :boolean, default: true)
  attr(:sort_event, :string, default: nil)
  attr(:row_id, :any, default: nil)
  attr(:select_event, :string, default: nil)
  attr(:selected_id, :any, default: nil)
  attr(:inspector_id, :string, default: nil)

  slot :col, required: true do
    for {name, type, opts} <- @column_attributes, do: attr(name, type, opts)
  end

  slot(:empty)

  def data_table(assigns) do
    if assigns.select_event && !assigns.inspector_id do
      raise ArgumentError, "selection requires an existing inspector_id"
    end

    validate_selectable_columns!(assigns)

    assigns =
      assigns
      |> assign_row_identity()
      |> assign(:sort_label, assigns.sort_label || (&default_sort_label/1))
      |> assign(:grid, grid?(assigns))

    ~H"""
    <div
      id={@id <> "-scroll"}
      class={["armature-table-scroll"]}
      tabindex={if !@grid, do: "0"}
      role="region"
      aria-label={@caption}
    >
      <.table_empty :if={!@stream? && @rows == []} id={@id} label={@empty_label} empty={@empty} />
      <div :if={@stream?} class={["armature-table-stream-empty"]}>
        <.table_empty id={@id} label={@empty_label} empty={@empty} />
      </div>
      <table
        :if={@stream? || @rows != []}
        id={@id}
        class={["armature-table", @striped && "armature-table-striped"]}
        data-density={@density}
        role={@grid && "grid"}
        aria-labelledby={@grid && @id <> "-caption"}
        phx-hook={@grid && "ArmatureGrid"}
      >
        <caption id={@id <> "-caption"} class={[@caption_hidden && "armature-sr-only"]}>
          {@caption}
        </caption>
        <thead>
          <tr>
            <th
              :for={col <- @col}
              scope="col"
              class={[col[:numeric] && "armature-numeric"]}
              tabindex={@grid && !(@sort_event && col[:sort_key]) && "-1"}
              aria-sort={
                if(@sort_event && col[:sort_key] && @sort_by == col[:sort_key],
                  do: sort_description(@sort_direction)
                )
              }
            >
              <Atoms.button
                :if={@sort_event && col[:sort_key]}
                variant="secondary"
                phx-click={@sort_event}
                phx-value-key={col.sort_key}
                aria-label={@sort_label.(col.label)}
              >
                {col.label}<Atoms.icon name={sort_icon(@sort_by == col.sort_key, @sort_direction)} />
              </Atoms.button>
              <span :if={!@sort_event || !col[:sort_key]}>{col.label}</span>
            </th>
          </tr>
        </thead>
        <tbody id={@stream? && @id <> "-rows"} phx-update={@stream? && "stream"}>
          <tr :if={@stream?} id={@id <> "-rows-empty"} class={["armature-table-stream-marker"]} hidden>
          </tr>
          <tr
            :for={{dom_id, row} <- @entries}
            id={dom_id}
            class={[
              @select_event && "armature-clickable-row",
              @select_event && @selected_id == @row_id.(row) && "armature-row-selected"
            ]}
            phx-click={@select_event}
            phx-value-id={@select_event && @row_id.(row)}
            aria-selected={@select_event && to_string(@selected_id == @row_id.(row))}
          >
            <td
              :for={col <- @col}
              class={[col[:numeric] && "armature-numeric"]}
              tabindex={@grid && !(@select_event && col[:row_label]) && "-1"}
            >
              <%= if @select_event && col[:row_label] do %>
                <Atoms.button
                  variant="secondary"
                  phx-click={@select_event}
                  phx-value-id={@row_id.(row)}
                  aria-controls={@inspector_id}
                >
                  {render_slot(col, row)}
                </Atoms.button>
              <% else %>
                {render_slot(col, row)}
              <% end %>
            </td>
          </tr>
        </tbody>
      </table>
    </div>
    """
  end

  @doc """
  A modal dialog for a short task, such as a small form, following the ARIA
  modal dialog pattern.

  `title` names the dialog in its title bar, beside a Close `icon_button`
  named by `close_label` that sends `on_close` (an event name or a `JS`
  command). The content follows, and the optional `actions` slot holds the
  buttons that finish the task. The caller owns `open`; `on_close` should set
  it to false.

  The `ArmatureDialog` hook shows the native `<dialog>` as a modal, so the
  rest of the page is inert. Focus goes to the element whose id is
  `initial_focus`, else to the first focusable element after the title bar,
  else to Close. Tab wraps inside the dialog, and Escape sends `on_close`.
  When `open` becomes false, focus returns to the element that had it when
  the dialog opened, or, if that element is gone, to `return_focus`.
  """
  attr(:id, :string, required: true)
  attr(:open, :boolean, default: false)
  attr(:title, :string, required: true)
  attr(:on_close, :any, required: true)
  attr(:close_label, :string, default: "Close")
  attr(:initial_focus, :string, default: nil)
  attr(:return_focus, :string, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)
  slot(:actions)

  def dialog(assigns) do
    ~H"""
    <.dialog_frame {assigns} sheet={false} modal={true} />
    """
  end

  @doc """
  A dialog anchored to the inline-end edge, for the details of one thing.

  It takes the attributes and slots of `dialog/1` and the same hook. Modal
  by default, it behaves as `dialog/1`. With `modal={false}` the page beside
  it stays usable, for a sheet that follows a selection in the page: opening
  does not move focus, Tab moves through the sheet in the page's order,
  Escape closes it while focus is in it, and closing returns focus to where
  it was when the sheet opened only if focus was in the sheet.
  """
  attr(:id, :string, required: true)
  attr(:open, :boolean, default: false)
  attr(:modal, :boolean, default: true)
  attr(:title, :string, required: true)
  attr(:on_close, :any, required: true)
  attr(:close_label, :string, default: "Close")
  attr(:initial_focus, :string, default: nil)
  attr(:return_focus, :string, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)
  slot(:actions)

  def sheet(assigns) do
    ~H"""
    <.dialog_frame {assigns} sheet={true} />
    """
  end

  defp dialog_frame(assigns) do
    ~H"""
    <dialog
      id={@id}
      class={["armature-dialog", @sheet && "armature-sheet"]}
      aria-labelledby={"#{@id}-title"}
      data-armature-open={to_string(@open)}
      data-armature-modal={to_string(@modal)}
      data-armature-initial-focus={@initial_focus}
      data-armature-return-focus={@return_focus}
      phx-hook="ArmatureDialog"
      phx-mounted={JS.ignore_attributes(["open"])}
      {@rest}
    >
      <div class={["armature-dialog-header"]}>
        <h2 id={"#{@id}-title"} class={["armature-dialog-title"]}>{@title}</h2>
        <Molecules.icon_button
          id={"#{@id}-close"}
          icon="x"
          label={@close_label}
          phx-click={@on_close}
          data-armature-dismiss
        />
      </div>
      <div class={["armature-dialog-body"]}>{render_slot(@inner_block)}</div>
      <div :if={@actions != []} class={["armature-dialog-actions"]}>{render_slot(@actions)}</div>
    </dialog>
    """
  end

  @doc """
  A stack of toasts for the Phoenix flash, at the top inline-end corner of
  the viewport.

  Pass the LiveView's `flash`. Its `info`, `success`, `warning` and `error`
  keys each become a toast showing the message as a `notice` of the same
  tone (info uses the neutral tone), with a dismiss `icon_button` named by
  `dismiss_label`. Other keys are not shown. Errors sit in an assertive alert
  region and the other kinds in a polite status region; both regions are
  always present, so a new toast is announced. A connection toast, worded by
  `connection_title` and `connection_label`, shows while LiveView is
  disconnected after a client or server error.

  A toast never takes focus. Dismissing it sends `clear_event` (default
  `"lv:clear-flash"`, which clears the key from the LiveView's flash) with
  the key, and hides it. Register the `ArmatureToasts` hook from
  `armature-toasts.js`: it dismisses every toast but an error after
  `timeout` milliseconds, pausing while the pointer is over the toast or
  focus is in it, and returns focus to where it was before it entered the
  stack when a person dismisses a toast from its button. Render one
  `toast_group` in the application's layout, in place of `flash_group`.
  """
  attr(:id, :string, default: "toasts")
  attr(:flash, :map, required: true)
  attr(:clear_event, :string, default: "lv:clear-flash")
  attr(:timeout, :integer, default: 8000)
  attr(:dismiss_label, :string, default: "Dismiss")
  attr(:connection_title, :string, default: "Connection lost")
  attr(:connection_label, :string, default: "Reconnecting…")

  def toast_group(assigns) do
    ~H"""
    <div
      id={@id}
      class={["armature-toasts"]}
      phx-hook="ArmatureToasts"
      data-armature-timeout={@timeout}
      data-armature-clear-event={@clear_event}
    >
      <div id={"#{@id}-alerts"} class={["armature-toast-region"]} role="alert">
        <div
          id={"#{@id}-connection"}
          class={["armature-toast"]}
          hidden
          phx-disconnected={
            JS.remove_attribute("hidden",
              to: ".phx-client-error ##{@id}-connection, .phx-server-error ##{@id}-connection"
            )
          }
          phx-connected={JS.set_attribute({"hidden", ""}, to: "##{@id}-connection")}
        >
          <Molecules.notice id={"#{@id}-connection-notice"} tone="warning" title={@connection_title}>
            {@connection_label}
          </Molecules.notice>
        </div>
        <.toast
          :for={kind <- ~w(error)}
          :if={message = Phoenix.Flash.get(@flash, kind)}
          group={@id}
          kind={kind}
          message={message}
          clear_event={@clear_event}
          dismiss_label={@dismiss_label}
        />
      </div>
      <div id={"#{@id}-statuses"} class={["armature-toast-region"]} role="status">
        <.toast
          :for={kind <- ~w(warning success info)}
          :if={message = Phoenix.Flash.get(@flash, kind)}
          group={@id}
          kind={kind}
          message={message}
          clear_event={@clear_event}
          dismiss_label={@dismiss_label}
        />
      </div>
    </div>
    """
  end

  attr(:group, :string, required: true)
  attr(:kind, :string, required: true)
  attr(:message, :string, required: true)
  attr(:clear_event, :string, required: true)
  attr(:dismiss_label, :string, required: true)

  defp toast(assigns) do
    assigns = assign(assigns, :toast_id, "#{assigns.group}-#{assigns.kind}")

    ~H"""
    <div
      id={@toast_id}
      class={["armature-toast"]}
      data-armature-toast={@kind}
      data-armature-sticky={@kind == "error"}
    >
      <Molecules.notice id={"#{@toast_id}-notice"} tone={toast_tone(@kind)}>
        {@message}
      </Molecules.notice>
      <Molecules.icon_button
        id={"#{@toast_id}-dismiss"}
        icon="x"
        label={@dismiss_label}
        phx-click={JS.push(@clear_event, value: %{key: @kind}) |> JS.hide(to: "##{@toast_id}")}
      />
    </div>
    """
  end

  defp toast_tone("info"), do: "neutral"
  defp toast_tone(kind), do: kind

  @doc "A complementary landmark named by its heading. Link to its id to skip to details; never a live region."
  attr(:id, :string, required: true)
  attr(:title, :string, required: true)
  slot(:inner_block, required: true)

  def inspector(assigns) do
    ~H"""
    <aside id={@id} class={["armature-inspector"]} aria-labelledby={@id <> "-heading"} tabindex="-1">
      <h2 id={@id <> "-heading"}>{@title}</h2>
      {render_slot(@inner_block)}
    </aside>
    """
  end

  attr(:items, :list, required: true)

  defp nav_links(assigns) do
    ~H"""
    <Atoms.link
      :for={item <- @items}
      id={Map.get(item, :id)}
      href={Map.get(item, :href)}
      patch={Map.get(item, :patch)}
      navigate={Map.get(item, :navigate)}
      aria-current={if Map.get(item, :current), do: "page"}
    >
      {item.label}
    </Atoms.link>
    """
  end

  defp default_sort_label(label), do: "Sort by #{label}"

  # A table people sort or select from is a grid with one tab stop; a table
  # that only shows data stays a plain table, read with the screen reader's
  # own table commands.
  defp grid?(%{select_event: select_event}) when not is_nil(select_event), do: true
  defp grid?(%{sort_event: nil}), do: false
  defp grid?(assigns), do: Enum.any?(assigns.col, & &1[:sort_key])

  defp sort_icon(false, _direction), do: "arrow-up-down"
  defp sort_icon(true, "asc"), do: "arrow-up"
  defp sort_icon(true, "desc"), do: "arrow-down"

  defp picker_options(groups) do
    Enum.map(groups, fn group ->
      {group.label, Enum.map(group.items, &{&1.label, destination(&1)})}
    end)
  end

  defp current_destination(groups) do
    groups
    |> Enum.flat_map(& &1.items)
    |> Enum.find_value(&(Map.get(&1, :current) && destination(&1)))
  end

  defp destination(item) do
    Map.get(item, :patch) || Map.get(item, :navigate) || Map.get(item, :href)
  end

  # Selection needs an identifier per row; plain tables only need distinct DOM
  # ids, so rows without one fall back to their position in this render.
  # Each row becomes {dom_id, row}, the shape a stream's rows already have, so
  # one comprehension renders both. A stream must reach it unconsumed.
  defp assign_row_identity(%{rows: %LiveStream{}, row_id: nil} = assigns),
    do: assigns |> assign(:row_id, &row_id/1) |> assign_row_identity()

  defp assign_row_identity(%{rows: %LiveStream{}} = assigns),
    do: assign(assigns, stream?: true, entries: assigns.rows)

  defp assign_row_identity(%{row_id: row_id} = assigns) when is_function(row_id, 1),
    do: assign_entries(assigns, fn row, _index -> row_id.(row) end)

  defp assign_row_identity(assigns) do
    cond do
      Enum.all?(assigns.rows, &(is_map(&1) and Map.has_key?(&1, :id))) ->
        assigns
        |> assign(:row_id, &row_id/1)
        |> assign_entries(fn row, _index -> row.id end)

      assigns.select_event ->
        raise ArgumentError,
              "selectable tables need a row identifier: pass row_id, or give every row an :id"

      true ->
        assign_entries(assigns, fn _row, index -> "row-#{index}" end)
    end
  end

  defp row_id(row), do: row.id

  defp assign_entries(assigns, row_key) do
    entries =
      Enum.with_index(assigns.rows, fn row, index ->
        {assigns.id <> "-" <> to_string(row_key.(row, index)), row}
      end)

    assign(assigns, stream?: false, entries: entries)
  end

  # The words, or the caller's empty content, for a table with no rows.
  attr(:id, :string, required: true)
  attr(:label, :string, required: true)
  attr(:empty, :list, required: true)

  defp table_empty(assigns) do
    ~H"""
    <p :if={@empty == []} id={@id <> "-empty"} class={["armature-table-empty"]}>{@label}</p>
    {render_slot(@empty)}
    """
  end

  defp validate_selectable_columns!(%{select_event: nil}), do: :ok

  defp validate_selectable_columns!(assigns) do
    if Enum.count(assigns.col, & &1[:row_label]) != 1 do
      raise ArgumentError, "selectable tables require exactly one row_label column"
    end

    if Enum.any?(assigns.col, & &1[:interactive]) do
      raise ArgumentError,
            "selectable rows allow only the row-label button; use a non-selectable table for actions"
    end
  end

  defp sort_description("asc"), do: "ascending"
  defp sort_description("desc"), do: "descending"
end
