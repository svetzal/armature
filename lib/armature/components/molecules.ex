defmodule Armature.Components.Molecules do
  @moduledoc """
  Baseline molecules: small groups of atoms and layouts with one job each,
  such as a labelled field, a notice or paging controls.
  """
  use Phoenix.Component

  alias Armature.Components.Attributes
  alias Armature.Components.Molecules

  @tones Attributes.tones()
  @button_types Attributes.button_types()
  @button_variants Attributes.button_variants()
  @themes Armature.Components.themes()

  # field/1 declares `multiple` itself, so it is not forwarded through `rest`.
  @field_attributes Attributes.controls() -- ~w(multiple)
  @form_field_attributes Attributes.form_field()
  @paging_attributes Attributes.paging()
  @toolbar_attributes Attributes.toolbar()

  @doc """
  A page's h1 with an optional contextual eyebrow, description and actions or status.
  `description` is a muted sentence below the title that says what the page
  is for. Supply a unique `id` as the skip-link target. `rest` forwards focus commands
  to the focusable heading, so consumers can recover focus after navigation.
  """
  attr(:id, :string, required: true)
  attr(:title, :string, required: true)
  attr(:eyebrow, :string, default: nil)
  attr(:description, :string, default: nil)
  attr(:rest, :global)
  slot(:actions)

  def page_heading(assigns), do: Molecules.Headings.page_heading(assigns)

  @doc """
  A three-way System/Light/Dark pill toggle built from native radios.

  A fieldset whose legend carries `label` (default "Theme") groups three
  radios named `theme` with the values `"auto"`, `"light"` and `"dark"`. Each
  choice shows an icon (a monitor, a sun, a moon) and has a name in words.
  The names are the caller's: `auto_label`, `light_label` and `dark_label`
  (default "System", "Light" and "Dark"). The choices sit in a rounded track. The radio
  that matches `value` is checked, and its choice is a raised thumb: a paper
  surface inside a control border, with a soft shadow and an ink icon.
  Native radios give one tab stop and arrow-key movement. The legend is
  visually hidden unless `label_visible` is true; it still names the group
  for assistive technology.

  In a LiveView, `event` receives `%{"theme" => value}` on change and submit,
  and the consumer applies its chosen theme. `"auto"` follows the system
  preference: the consumer removes the theme attribute to inherit its tokens
  without overwriting them. On a page without a LiveView socket, omit `event`
  and load `armature-theme.js`: it finds the form by its
  `data-armature-theme-switch` attribute, applies and remembers the choice on
  the document element and announces whichever name is rendered. The script leaves alone any switch
  inside a LiveView.
  """
  attr(:id, :string, required: true)
  attr(:value, :string, default: "auto", values: @themes)
  attr(:label, :string, default: "Theme")
  attr(:label_visible, :boolean, default: false)
  attr(:auto_label, :string, default: "System")
  attr(:light_label, :string, default: "Light")
  attr(:dark_label, :string, default: "Dark")
  attr(:event, :string, default: nil)
  slot(:inner_block)

  def theme_switch(assigns), do: Molecules.Choices.theme_switch(assigns)

  @doc """
  One choice among short text options. Pass `{label, value}` pairs with
  distinct string values and set `value` to the current choice. The hidden
  legend names the group. Native radios provide one Tab stop, arrow-key
  selection and Space. Set `disabled` to lock the whole group.

  The enclosing form receives the selected value under `name` on change.
  """
  attr(:id, :string, required: true)
  attr(:label, :string, required: true)
  attr(:name, :string, required: true)
  attr(:options, :list, required: true)
  attr(:value, :string, required: true)
  attr(:disabled, :boolean, default: false)

  def segmented_control(assigns), do: Molecules.Choices.segmented_control(assigns)

  @doc """
  A visible label, native control, hint and validation messages bound by stable ids.

  Use `field={@form[:name]}` or supply `id`, `name` and `value`. FormField errors
  appear only after Phoenix considers the input used. `translate_error` accepts
  each FormField error tuple and returns text; the default uses its message.
  Plain `errors` are already translated strings. `type` selects an input type,
  `select` or `textarea`. `type="switch"` is a checkbox with the switch role,
  for a setting that applies at once; it submits like a checkbox. Multiple selects append `[]` to FormField names.
  Caller `aria-describedby` ids are preserved; their elements belong to the caller.
  The optional `trailing` slot puts controls in a row after an input, such as
  the calendar button of `Armature.Components.Organisms.date_picker/1`; it
  applies to the input types, not to select, textarea, checkbox or switch.

  `type="range"` is a slider: the APG Slider on a native range input, with
  `min`, `max` and `step` (default 0, 100 and 1). The label row shows the
  value followed by `unit`, such as `"%"` or `" km"`, which is also the
  slider's value text. Register the `ArmatureSlider` hook from
  `armature-slider.js`: it moves the filled track and the value words with
  the thumb, and makes the keys the same in every browser. Right and Up
  increase the value by a step, Left and Down decrease it; in a
  right-to-left page Left increases it. Page Up and Page Down move a tenth of
  the range, Home and End go to the ends. Without the hook the native keys
  apply and the fill and value words change when the server renders.
  """
  for {name, type, opts} <- @form_field_attributes, do: attr(name, type, opts)
  attr(:type, :string, default: "text")
  attr(:hint, :string, default: nil)
  attr(:options, :list, default: [])
  attr(:prompt, :string, default: nil)
  attr(:multiple, :boolean, default: false)
  attr(:unit, :string, default: "")

  attr(:rest, :global, include: @field_attributes)
  slot(:trailing)

  def field(assigns), do: Molecules.Fields.field(assigns)

  @doc """
  A breadcrumb trail: the pages above the current one, then the current page.

  Give one `item` per page, from the top page to the current one. Each item
  but the last is a link to its page, through `navigate`, `patch` or `href`.
  The last item is the current page: plain text with `aria-current="page"`,
  never a link, so its destination attributes are ignored. A chevron hidden
  from assistive technology separates the items. `label` names the
  navigation landmark. On a narrow screen the trail wraps between items.
  """
  attr(:label, :string, default: "Breadcrumb")
  attr(:rest, :global)

  slot :item, required: true do
    attr(:navigate, :string)
    attr(:patch, :string)
    attr(:href, :any)
  end

  def breadcrumb(assigns), do: Molecules.Headings.breadcrumb(assigns)

  @doc """
  A disclosure: a button that shows or hides the content below it.

  `label` is the button's words. `open` shows the content, which the
  application owns, so a redraw never closes it; closed content is not
  rendered. Enter, Space or a click sends `event` with `%{"id" => id}`;
  handle it by flipping `open`. The content is indented to the button's
  words and has the id `<id>-content`; the button has `<id>-button`. An
  accordion is a stack of collapsibles, each its own Tab stop.
  """
  attr(:id, :string, required: true)
  attr(:label, :string, required: true)
  attr(:open, :boolean, default: false)
  attr(:event, :any, required: true)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  def collapsible(assigns), do: Molecules.Collapsible.collapsible(assigns)

  @doc """
  A fieldset of native radios with a visible legend, hint and validation
  messages, for a choice of one among a few options.

  Use `field={@form[:name]}` or supply `id`, `name` and `value`. `label` is the
  legend that names the group. `options` are `{label, value}` pairs, or
  keyword lists with `:key`, `:value`, `:disabled` and `:description`, as
  Phoenix's `options_for_select/2` takes them. A `:description` is one line
  under the label that explains the choice; it describes its radio. The
  radio whose value matches `value` is checked.

  `layout="cards"` draws each option as a card holding its radio, label and
  description, in equal columns that stack on a narrow row; a click anywhere
  on a card checks its radio. The default, `"list"`, stands one radio per
  row. The hint and errors describe the group, and every radio is invalid
  while errors show. `translate_error` and `aria-describedby` work as in
  `field/1`; `disabled` on the group disables every radio.

  Native radios give the APG radio group keys: the group is one Tab stop on
  the checked radio, and the arrow keys move, check and wrap.
  """
  for {name, type, opts} <- @form_field_attributes, do: attr(name, type, opts)
  attr(:options, :list, required: true)
  attr(:layout, :string, default: "list", values: ~w(list cards))
  attr(:hint, :string, default: nil)
  attr(:rest, :global, include: ~w(disabled form required))

  def radio_group(assigns), do: Molecules.Fields.radio_group(assigns)

  @doc """
  Feedback with optional title and actions. Set `result` for a reported result:
  non-error results use a polite status region and errors use an alert. Static
  information has no live-region role, including static error guidance.

  A success, warning or error notice shows its tone as an icon (circle-check,
  triangle-alert or circle-alert) and starts with its tone in words for
  assistive technology, titled or not, so the tone is never shown by colour
  alone. The words are `tone_text`, by default "Success", "Warning" or
  "Error". A neutral notice has neither.
  """
  attr(:id, :string, required: true)
  attr(:tone, :string, default: "neutral", values: @tones)
  attr(:result, :boolean, default: false)
  attr(:title, :string, default: nil)
  attr(:tone_text, :string, default: nil, doc: "the tone in words for assistive technology")
  slot(:inner_block, required: true)
  slot(:actions)

  def notice(assigns), do: Molecules.Feedback.notice(assigns)

  @doc """
  A modal question that asks a person to confirm an action, following the
  ARIA alert dialog pattern.

  `title` asks the question and names the dialog; the content explains what
  will happen and describes it. Cancel comes first and takes focus when the
  dialog opens, because it is the least destructive action. `on_confirm` and
  `on_cancel` are the buttons' `phx-click` (an event name or a `JS` command);
  `confirm_label` names the action, such as "Remove", and `cancel_label`
  defaults to "Cancel". `tone="error"` gives Confirm the error tone for a
  destructive action.

  The caller owns `open`. The dialog is a native `<dialog>` that the
  `ArmatureDialog` hook shows as a modal, so the rest of the page is inert
  while it is open. Escape runs `on_cancel`. When `open` becomes false the
  hook closes the dialog and returns focus to the element that had it when the
  dialog opened; if that element is gone, as after a removal, focus goes to
  the element whose id is `return_focus`.
  """
  attr(:id, :string, required: true)
  attr(:open, :boolean, default: false)
  attr(:title, :string, required: true)
  attr(:confirm_label, :string, required: true)
  attr(:cancel_label, :string, default: "Cancel")
  attr(:on_confirm, :any, required: true)
  attr(:on_cancel, :any, required: true)
  attr(:tone, :string, default: "neutral", values: ~w(neutral error))
  attr(:return_focus, :string, default: nil)
  slot(:inner_block, required: true)

  def confirm_dialog(assigns), do: Molecules.Feedback.confirm_dialog(assigns)

  @doc """
  What an empty list, panel or inspector means, in words, with an optional way forward.

  `title` says what is missing and the content explains why, or what would put
  something here. The title is optional: without it, the content stands alone
  as the one message, in the ink colour. Neither is a heading, so the empty
  state never changes the page's heading outline. The `actions` slot holds
  the controls that move on, such as a button that clears a search. The empty state is not a live region: the
  change that emptied the region announces itself, for example through a
  result count. It has no surface or border of its own, so it sits inside the
  region that holds it. `rest` forwards attributes such as LiveView bindings
  to its outer element.
  """
  attr(:id, :string, default: nil)
  attr(:title, :string, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)
  slot(:actions)

  def empty_state(assigns), do: Molecules.Feedback.empty_state(assigns)

  @doc """
  One selectable row of a list: a single-select listbox `option`.

  Place rows in a `ul` with `role="listbox"`, a unique `id`, an accessible
  name and `phx-hook="ArmatureList"`. The content is the row's label and its
  accessible name; the optional `secondary` slot is a muted second line that
  describes it. `selected` sets `aria-selected` and shows the selected-row
  surface and marker bar that selected `data_table/1` rows use. A click, or
  Enter, sends `%{"id" => value}` to `select_event`. The row is a Tab stop
  on its own; the `ArmatureList` hook on the listbox makes the list one tab
  stop where Up, Down, Home and End move and select. The caller owns the
  selection and sends it back on each render.
  """
  attr(:id, :string, required: true)
  attr(:value, :any, required: true)
  attr(:select_event, :string, required: true)
  attr(:selected, :boolean, default: false)
  attr(:rest, :global)
  slot(:inner_block, required: true)
  slot(:secondary)

  def list_row(assigns), do: Molecules.Records.list_row(assigns)

  @doc "A description list of labelled facts. Values may contain lower-level components."
  slot :fact, required: true do
    attr(:label, :string, required: true)
  end

  def facts(assigns), do: Molecules.Records.facts(assigns)

  @doc """
  A labelled search form, polite atomic result count and optional caller actions. Sends query.

  The words are the caller's: `search_label` labels the search (default
  "Search records"), `clear_label` names the clear button (default "Clear
  search"), and `count_label` is a function from `total` to the count text
  (default "1,234 results"), so a translation controls the word order.

  Set `search_debounce` in milliseconds to delay changes until typing pauses.
  The default is immediate. The optional `search_placeholder` and
  `search_maxlength` go on the native input.

  The clear button appears while `query` is not empty. Register the
  `ArmatureSearch` hook from `armature-search.js`: after a person presses
  the clear button, or another button whose `data-clears` names the search
  input's id, it moves focus to the emptied search input, so clearing never
  leaves focus on the page body. A query emptied any other way leaves focus
  where it is.
  """
  attr(:id, :string, required: true)
  for {name, type, opts} <- @toolbar_attributes, do: attr(name, type, opts)
  attr(:search_event, :string, required: true)
  attr(:total, :integer, required: true)
  slot(:actions)

  def table_toolbar(assigns), do: Molecules.Tables.table_toolbar(assigns)

  @doc """
  A square, icon-only native button with a required name.

  `label` names the button for assistive technology, as visually hidden text
  inside it, and is also its native `title`. Show a vendored glyph with
  `icon` (one of `Armature.Icons.names/0`) or put your own inline SVG in the
  slot. `variant` is `"secondary"` (the default, a paper surface) or
  `"primary"` (an accent fill), as for `Armature.Components.Atoms.button/1`.
  Set `pressed` to `true` or `false` to make a toggle: it renders `aria-pressed`, and a pressed button
  shows a selected surface with a marker bar along its lower edge, so the
  state does not rest on colour. Leave `pressed` unset for an ordinary action.
  The button is square: one compact control tall on a fine pointer, and at
  least 44px under a coarse pointer or a narrow viewport.
  """
  attr(:label, :string, required: true)
  attr(:icon, :string, default: nil, values: [nil | Armature.Icons.names()])
  attr(:type, :string, default: "button", values: @button_types)
  attr(:variant, :string, default: "secondary", values: @button_variants)
  attr(:disabled, :boolean, default: false)
  attr(:pressed, :boolean, default: nil)
  attr(:rest, :global, include: ~w(form name value popovertarget))
  slot(:inner_block)

  def icon_button(assigns), do: Molecules.Buttons.icon_button(assigns)

  @doc """
  A technical value shown exactly, such as a record ID, a commit SHA, a
  digest or an address, in the monospace face. It wraps anywhere, so it
  never makes its container wider.

  Set `copy` for a copy button after it, named `copy_text` with `label`, the
  application's name for what it copies, in place of `%{label}`: "Copy
  commit SHA". A copy needs an `id` and the `ArmatureCopy` hook. The hook
  writes `value` to the clipboard and says "Copied" (`copied_text`) in a
  polite status after the button. When the clipboard is unavailable or
  refuses, it says `failed_text` ("Could not copy. Select the text to copy
  it.") and selects the identifier's text. The words clear after 4 seconds.
  """
  attr(:value, :string, required: true)
  attr(:copy, :boolean, default: false)
  attr(:id, :string, default: nil)
  attr(:label, :string, default: nil)
  attr(:copy_text, :string, default: "Copy %{label}")
  attr(:copied_text, :string, default: "Copied")
  attr(:failed_text, :string, default: "Could not copy. Select the text to copy it.")
  attr(:rest, :global)

  def identifier(assigns), do: Molecules.Buttons.identifier(assigns)

  @doc """
  A named group of controls with one tab stop, following the ARIA toolbar pattern.

  Each `group` slot holds related controls, such as `icon_button/1` and
  `Armature.Components.Atoms.button/1`; a separator divides one group from
  the next. A group with a `label` is a named `role="group"`. `label` names the toolbar, and
  `orientation` (`"horizontal"` or `"vertical"`) sets `aria-orientation` and
  the arrangement.

  The markup works on its own: every control is a native element reachable
  with Tab. Register the `ArmatureToolbar` hook from `armature-toolbar.js` in
  your LiveSocket to make the toolbar one tab stop. The hook gives the
  controls a roving tabindex: the arrow keys along the orientation move
  between enabled controls and wrap, Home and End go to the first and last,
  and natively disabled controls are skipped. It keeps the tabindex right
  after every LiveView patch. The toolbar holds no application state: the
  caller owns what each control does and whether it is pressed or disabled.
  """
  attr(:id, :string, required: true)
  attr(:label, :string, required: true)
  attr(:orientation, :string, default: "horizontal", values: ~w(horizontal vertical))
  attr(:rest, :global)

  slot :group, required: true do
    attr(:label, :string)
  end

  def toolbar(assigns), do: Molecules.Toolbar.toolbar(assigns)

  @doc """
  Named page controls and a polite atomic range announcement. The caller owns page state.

  Send `page` to `page_event`. Use page 1 of 1 and range 0–0 for no results.
  Supplying `page_sizes` and `size_event` adds a labelled select sending `page_size`.

  The words are the caller's: `label` names the navigation (default "Table
  pages"), `previous_label` and `next_label` are the buttons' visible text and
  accessible names (default "Previous" and "Next"), and `page_size_label`
  labels the size select (default "Records per page"). `range_label` is a
  function from `first`, `last` and `total` to the range text (default
  "26–50 of 2,000"), so a translation controls word order and grouping. The
  buttons have the ids `<id>-previous` and `<id>-next`. At a boundary a button
  is `aria-disabled="true"` and sends no event, but stays focusable, so the
  button that took you to the first or last page keeps focus.
  """
  attr(:id, :string, required: true)
  for {name, type, opts} <- @paging_attributes, do: attr(name, type, opts)

  def pagination(assigns), do: Molecules.Tables.pagination(assigns)

  @doc "A record heading, optional context and status in words, and caller actions."
  attr(:id, :string, required: true)
  attr(:title, :string, required: true)
  attr(:context, :string, default: nil)
  attr(:status, :string, default: nil)
  slot(:actions)

  def record_header(assigns), do: Molecules.Headings.record_header(assigns)

  @doc """
  One message in a conversation: who said it, when, the words, and an
  optional status and note.

  `side` says whose the message is: `"start"` for someone other than the
  reader, `"end"` for the reader, and `"center"` for a marker, a quiet line
  about something that happened, such as a day or photos arriving. A start
  or end message is an article and needs `from`, the speaker in words; the
  side never says who spoke on its own. A marker has no speaker.

  `time` is the time in the application's words, and `datetime` the same
  time for machines, an ISO 8601 date and time such as
  `DateTime.to_iso8601(sent_at)`; give both or neither. They render as a
  `Armature.Components.Atoms.timestamp/1` with the application's words. `status` is a short state such as "Sending" or "Not sent", with
  `status_tone="error"` when it reports a failure; its words say what went
  wrong. The `note` slot sits under the words, for provenance or a control
  such as a retry button.

  Give plain words as `body`: they keep their own line breaks. The inner
  block is for words with markup, written on one line, since its line
  breaks show too.
  """
  attr(:side, :string, default: "start", values: ~w(start end center))
  attr(:from, :string, default: nil)
  attr(:time, :string, default: nil)
  attr(:datetime, :string, default: nil)
  attr(:body, :string, default: nil)
  attr(:status, :string, default: nil)
  attr(:status_tone, :string, default: "neutral", values: ~w(neutral error))
  attr(:rest, :global)
  slot(:inner_block)
  slot(:note)

  def message(assigns), do: Molecules.Message.message(assigns)

  @doc """
  The steps behind a reply, such as the tools an agent called and its
  reasoning: a disclosure, collapsed by default, that shows an ordered list
  of steps.

  `label` is the trace's words, which can say how far it has got, such as
  "Worked through 3 steps". `open` shows the steps; Enter, Space or a click
  on the button sends `event` with `%{"id" => id}`. The application owns
  `open`, so a redraw never closes it.

  Each `step` slot is one step, in the order given, with an `id`, a `title`
  and a `state`: `"running"`, `"done"` or `"error"`. The state shows as an
  icon (a turning ring while running) and words, `running_text`, `done_text`
  and `error_text`; a running step's words are a polite status. A step with
  content in its slot is a disclosure of its own: `open` on the step shows
  its details, and its button sends `step_event` with `%{"id" => step_id}`.
  A step without content is plain words.

  Put a trace in a message's `note` slot to show what went into a reply.
  """
  attr(:id, :string, required: true)
  attr(:label, :string, required: true)
  attr(:open, :boolean, default: false)
  attr(:event, :any, required: true)
  attr(:step_event, :any, default: nil)
  attr(:running_text, :string, default: "Running")
  attr(:done_text, :string, default: "Done")
  attr(:error_text, :string, default: "Failed")
  attr(:rest, :global)

  slot :step do
    attr(:id, :string, required: true)
    attr(:title, :string, required: true)
    attr(:state, :string, required: true, values: ~w(running done error))
    attr(:open, :boolean)
  end

  def trace(assigns), do: Molecules.Steps.trace(assigns)

  @doc """
  The stages of a piece of work, or of a flow a person moves through, as an
  ordered list named by `label`, each stage with its state in words.

  Each `step` slot has a `title` and a `state`:

    * `"waiting"`: not started, in `waiting_text` ("Not started").
    * `"current"`: the step the reader is on in a flow, its title
      emphasised, in `current_text` ("Current").
    * `"running"`: under way, with a turning ring, in `running_text`
      ("Running"); the words are a polite status, so a step that starts is
      announced.
    * `"done"`: finished, with a check, in `done_text` ("Done").
    * `"error"`: failed, with the circle-alert icon, in `error_text`
      ("Failed").

  The current step, or else the first running one, carries
  `aria-current="step"`. Content in a step's slot is its detail, such as
  why it failed or when it last changed. `numbered` shows each step's
  number. A step's `id` is optional. `trace/1` draws its steps the same
  way.

  A step's `state_text` says its state in its own words, such as "Waiting
  for attention", in place of the list's word for that state; the state
  still sets the icon, emphasis, colour, current step and polite status.
  A step with no `state` is an ordered stage only: it has no state words
  and no icon, keeps no space for them, and is never current. `state_text`
  needs a `state`.
  """
  attr(:id, :string, default: nil)
  attr(:label, :string, required: true)
  attr(:numbered, :boolean, default: false)
  attr(:waiting_text, :string, default: "Not started")
  attr(:current_text, :string, default: "Current")
  attr(:running_text, :string, default: "Running")
  attr(:done_text, :string, default: "Done")
  attr(:error_text, :string, default: "Failed")
  attr(:rest, :global)

  slot :step, required: true do
    attr(:id, :string)
    attr(:title, :string, required: true)
    attr(:state, :string, values: ~w(waiting current running done error))
    attr(:state_text, :string, doc: "the step's state in its own words")
  end

  def step_list(assigns), do: Molecules.Steps.step_list(assigns)

  @doc """
  A captioned table in a named scroll region. Supply headings in `head`
  and native tbody elements in the body. A present `empty` slot replaces
  the table. For streams, `stream_empty` accompanies the marker row used
  by `data_table`. Leave `grid` off for independent links and form fields.

      <.table_frame id="trees" caption="Trees">
        <:head><.table_heading label="Name" /></:head>
        <tbody><tr><td>Alder</td></tr></tbody>
      </.table_frame>
  """
  attr(:id, :string, required: true)
  attr(:caption, :string, required: true)
  attr(:caption_hidden, :boolean, default: false)
  attr(:striped, :boolean, default: true)
  attr(:density, :string, default: "default", values: ~w(default compact))
  attr(:grid, :boolean, default: false)
  slot(:head, required: true)
  slot(:empty)
  slot(:stream_empty)
  slot(:inner_block, required: true)

  def table_frame(assigns), do: Molecules.Tables.table_frame(assigns)

  @doc """
  A scoped column heading. Give both `sort_key` and `sort_event` for a
  button sending the key. Match `class` on the corresponding body cells
  when hiding a column. Grid headings participate in roving focus.
  """
  attr(:label, :string, required: true)
  attr(:numeric, :boolean, default: false)
  attr(:class, :any, default: nil)
  attr(:grid, :boolean, default: false)
  attr(:sort_event, :string, default: nil)
  attr(:sort_key, :string, default: nil)
  attr(:sort_by, :string, default: nil)
  attr(:sort_direction, :string, default: "asc", values: ~w(asc desc))
  attr(:sort_label, :any, default: nil)

  def table_heading(assigns), do: Molecules.Tables.table_heading(assigns)

  @doc """
  A full-width detail row immediately after its record. Point a disclosure
  at its id. A closed row remains a hidden target without rendering its
  contents. Omit both elements for records without access.

      <tr>
        <th scope="row">{@name}</th>
        <td>
          <.disclosure controls={@detail_id} expanded={@open}
            phx-click="toggle" phx-value-id={@id}>Notes for {@name}</.disclosure>
        </td>
      </tr>
      <.table_detail id={@detail_id} colspan={2} expanded={@open}>
        <.note_form record={@record} />
      </.table_detail>
  """
  attr(:id, :string, required: true)
  attr(:colspan, :integer, required: true)
  attr(:expanded, :boolean, required: true)
  slot(:inner_block, required: true)

  def table_detail(assigns), do: Molecules.Tables.table_detail(assigns)
end
