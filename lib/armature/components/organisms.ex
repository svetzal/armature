defmodule Armature.Components.Organisms do
  @moduledoc """
  Baseline organisms: complete regions such as navigation, panels, tables and
  inspectors, composed from atoms, layouts and molecules.
  """
  use Phoenix.Component

  alias Armature.Components.Attributes
  alias Armature.Components.Organisms
  alias Phoenix.LiveView.JS

  @column_attributes Attributes.columns()
  @ordering_attributes Attributes.ordering()
  @form_field_attributes Attributes.form_field()
  @calendar_attributes Attributes.calendar()
  @dialog_attributes Attributes.dialog()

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

  def side_nav(assigns), do: Organisms.Navigation.side_nav(assigns)

  @doc "A context band with an optional actions slot. The context is a visible brand path."
  attr(:context, :string, required: true)
  slot(:actions)

  def top_bar(assigns), do: Organisms.Navigation.top_bar(assigns)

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

  def grouped_nav(assigns), do: Organisms.Navigation.grouped_nav(assigns)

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

  def action_menu(assigns), do: Organisms.Menu.action_menu(assigns)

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

  def tabs(assigns), do: Organisms.Tabs.tabs(assigns)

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
  for {name, type, opts} <- @calendar_attributes, do: attr(name, type, opts)
  attr(:event, :string, default: nil)
  attr(:navigate_event, :string, required: true)
  attr(:rest, :global)

  def calendar(assigns), do: Organisms.Dates.calendar(assigns)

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
  for {name, type, opts} <- @form_field_attributes, do: attr(name, type, opts)
  attr(:selected_label, :string, default: nil)
  attr(:hint, :string, default: nil)
  attr(:options, :list, required: true)
  attr(:search_event, :string, required: true)
  attr(:no_matches_text, :string, default: "No matches")
  attr(:clear_label, :string, default: "Clear")
  attr(:results_text, :any, default: nil)
  attr(:rest, :global, include: ~w(disabled form readonly required placeholder))

  def combobox(assigns), do: Organisms.Combobox.combobox(assigns)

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

  def tree_view(assigns), do: Organisms.Trees.tree_view(assigns)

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

  def tree_grid(assigns), do: Organisms.Trees.tree_grid(assigns)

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

  def feed(assigns), do: Organisms.Feed.feed(assigns)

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

  def conversation(assigns), do: Organisms.Conversation.conversation(assigns)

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
  for {name, type, opts} <- @form_field_attributes, do: attr(name, type, opts)
  attr(:hint_text, :string, default: "Enter sends. Shift+Enter starts a new line.")
  attr(:send_text, :string, default: "Send")
  attr(:send_disabled, :boolean, default: false)
  attr(:rest, :global, include: ~w(autocomplete disabled maxlength placeholder required rows))

  def composer(assigns), do: Organisms.Conversation.composer(assigns)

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

  def attachments(assigns), do: Organisms.Files.attachments(assigns)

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

  def drop_zone(assigns), do: Organisms.Files.drop_zone(assigns)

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

  def reorderable_list(assigns), do: Organisms.ReorderableList.reorderable_list(assigns)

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
  for {name, type, opts} <- @form_field_attributes, do: attr(name, type, opts)
  attr(:hint, :string, default: nil)
  attr(:min, :string, default: nil)
  attr(:max, :string, default: nil)
  attr(:today, Date, required: true)
  attr(:month, Date, default: nil)
  attr(:navigate_event, :string, required: true)
  for {name, type, opts} <- @calendar_attributes, do: attr(name, type, opts)
  attr(:picker_label, :string, default: "Choose date")
  attr(:rest, :global, include: ~w(disabled form readonly required))

  def date_picker(assigns), do: Organisms.Dates.date_picker(assigns)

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

  def panel(assigns), do: Organisms.Regions.panel(assigns)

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

  def data_table(assigns), do: Organisms.DataTable.data_table(assigns)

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
  for {name, type, opts} <- @dialog_attributes, do: attr(name, type, opts)
  attr(:rest, :global)
  slot(:inner_block, required: true)
  slot(:actions)

  def dialog(assigns), do: Organisms.Dialogs.dialog(assigns)

  @doc """
  A dialog anchored to the inline-end edge, for the details of one thing.

  It takes the attributes and slots of `dialog/1` and the same hook. Modal
  by default, it behaves as `dialog/1`. With `modal={false}` the page beside
  it stays usable, for a sheet that follows a selection in the page: opening
  does not move focus, Tab moves through the sheet in the page's order,
  Escape closes it while focus is in it, and closing returns focus to where
  it was when the sheet opened only if focus was in the sheet.
  """
  for {name, type, opts} <- @dialog_attributes, do: attr(name, type, opts)
  attr(:modal, :boolean, default: true)
  attr(:rest, :global)
  slot(:inner_block, required: true)
  slot(:actions)

  def sheet(assigns), do: Organisms.Dialogs.sheet(assigns)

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

  def toast_group(assigns), do: Organisms.Toasts.toast_group(assigns)

  @doc "A complementary landmark named by its heading. Link to its id to skip to details; never a live region."
  attr(:id, :string, required: true)
  attr(:title, :string, required: true)
  slot(:inner_block, required: true)

  def inspector(assigns), do: Organisms.Regions.inspector(assigns)
end
