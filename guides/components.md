# Baseline components

Add `use Armature.Components` to consumer HTML helpers, then exclude the
built-in link with `import Phoenix.Component, except: [link: 1]`. It imports the
five level modules: `Armature.Components.Atoms`, `Layouts`, `Molecules`,
`Organisms` and `Templates`. Load the Armature stylesheet and override its
tokens in your own CSS. Components share light and dark token values.

## Keyboard

Every interactive component has the full keyboard model of its
[WAI-ARIA APG](https://www.w3.org/WAI/ARIA/apg/patterns/) pattern, and the
Playwright suite presses each key below in a real browser. A composite
widget is one Tab stop with arrow-key movement inside; its hook gives it that
(see [the toolbar hook](#the-toolbar-hook), [the list hook](#the-list-hook),
[the grid hook](#the-grid-hook), [the menu hook](#the-menu-hook) and
[the tabs hook](#the-tabs-hook) and [the calendar hook](#the-calendar-hook)); the
[date picker hook](#the-date-picker-hook) opens the calendar dialog, the
[dialog hook](#the-dialog-hook) makes `confirm_dialog` modal, and the
[toasts hook](#the-toasts-hook) times toasts, the
[date and time hook](#the-date-and-time-hook) mutes an empty date, time, or
date and time input, the [combobox hook](#the-combobox-hook) opens and
moves through the combobox's options, and the [tree hook](#the-tree-hook)
moves through, expands and selects a tree's nodes, and the
[treegrid hook](#the-treegrid-hook) does the same for a treegrid's rows and
cells, the [feed hook](#the-feed-hook) moves between a feed's articles
and asks for more, the [conversation hook](#the-conversation-hook)
keeps a conversation's newest message in view, the
[composer hook](#the-composer-hook) makes Enter send, and the
[attachments hook](#the-attachments-hook) keeps focus in place when a file
leaves, the [drop zone hook](#the-drop-zone-hook) shows that files dragged
over a drop zone will be added, the
[reorderable list hook](#the-reorderable-list-hook) moves an item by its
move button and announces each step, the [timestamp hook](#the-timestamp-hook)
keeps relative words current, and the [copy hook](#the-copy-hook) copies an
identifier. Without its hook each composite still
works with Tab, Enter and Space. armature-egui builds to the same keys.

| Component | Pattern | Keys |
| --- | --- | --- |
| `button`, `icon_button` | Button | Enter and Space activate. A `pressed` toggle reports `aria-pressed`. |
| `button` busy | Button, busy | Stays a Tab stop and keeps focus. Enter, Space and a click do nothing, and it submits no form. |
| `spinner` | Status | Not a Tab stop; no keys. |
| `link`, `side_nav`, `app_shell` skip link | Link | Enter follows. The skip link moves focus to the page heading. |
| `breadcrumb` | Breadcrumb | Each page above the current one is a link and a Tab stop, in order; Enter follows it. The current page is not a link and not a Tab stop. No arrow keys. |
| `input`, `textarea`, `field`, `table_toolbar` search | Native text field | Native editing. |
| `field` with `type="range"` | Slider | One Tab stop; a disabled slider is none. Right and Up increase by a step, Left and Down decrease; in a right-to-left page Left increases. Page Up and Page Down move a tenth of the range, and at least a step; Home and End go to the minimum and maximum. Every key stops at the ends. |
| `input`, `field` number, date, time and date and time (`datetime-local`) | Native number, date and time inputs | A number is one Tab stop; Up and Down step it. A date, time or date and time is one input whose parts Tab and Shift+Tab move between: a date and time has the date's parts, then the time's. Up and Down change the focused part and wrap it without carrying into the next part; digits fill it; Backspace empties it. |
| `field` checkbox | Checkbox | One Tab stop. Space checks and unchecks; a click on the label does too. |
| `radio_group` | Radio group (native) | One Tab stop, on the checked radio; with none checked, on the first (the last with Shift+Tab). Down and Right move to the next radio and check it, Up and Left to the previous; they wrap and skip a disabled radio. Space checks the focused radio when none is checked. |
| `field` switch | Switch | One Tab stop. Space turns it on and off; a click on the label does too. Enter does nothing. |
| `progress` | Progress bar (native) | Not a Tab stop; no keys. |
| `meter` | Meter (native) | Not a Tab stop; no keys. |
| `message` | None | Not a Tab stop; no keys. A control in its note is a Tab stop of its own. |
| `timestamp` | None | Not a Tab stop; no keys. |
| `identifier` | Button, for its copy button | Without copy, not a Tab stop. With copy, the button is one Tab stop; Enter and Space copy, and focus stays on the button. |
| `step_list` | None | Not interactive; no keys. |
| `trace` | Disclosure (Show/Hide), twice over | The trace's button is one Tab stop; while open, Tab moves on to each step's button, and into a step's details while it is open. Enter or Space shows or hides the steps or a step's details; focus stays on the button. No arrow keys. |
| `disclosure`, `collapsible` | Disclosure | One Tab stop. Enter and Space show or hide the content; focus stays on the button. While open, Tab moves into the content. Stacked as an accordion, each is its own Tab stop, with no arrow keys between them. |
| `select`, `pagination` page size | Native select | Native. The page size acts on change. |
| `grouped_nav` picker | Native select and button | The arrow keys change the select without navigating. Enter in the select, or Enter or Space on Go, opens the chosen page. Focus stays on the select or Go, as LiveView returns it after any form submit. |
| `segmented_control` | Radio group | Tab visits the checked choice. Arrow keys move and select, wrapping at each end. Space selects the focused choice. |
| `theme_switch` | Radio group | One Tab stop. The arrow keys move to the next or previous theme and choose it. |
| `action_menu` | Menu button | Enter, Space or Down on the trigger opens the menu on the first item; Up opens it on the last. Down and Up move and wrap; Home and End go to the first and last item; a character moves to the next item that starts with it. Enter and Space activate and close. Escape closes and returns focus to the trigger; Tab closes and moves on. A disabled item is reached and does nothing. |
| `dialog` | Dialog (modal) | Opening focuses `initial_focus`, else the first control after the title bar, else Close. Tab and Shift+Tab wrap. Escape closes. Closing returns focus to the opener, or to `return_focus` when the opener is gone. |
| `sheet` | Dialog (modal), or non-modal | Modal: as `dialog`. Non-modal: opening leaves focus where it is; Tab moves through the sheet in page order without wrapping; Escape closes it while focus is in it, and focus returns to the opener. |
| `confirm_dialog` | Alert dialog | Opening focuses Cancel. Tab and Shift+Tab move between the buttons and wrap. Escape cancels. Enter and Space activate. Closing returns focus to the opener, or to `return_focus` when the opener is gone. |
| `toast_group` | None (see the UX contract) | A toast never takes focus. Each dismiss button is a Tab stop; Enter and Space dismiss, and focus returns to where it was before it entered the stack. |
| `calendar` | Grid of the Date Picker Dialog | Three Tab stops: Previous month, Next month, then the grid, which is one stop on the selected day, else today, else the first enabled day. Left and Right move by day, Up and Down by week; Home and End go to the first and last day of the week; Page Up and Page Down move by month, and with Shift by year. Moving into another month shows it. Page Up and Page Down stop at the month of `min` or `max`, on that day; an arrow, Home or End that would leave for a month outside the bounds does nothing. Enter and Space choose; on a disabled day, which is reachable, they do nothing. Enter and Space on a month button show that month and keep focus; on a disabled month button, which is reachable, they do nothing. |
| `date_picker` | Date Picker Dialog | The date input keeps its native keys; the calendar button is the next Tab stop. Enter or Space on the button opens the dialog with focus on the input's date, else today. Inside, the calendar's keys, and Tab and Shift+Tab wrap. Enter or Space on a day fills the input, closes the dialog and returns focus to the button. Escape closes without a change and returns focus to the button; a click outside closes it. |
| `combobox` | Combobox, list autocomplete with manual selection | One Tab stop; focus stays in the input. Typing opens the popup and asks the application for options. Down and Up open the popup on the first or last option, then move and wrap; Alt+Down opens it with no option in visual focus, Alt+Up closes it. Enter chooses the option in visual focus and closes the popup; with none, it closes the popup; it never submits the form while the popup is open. Escape closes the popup, then empties the input and clears the choice. Home, End, Left and Right move the text cursor. Tab and Shift+Tab never choose: leaving puts back the chosen option's words, and an emptied input clears the choice. The clear button is not a Tab stop. |
| `tabs` | Tabs, manual activation | One Tab stop, on the selected tab. Left and Right (Up and Down when vertical) move focus and wrap; Home and End go to the first and last tab. Moving focus does not select; Enter and Space select. Tab moves into the panel, and Shift+Tab from the panel returns to the selected tab. |
| `tree_view` | Tree View, single-select or multi-select | One Tab stop, on the first visible selected node, else the first. Down and Up move between visible nodes without wrapping; Home and End go to the first and last. Right expands a collapsed parent, then moves to its first child; Left collapses an expanded parent, else moves to the parent. `*` expands the focused node's collapsed siblings. A character moves to the next node that starts with it, and wraps. Selection never follows focus. Single-select: Enter and Space select. Multi-select: Space and Enter select or unselect; Shift+Down and Shift+Up move and select or unselect; Shift+Space selects from the last node selected or unselected to the focused one; Ctrl+A selects every visible node, or unselects them all. |
| `tree_grid` | Treegrid, single-select on rows | One Tab stop, on the row or cell focused last, else the selected row, else the first. On a row: Down and Up move between visible rows without wrapping; Home and End, and Ctrl+Home and Ctrl+End, go to the first and last; Right expands a collapsed parent, else enters the first cell; Left collapses an expanded parent, else moves to the parent row. In a cell: the grid's keys, without selecting; Left in the first cell returns to the row. Enter and Space select the row; on a sort header they sort. Selection never follows focus. |
| `feed` | Feed | Not a composite: each article is a Tab stop, followed by the controls inside it. With focus on or in an article, Page Down and Page Up move to the next and previous article; past the last or first, when more can load, they ask for it and move focus when it arrives. Ctrl+End and Ctrl+Home move focus to the first focusable element after the feed and the last before it. A text area, text input, select or editable element inside an article keeps these keys. |
| `conversation` | The `log` role on a scroll region | The log is one Tab stop; the controls inside messages follow it, then the jump control when it shows. With focus on the log, Up and Down scroll by a line, Page Up, Page Down, Space and Shift+Space by a page, and Home and End go to the oldest and newest message. Enter or Space on the jump control goes to the newest and moves focus to the log. |
| `composer` | None | Enter, Ctrl+Enter and Cmd+Enter send; Shift+Enter and Alt+Enter start a new line. Enter belongs to an input method while it composes, and does nothing when the message is only spaces or Send is disabled. Tab moves from the text area to Send. |
| `attachments` | None | Each file's link and remove button are Tab stops in page order; the group is not. Enter opens a file's link; Enter or Space on a remove button removes the file, and focus moves to the same control on the file in its place. |
| `reorderable_list` | None (the APG has no drag and drop); move buttons are toggle buttons | Each move button is a Tab stop. Space or Enter picks its item up; Up and Down move it one place, Home and End to the top or bottom; Space or Enter drops it; Escape, or focus leaving the button, puts it back. Each step is announced. |
| `drop_zone` | None (native file input) | "Choose files" is one Tab stop; the zone is not. Enter or Space opens the system's file chooser. Dropping files is for a pointer only, and the control does everything a drop does. |
| `toolbar` | Toolbar | One Tab stop. Left and Right (Up and Down when vertical) move and wrap; Home and End go to the first and last control. |
| `pagination` | Buttons | Enter and Space on Previous and Next. A button at a boundary is `aria-disabled`: it stays a Tab stop and keeps focus, and Enter and Space do nothing. |
| `split` with a `resize_event` | Window Splitter | One Tab stop, between the regions. Left and Right move the separator one step toward the arrow, and stop at the minimum and maximum; Home and End go to the minimum and maximum. Up, Down, Page Up, Page Down and Enter do nothing. A drag moves it without moving focus. |
| `list_row`, `list_inspector` | Listbox, single select | One Tab stop. Up and Down move, Home and End go to the ends, no wrap. Selection follows focus; Enter and Space select. |
| `data_table` that sorts or selects, `table_inspector` | Data grid | One Tab stop. The arrow keys move cell by cell, no wrap; Home and End go along the row, Ctrl+Home and Ctrl+End to the first and last cell. Up and Down select the row in a selectable grid; Enter and Space select or sort. |
| `table_frame`, `table_heading`, `table_detail` | Native table with optional disclosures | Arrows scroll the focused region. Tab and Shift+Tab visit controls in reading order. Enter follows links. Enter and Space sort or toggle a disclosure. Fields keep native editing keys. |
| `data_table` that only shows data | Table | Not interactive. Its scroll region is a Tab stop, so the arrow keys scroll it. |
| `inspector`, `table_inspector`, `list_inspector` skip link | Link target | The skip link moves focus to the inspector. |

## Atoms

| Component | Uses | Purpose |
| --- | --- | --- |
| `eyebrow` | — | A contextual uppercase label. |
| `button` | — | A named native action. |
| `link` | — | A named navigation link. |
| `icon` | — | A decorative vendored glyph or consumer SVG. |
| `input` | — | A native single-line control. |
| `select` | — | A native option control. |
| `textarea` | — | A native multiline control. |
| `label` | — | A native label bound to its control. |
| `menu_item` | — | One action in a menu. |
| `tab` | — | One tab in a tab list. |
| `spinner` | — | A turning ring that says a region is loading. |
| `calendar_day` | — | One day in a calendar grid, or a day of an adjacent month. |
| `disclosure` | — | A button that shows or hides the content it controls. |
| `progress` | — | A labelled bar that shows determinate or indeterminate progress. |
| `meter` | — | A labelled bar that shows a value in a known range, with an optional tone. |
| `status` | — | A status expressed in words. |
| `timestamp` | — | A moment in words, absolute or relative, with the exact moment for machines. |

## Layouts

| Component | Uses | Purpose |
| --- | --- | --- |
| `stack` | — | Vertical rhythm. |
| `cluster` | — | A wrapping inline group. |
| `grid` | — | Responsive minimum-width columns. |
| `split` | — | Two regions that stack, with an optional separator that resizes them. |

## Molecules

| Component | Uses | Purpose |
| --- | --- | --- |
| `segmented_control` | `input` | One choice among short text options in a pill track. |
| `theme_switch` | `icon`, `input` | A segmented system, light or dark choice of native radios. |
| `page_heading` | `eyebrow`, `cluster` | A page heading with context and actions. |
| `field` | `label`, `input`, `select`, `textarea` | A labelled control with hint and validation. |
| `collapsible` | `disclosure` | A button that shows or hides the content below it. |
| `breadcrumb` | `link`, `icon` | A trail of links to the pages above the current one, then the current page. |
| `radio_group` | `input`, `label` | A labelled choice of one among a few options, with descriptions, a cards layout, hint and validation. |
| `facts` | — | Labelled record facts in a description list. |
| `notice` | `icon` | Static guidance or reported results with actions. |
| `message` | `timestamp` | One message in a conversation: who said it, when, the words and a status. |
| `trace` | `disclosure`, `spinner`, `icon` | The steps behind a reply, each with its state, collapsed by default. |
| `step_list` | `spinner`, `icon` | The stages of a piece of work or a flow, each with its state in words. |
| `confirm_dialog` | `button` | A modal question that confirms or cancels an action. |
| `empty_state` | — | What an empty region means, in words, with a way forward. |
| `table_frame` | — | A captioned table with a named scroll region. |
| `table_heading` | `button`, `icon` | A scoped column heading with optional sorting. |
| `table_detail` | — | A full-width row for independently disclosed content. |
| `table_toolbar` | `label`, `input`, `icon`, `button` | A labelled search and announced result count. |
| `icon_button` | `button`, `icon` | A named square action or toggle showing only an icon. |
| `identifier` | `button`, `icon` | A technical value shown exactly, wrapping anywhere, with an optional copy button. |
| `list_row` | — | One selectable row of a list, as a listbox option. |
| `toolbar` | — | A named group of controls with one tab stop and arrow-key movement. |
| `pagination` | `label`, `button`, `select` | Named paging controls and an announced range. |
| `record_header` | `status` | A record heading with context and actions. |

## Organisms

| Component | Uses | Purpose |
| --- | --- | --- |
| `panel` | `cluster` | A named content panel with heading and actions. |
| `grouped_nav` | `eyebrow`, `link`, `label`, `select`, `button` | Grouped navigation with a labelled narrow-screen picker. |
| `top_bar` | `cluster` | A context band with actions. |
| `side_nav` | `eyebrow`, `link` | Named section navigation with a brand and footnote. |
| `data_table` | `button`, `table_frame`, `table_heading` | A sortable native table with named record selection. |
| `action_menu` | `button`, `icon`, `icon_button`, `menu_item` | A button that opens a short menu of actions. |
| `dialog` | `icon_button` | A modal dialog for a short task. |
| `sheet` | `icon_button` | A dialog at the inline-end edge for the details of one thing. |
| `toast_group` | `notice`, `icon_button` | Phoenix flash messages as announced, dismissible toasts. |
| `calendar` | `calendar_day`, `icon_button` | A month grid for choosing a day, the month and day owned by the caller. |
| `date_picker` | `field`, `icon_button`, `calendar` | A native date field with a calendar button that opens a calendar dialog. |
| `combobox` | `field`, `icon_button` | A field that chooses one option from those the application filters as a person types. |
| `tree_view` | `icon` | A tree of nodes to move through, expand and select, single or multi-select. |
| `tree_grid` | `icon`, `table_heading` | A table whose rows form a tree, to expand, sort and select one row from. |
| `feed` | `spinner` | A scrolling list of articles that loads more at either end as a person reads. |
| `conversation` | `button`, `icon` | A log of messages that keeps the newest in view while the reader is at it. |
| `composer` | `field`, `button` | Where the reader writes their next message: a text area where Enter sends, and a send button. |
| `attachments` | `icon`, `progress`, `link`, `icon_button` | Files that go with a message or a form, each with its state and controls. |
| `reorderable_list` | `icon_button` | A list a person puts in order by dragging an item's move button or with the keys. |
| `drop_zone` | `icon` | Where a person drops files to upload, with a Choose files control for the keyboard. |
| `tabs` | `tab` | A tab list with one panel per tab, the selected tab owned by the caller. |
| `inspector` | — | A named complementary details landmark. |

## Templates

| Component | Uses | Purpose |
| --- | --- | --- |
| `app_shell` | `link`, `side_nav`, `top_bar`, `page_heading` | An application shell with skip navigation and a page heading. |
| `table_inspector` | `link`, `button`, `split`, `table_toolbar`, `data_table`, `pagination`, `inspector`, `empty_state` | A complete table and supporting details workflow. |
| `list_inspector` | `link`, `button`, `split`, `table_toolbar`, `list_row`, `inspector`, `empty_state` | A searchable list beside the selected record's details. |

Tables are checked against `Armature.UI.Registry` by the test suite.

## Application shell

`app_shell` composes `side_nav`, `top_bar` and `page_heading`. Its first link
skips to the unique, focusable `heading_id`; the main landmark is named by that
heading. The skip link is a plain `href` fragment and the h1 has
`tabindex="-1"`, so it moves focus without JavaScript; its LiveView
`JS.focus` command is an enhancement. The skip link reads `skip_label`
(default "Skip to main content"). Set `title` and `subtitle` for your application's brand, `nav_label`
to name the rail's navigation (default "Main") and `section_label` for an
optional caption above its links. The brand and caption render only when you
give them. Navigation items have
`:label`, one of `:href`, `:patch` or `:navigate`, and optional `:id` and `:current`.
Set `home_patch` to make the wordmark a patch link back to your index.
Its accessible name is `home_label` (default: the title followed by " home").
The optional `mark` slot puts a logo or symbol (an `<img>` or inline SVG)
before the title, on the same row and inside its link. It renders only with a
title and is hidden from assistive technology, because the title names the
brand. Its height is `--armature-brand-mark-size`; its width follows the
image's aspect ratio. In the narrow rail the title steps down to three
quarters of `--armature-text-brand`, so a one-word title fits; it wraps only
between words.
Current links announce `aria-current="page"` and use weight as well as colour.
The caller owns URLs, selection and events. `heading_rest` forwards focus
commands to the h1. Optional `footnote`, `top_actions` and `heading_actions`
slots supply supporting content and named controls.

```heex
<.app_shell id="library" title="Library" context="Library / Overview"
  heading="Overview" heading_id="overview" eyebrow="Library / Overview"
  items={[%{label: "Overview", patch: "/overview", current: true}]}>
  <:top_actions><.theme_switch id="theme" value={@theme} event="theme" /></:top_actions>
  <:footnote>Example content</:footnote>
  <.grid>
    <.panel id="summary" heading="Summary"><p>Content</p></.panel>
    <.panel id="details" heading="Details"><p>Supporting content</p></.panel>
  </.grid>
</.app_shell>
```

`side_nav` names its navigation with `label` (default "Main"); give each
further navigation on a page its own name. Its `title`, `subtitle`,
`section_label` and `mark` are optional and render nothing when omitted.
`top_bar` carries a visible `context` and optional `actions`. `page_heading`
uses an h1 and optional `eyebrow`, `description` and `actions`; `eyebrow`
alone adds context, not a heading. `description` is a muted sentence below
the title (`--armature-text-base` in `--armature-muted`, `--armature-space-2`
above it) that says what the page is for. `panel` names a region with its h2 and optional `actions`.
Express empty, loading, error and invalid content through notices or status
text in the content slot. Arrange panels with `grid`; they stack as space runs out.

`grouped_nav` takes `groups` of `%{label: text, items: items}` using the same
item contract. Its `label` names both the wide navigation and the narrow native
select. The select's empty option reads `prompt` (default "Choose a
destination"), its description reads `hint` (default "Choose a page, then
Go.") and its submit button reads `go_label` (default "Go"). Pass your own
words, or translations, there. The picker sends `destination` on `event`
when the person presses Go, or Enter in the select. Changing the select
does not navigate on its own: on Windows the arrow keys change a closed
select, so navigating on change would leave the page at the first arrow
press. Validate the destination against the supplied destinations before
calling `push_patch` or `push_navigate`. Its optional
content slot can supply guidance. Keep current selection in caller state.

### Segmented control

Use `segmented_control` for one choice among a few short labels. Give each
option a distinct string value and set `value` to the current choice. The
hidden legend names the group. Tab visits the checked choice, the arrow keys
select and wrap, and Space selects the focused choice. A disabled group
keeps its selection visible and skips keyboard focus.

```heex
<.form for={%{}} id="view-form" phx-change="choose-view">
  <.segmented_control
    id="calendar-view"
    label="Calendar view"
    name="view"
    options={[{"Day", "day"}, {"Week", "week"}]}
    value={@view}
  />
</.form>
```

The enclosing form sends `%{"view" => "week"}` when the person chooses Week.
Validate the value and update `@view`. Pass `disabled={true}` to lock the
control. With long descriptions, use `radio_group` instead.

### Theme switch

`theme_switch` is a three-way pill toggle: a `fieldset` whose `legend`
carries `label` (default "Theme"), and three native radios named `theme` with
the values `"auto"`, `"light"` and `"dark"`. Their choices show a monitor, a
sun and a moon, and their names in words are the attributes `auto_label`,
`light_label` and `dark_label` (default "System", "Light" and "Dark").
`armature-theme.js` announces whichever name is rendered.
"System" is the name of `"auto"`: that choice follows the operating system or
browser preference, and the icon shows a screen. The choices sit in a rounded
track on the `--armature-recessed` surface, with no borders between them. The
checked choice is a raised thumb: a `--armature-paper` surface inside a
`--armature-control-border` boundary, with a `--armature-shadow` and an ink
icon. The other icons are muted and turn to ink on hover. State never rests
on colour alone. On a fine pointer the track is one
`--armature-control-height-compact` tall, so it fits a top bar; each choice is
at least `--armature-target-size` tall and a little wider, and grows to 44px
under a coarse pointer or a narrow viewport. In forced colours the track keeps
a border, the choice is a solid ring inside, and a focused choice is a double
ring outside. The legend is visually hidden by default; set `label_visible`
to show it beside the choices. Native radios give one tab stop and arrow-key movement.
Each radio has the id `<id>-auto`, `<id>-light` or `<id>-dark`.
In a LiveView it emits `theme` on `event`; the caller applies it.
On a page without LiveView, omit `event` and load `armature-theme.js` (see
the README), which applies, remembers and announces the choice, for example
"Theme: Dark". The form carries `data-armature-theme-switch` for the script;
the script skips any switch inside a LiveView. `"auto"` removes the theme
attribute, inheriting consumer tokens. In a handler, check the value against
`Armature.Components.themes/0` and set `data-armature-theme` to
`Armature.Components.theme_attribute/1`, which is `nil` for `"auto"` so the
attribute is omitted. Its optional content slot can explain
the choice or hold a submit button.

The rail is 210px wide, 155px below 800px, and becomes wrapping links below
520px, hiding its subtitle, label and footnote. These thresholds measure the
shell's own inline size. Grouped links become a labelled select when their own
container is below 180px. Panel grids measure their own container too. All visual
measurements and colours are tokens; container queries describe structural transitions. Navigation targets are at
least 44px high, including on wide screens. Rail focus and pale-pill inset
focus have separate contrast contracts. Forced colours retain native controls
and visible current-page outlines; reduced motion uses the base-layer policy.

## Controls and validation

`button` defaults to `type="button"`; use `type="submit"` explicitly in forms.
Set `busy` on a `button` while the action it started runs, and clear it when the
action ends, such as when a `start_async` task replies. The button keeps its
size, name and variant colours and turns a spinner over its words. It is
`aria-busy` and `aria-disabled`, stays a Tab stop and keeps focus, and sends no
`phx-click` and submits no form. The busy state is not announced: report the
outcome with a `notice` or a toast. A quick action needs no busy state, and a
submit needs no `phx-disable-with`, because LiveView disables a submitting
form's buttons until the reply. For a region that is loading, use `spinner`: a
polite status named "Loading", or its `label`, in words hidden visually unless
`show_label` is set. Both stand still with reduced motion.

```heex
<.button phx-click="export" busy={@export.loading}>Export records</.button>
<.spinner :if={@records.loading} label="Loading records" />
```

`link` forwards Phoenix's `navigate`, `patch` and `href` behavior. Native controls
preserve browser keyboard behavior. Standalone input, select and textarea atoms
need a caller-owned `label` atom or `aria-label`; `label` binds by `for`, and
`visually_hidden` keeps its name for assistive technology only. Use `field` for a
visible label, optional hint and errors bound to the control by stable ids.

```heex
<.field field={@form[:name]} label="Name" hint="Use a short name."
  translate_error={&translate_error/1} />
<.field id="category" name="category" type="select" label="Category"
  options={[{"First", "first"}, {"Second", "second"}]} value="first" />
<.field id="notes" name="notes" type="textarea" label="Notes" />
```

The consumer's `translate_error/1` receives `{message, options}` and returns a
translated string, including interpolation when needed. The default returns the
message unchanged. FormField errors are hidden until `Phoenix.Component.used_input?/1`
returns true; plain `errors` are strings and display immediately. Omit errors when
valid. Caller `aria-describedby` ids are preserved and must point at caller-owned
elements. `aria-invalid` is emitted only when displayed errors exist.
With plain name/value inputs, supply a stable unique `id`.

`type="checkbox"` puts a native checkbox before its label. `type="switch"`
is the same checkbox with the switch role, for a setting that applies at
once, such as a notification preference saved on `phx-change`; a choice
that waits for a Save stays a checkbox. Both submit `"true"` when checked
and `"false"` otherwise. The switch draws a track twice as wide as it is
tall with a round thumb: off, the thumb sits at the inline start on
`--armature-recessed`; on, at the inline end on `--armature-accent`. A
disabled switch has a dashed border and a muted thumb. The label names the
setting and does not change with the state.

`type="range"` is a slider, the APG Slider on a native range input, with
`min`, `max` and `step` (default 0, 100 and 1). The label row shows the label
and, at its inline end, the value followed by `unit`, such as `"%"` or
`" km"`; the same words are the slider's value text. A track
`--armature-space-1` tall is filled in `--armature-accent` from the minimum to
the thumb. Hints and errors work as for every field. Register the
`ArmatureSlider` hook: it moves the fill and the value words with the thumb,
and gives every browser the same keys, so Left increases the value in a
right-to-left page. Each change reaches `phx-change` as for any field. The
server puts the value on the steps from `min` as the browser does; with
`step="any"` every value is allowed, and the arrow keys move by 1. The hook
imports `armature-roving.js`, which ships beside it; if you copy hook files on
their own, copy both.

```heex
<.form for={@settings} id="display" phx-change="save-display">
  <.field field={@settings[:brightness]} type="range" label="Brightness" unit="%" step="5" />
</.form>
```

`collapsible` is a **molecule** that shows or hides content below a
`disclosure` button, in place of `<details>`. The application owns `open`:
Enter, Space or a click sends `event` with the section's `id`, the handler
flips `open`, and a redraw never closes the section, as it would a
`<details>` the reader opened. Closed content is not rendered. The button
spans the row and has a chevron at its inline start that points to the
inline end when collapsed and down when expanded; the content is indented
to the button's words. There is no open or close motion. An accordion is a
stack of collapsibles, each its own Tab stop.

```heex
<.collapsible id="shipping" label="Shipping" open={"shipping" in @open} event="toggle-section">
  <p>Orders leave the warehouse within two working days.</p>
</.collapsible>
```

`breadcrumb` is a **molecule** for the APG Breadcrumb: a navigation
landmark named "Breadcrumb" (the `label` attribute) that holds an ordered
list of the pages from the top page to the current one. Each `item` but the
last is a `link` atom to its page; the last is the current page, plain text
with `aria-current="page"`, and is not a Tab stop. A muted chevron, hidden
from assistive technology, follows each link and points the other way in a
right-to-left page. On a narrow screen the trail wraps between items and a
long item's words wrap within it, so nothing is hidden and the trail never
scrolls sideways.

```heex
<.breadcrumb>
  <:item navigate={~p"/customers"}>Customers</:item>
  <:item navigate={~p"/customers/#{@customer}"}>{@customer.name}</:item>
  <:item>Invoice {@invoice.number}</:item>
</.breadcrumb>
```

`radio_group` is a **molecule** for one choice among a few options. A
fieldset holds a `label` as its legend, one native radio per option with
its `label` atom, and the hint and errors, bound as in `field`: they
describe the group, and every radio is invalid while errors show. `options`
are `{label, value}` pairs, or keyword lists with `:key`, `:value` and
`:disabled` as Phoenix's `options_for_select/2` takes them. The radio whose
value matches `value`, or the form field's value, is checked. `disabled`
disables the whole group; a disabled option's label is muted. For many
options, use `field` with `type="select"`.

```heex
<.radio_group field={@form[:delivery]} label="Delivery" hint="Express arrives the next working day."
  options={[{"Standard", "standard"}, {"Express", "express"},
            [key: "Collect in store", value: "collect", disabled: true]]} />
```

A keyword option can carry a `:description`: one line under its label that
explains the choice, which describes its radio through `aria-describedby`.
When the descriptions are what the reader compares, `layout="cards"` draws
each option as a card that holds its radio, label and description. The
cards fill the row in equal columns at least `--armature-layout-min-width`
wide and stack on a narrow row. A click anywhere on a card checks its radio,
the checked card is the selected surface, and the focus ring goes around
the card. The keys are the same in both layouts, and existing `{label,
value}` options need no change.

```heex
<.radio_group field={@form[:plan]} label="Plan" layout="cards"
  options={[[key: "Starter", value: "starter", description: "One site and email support."],
            [key: "Team", value: "team", description: "Five sites, shared logins and phone support."]]} />
```

```heex
<.form for={@settings} id="settings" phx-change="save-settings">
  <.field field={@settings[:email_updates]} type="switch" label="Email me updates" />
</.form>
```

## Icons, icon buttons and toolbars

`icon` draws a glyph from Armature's base set by `name`, such as
`<.icon name="search" />`, or wraps your own inline SVG in its slot. Give it
one or the other: neither, or both, raises `ArgumentError`. An unknown name
raises when it renders, and a literal unknown name also warns at compile
time, so `mix compile --warnings-as-errors` catches a typo. The icon is
always hidden from assistive technology and drawn in `currentColor`, 16px
square (`--armature-text-large`). Keep the accessible name on the surrounding
control. Supply only decorative, noninteractive SVG in the slot.

The base set is 36 general-purpose glyphs vendored unchanged from
[Lucide](https://lucide.dev) (`lucide-static` 1.58.0, ISC licence; the licence
ships in `priv/icons/LICENSE.txt`). They keep Lucide's names:
`arrow-down`, `arrow-up`, `arrow-up-down`, `calendar`, `check`, `chevron-down`,
`chevron-left`, `chevron-right`, `chevron-up`, `circle-alert`, `circle-check`,
`copy`, `download`, `ellipsis`, `ellipsis-vertical`, `external-link`, `eye`,
`eye-off`, `file`, `funnel`, `grip-vertical`, `info`, `menu`, `minus`, `monitor`, `moon`, `pencil`,
`plus`, `refresh-cw`, `search`, `settings`, `sun`, `trash-2`,
`triangle-alert`, `upload` and `x`. `Armature.Icons.names/0` returns them, so
a consumer can enumerate the set; the catalogue's `icon` page shows each one.
For any other glyph, pass your own SVG.

`icon_button` is a **molecule**: the `button` atom holding the `icon` atom
and nothing else. It is not a variant of `button`, because an atom composes
nothing and because its contract differs: an icon button has no visible
words, so its `label` is required. The label is visually hidden text inside
the button, which names it for assistive technology, voice control and page
translation, and it is also the native `title`. Use `icon` for a vendored
glyph or the slot for your own SVG. `variant` is `"secondary"` (the default,
because icon buttons usually sit in groups) or `"primary"`; `disabled`
renders the native attribute and the dashed disabled look of `button`. Set
`pressed` to `true` or `false` to make a toggle: it renders `aria-pressed`,
and a pressed button shows the `--armature-selected` surface inside a
`--armature-selected-cue` border with a `--armature-cue-width` marker bar
along its lower edge. The bar keeps the state visible without colour; a
disabled toggle keeps the bar in the muted colour, and forced colours draw a
pressed button as a solid ring inside and a focused one as a double ring
outside. Leave `pressed` unset for an ordinary action. The button is square:
`--armature-control-height-compact` on a fine pointer and at least 44px under
a coarse pointer or a narrow viewport, as `--armature-target-size` grows.
The caller owns the pressed state and sends it back on each render.

```heex
<.icon_button icon="plus" label="Add record" phx-click="add" />
<.icon_button icon="eye" label="Show hidden records" pressed={@show_hidden}
  phx-click="toggle_hidden" />
```

There is no tooltip beyond the native `title`. A custom tooltip that met
WCAG 1.4.13 (dismissible with Escape, hoverable, persistent) needs script and
focus management that this release leaves out; where sighted people need the
words, use a `button` with visible text and an icon instead.

`toolbar` is a **molecule** that arranges controls, such as `icon_button` and
`button`, under the ARIA toolbar pattern. It renders `role="toolbar"` named
by its required `label`, with `aria-orientation` from `orientation`
(`"horizontal"`, the default, or `"vertical"`). Each `group` slot holds
related controls; a `role="separator"` divider, oriented across the toolbar,
sits between one group and the next. A group with a `label` becomes a named
`role="group"`. The toolbar has no surface of its own and wraps when space
runs out, so it fits a top bar, panel or record header. It holds no
application state: the caller owns each control's event, pressed state and
disabled state.

```heex
<.toolbar id="record-actions" label="Record actions">
  <:group>
    <.icon_button icon="plus" label="Add" phx-click="add" />
    <.icon_button icon="pencil" label="Edit" phx-click="edit" />
    <.icon_button icon="trash-2" label="Delete" disabled={@selected == nil} phx-click="delete" />
  </:group>
  <:group label="View">
    <.icon_button icon="eye" label="Show hidden" pressed={@show_hidden} phx-click="toggle_hidden" />
  </:group>
  <:group><.icon_button icon="ellipsis" label="More actions" phx-click="more" /></:group>
</.toolbar>
```

### The toolbar hook

The server-rendered toolbar works on its own: every control is a native
element and each one is a Tab stop. The `ArmatureToolbar` hook makes the
toolbar one tab stop, as the pattern expects. When it mounts, it gives the
controls a roving tabindex. The arrow keys along the orientation (Left and
Right, or Up and Down for a vertical toolbar) move focus between controls and
wrap at the ends; Home and End move to the first and last control. Natively
disabled controls cannot take focus and are skipped; a control marked only
`aria-disabled="true"` stays reachable, as the pattern allows. Keys typed into
a text field, select or radio keep their native meaning. After every LiveView
patch the hook applies the tabindex again, keeping the control that last had
focus as the tab stop while it is present and enabled, else the first.

The hook is plain JavaScript in `priv/static/armature-toolbar.js`, an ES module
whose default export is the hook. It imports `priv/static/armature-roving.js`,
the arrow-key and tab-stop model that the keyboard hooks share, with the grids'
cell model (positions, tab stops, movement keys and focus recovery) and the
dialogs' Tab wrap. Two more shared modules ship beside it:
`armature-popover.js` places the menu, combobox and date picker popovers, and
`armature-tree-row.js` holds what the tree and treegrid hooks share. A shared
module is not a hook and has no default export. Import the hook in your
`assets/js/app.js` and register it under the name the markup uses,
`ArmatureToolbar`:

```javascript
import ArmatureToolbar from "../../deps/armature/priv/static/armature-toolbar.js"

const liveSocket = new LiveSocket("/live", Socket, {
  hooks: { ArmatureToolbar },
  params: { _csrf_token: csrfToken },
})
```

The path is relative to `assets/js/`. Phoenix's esbuild configuration puts
`deps` on `NODE_PATH`, so `"armature/priv/static/armature-toolbar.js"` also
works. A vendored copy (`{:armature, path: "vendor/armature"}`) imports from
`"../../vendor/armature/priv/static/armature-toolbar.js"`. Your bundler
follows the imports to the shared modules from either path; if you copy
hook files on their own, copy `armature-roving.js`, `armature-popover.js`
and `armature-tree-row.js` beside them. If you already
spread other hooks, add it beside them:
`hooks: { ...colocatedHooks, ArmatureToolbar }`. Without the hook, LiveView
logs that the hook is unknown and the toolbar keeps working with Tab. On a
controller page the `phx-hook` attribute is inert, so the toolbar is a row of
ordinary Tab stops. The hook has no inline script or `eval` and sets no
inline styles, so it runs under `script-src 'self'`.

## Menus

`action_menu` is an **organism**: a trigger button that opens a short menu
of actions, under the ARIA menu button pattern. Use it for the actions of a
record or a table row when they do not fit as buttons, and for actions that
are rarely used. Do not use it for navigation or to choose a value.

Give it `label` or `text`; setting both, or neither, raises
`ArgumentError`. With `label`, the trigger is an `icon_button`
that shows `icon` (default `"ellipsis"`), and `label` names the trigger and
the menu, such as "Actions for Example 001". With `text`, the trigger is a
secondary `button` that shows those words and a chevron, and the words alone
name the trigger and the menu, so the accessible name matches the visible
label. The trigger has
`aria-haspopup="menu"` and an `aria-expanded` state that follows the menu.

Each `item` slot is one action, rendered as a `menu_item` atom with the
`menuitem` role. Its content is the action's words. `event` is its
`phx-click` (an event name or a `JS` command), and `value` is a map sent as
`phx-value-*` attributes. `disabled` keeps the item focusable with
`aria-disabled="true"` and sends nothing, so a person can find the action and
see that it is not available. `tone="error"` shows a destructive action in
`--armature-error-emphasis`; the words still say what it does. Consecutive
items with the same `group` form a `role="group"` named by that text, and a
`role="separator"` divides one group from the next.

```heex
<.action_menu id={"row-#{@record.id}-menu"} label={"Actions for #{@record.name}"}>
  <:item id={"row-#{@record.id}-rename"} event="rename" value={%{id: @record.id}} group="Edit">
    Rename
  </:item>
  <:item id={"row-#{@record.id}-export"} disabled={not @can_export} group="Edit">
    Export
  </:item>
  <:item id={"row-#{@record.id}-archive"} event="archive" value={%{id: @record.id}}
    tone="error" group="Remove">
    Archive
  </:item>
</.action_menu>
```

The menu is a native popover in the top layer, so no ancestor clips it. It
opens below the trigger, or above it when there is no room below, aligned to
the trigger's start edge, or its end edge when there is no room. A click on
an enabled item closes the menu and returns focus to the trigger before the
item's event runs. The menu holds no application state: the caller owns each
item's event, value and disabled state.

### The menu hook

The server-rendered menu works on its own: the trigger opens the popover
through `popovertarget`, a click outside or Escape closes it, focus returns to
the trigger, and Tab reaches the items. The `ArmatureMenu` hook adds the rest
of the pattern. Enter, Space or Down on the trigger opens the menu with focus
on the first item, and Up opens it on the last. Down and Up move between
items and wrap; Home and End go to the first and last item. A printable
character moves to the next item whose words start with it. Enter and Space
activate the item and close the menu. Escape closes the menu and returns
focus to the trigger. Tab closes the menu and moves on from the trigger. A
click on the trigger opens the menu with focus on the first item. While the
menu is open, it follows the trigger when the page scrolls or resizes, and
`aria-expanded` stays correct across a LiveView patch.

The hook is in `priv/static/armature-menu.js`, an ES module whose default
export is the hook. Register it beside the others:

```javascript
import ArmatureMenu from "../../deps/armature/priv/static/armature-menu.js"

const liveSocket = new LiveSocket("/live", Socket, {
  hooks: { ArmatureToolbar, ArmatureList, ArmatureGrid, ArmatureMenu },
  params: { _csrf_token: csrfToken },
})
```

The hook sets the menu's position through the CSSOM, which a strict content
security policy allows. It imports `armature-roving.js` and
`armature-popover.js`, which ship beside it, and has no other dependencies,
no inline script and no `eval`.

## Tabs

`tabs` is an **organism**: a tab list with one panel per tab, under the
ARIA tabs pattern. Use it to show one of several views of the same thing in
one place, such as the graph groups of a runtime. Do not use it to link
pages: section links are navigation, with `aria-current`.

Each `tab` slot is one tab, rendered as a `tab` atom. Its `key` identifies
it and must be unique and DOM-safe; its `label` is the tab's words. The
slot's content is the panel, and it renders only while its tab is selected,
so a panel that needs work on the server costs nothing until a person
chooses it. The caller owns `selected`, the selected tab's key; a key that
matches no tab raises `ArgumentError`. A click, Enter or Space on a tab sends
`event` with the key as `tab`. `label` names the tab list.
`orientation="vertical"` stands the tab list at the panel's inline start.

```heex
<.tabs id="runtime" label="Runtime graph groups" selected={@graph_group} event="graph-group">
  <:tab key="summary" label="Summary"><.summary_graphs runtime={@runtime} /></:tab>
  <:tab key="memory" label="Memory"><.memory_graphs runtime={@runtime} /></:tab>
</.tabs>
```

```elixir
def handle_event("graph-group", %{"tab" => group}, socket) when group in ~w(summary memory),
  do: {:noreply, assign(socket, :graph_group, group)}
```

Activation is manual: the arrow keys move focus between tabs, and only
Enter, Space or a click selects. Each selection is a round trip to the
server, which renders the new panel, so selecting on every arrow press
would send an event and draw a panel for each tab a person passes over. The
UX contract records the reasoning.

The tabs sit in a row above the panel, on a `--armature-line` rule. The
selected tab has `--armature-ink` words and a `--armature-cue-width` bar in
`--armature-selected-cue` along its lower edge; the others have
`--armature-muted` words. A tab is at least `--armature-target-size` tall.
In a vertical tab list the bar runs along the selected tab's inline-end
edge. Each panel is focusable, so the keyboard reaches a panel that holds no
control.

### The tabs hook

The server renders the selected tab as the tab list's only Tab stop, and a
click, Enter or Space selects through the tab's own binding, so the tabs work
without the hook. The `ArmatureTabs` hook adds the movement keys: Left and
Right, or Up and Down in a vertical tab list, move focus and wrap; Home and
End go to the first and last tab. While focus is in the tab list the focused
tab is the Tab stop, so Tab moves on into the panel; when focus leaves, the
selected tab is the Tab stop again. A LiveView patch keeps both.

The hook is in `priv/static/armature-tabs.js`, an ES module whose default
export is the hook. Register it beside the others:

```javascript
import ArmatureTabs from "../../deps/armature/priv/static/armature-tabs.js"

const liveSocket = new LiveSocket("/live", Socket, {
  hooks: { ArmatureToolbar, ArmatureList, ArmatureGrid, ArmatureMenu, ArmatureDialog, ArmatureToasts, ArmatureTabs },
  params: { _csrf_token: csrfToken },
})
```

It imports `armature-roving.js`, which ships beside it, and has no other
dependencies, no inline script and no `eval`.

## Trees

`tree_view` is an **organism** for a hierarchy a person moves through and
selects from, such as folders or regions: the APG Tree View, vertical,
single-select or, with `multiple`, multi-select. Each node is a map with a
`key`, a unique string, and a `label`. A parent has `children`, a list of
nodes or `:not_loaded`; an end node has none. The application owns
`expanded` and `selected`, as lists of keys, and handles two events:

```heex
<.tree_view id="files" label="Files" nodes={@files} expanded={@expanded}
  selected={@selected} expand_event="files-expand" select_event="files-select" />
```

```elixir
def handle_event("files-expand", %{"keys" => keys, "expanded" => "true"}, socket),
  do: {:noreply, update(socket, :expanded, &Enum.uniq(&1 ++ keys))}

def handle_event("files-expand", %{"keys" => keys, "expanded" => "false"}, socket),
  do: {:noreply, update(socket, :expanded, &(&1 -- keys))}

def handle_event("files-select", %{"keys" => keys}, socket),
  do: {:noreply, assign(socket, :selected, keys)}
```

In a single-select tree `select_event` names one key with
`"selected" => "true"`, which becomes the selection. In a multi-select tree
it names the keys to add, with `"selected" => "true"`, or to remove, with
`"false"`. Collapsing a parent keeps the selection of the nodes it hides.

A parent whose `children` are `:not_loaded` loads them when it expands:
handle `expand_event` by loading them and setting `children`. Until then the
parent is busy, described by "Loading", and shows the spinner in its
chevron's place. An expanded parent with no children shows "Empty", and a
tree with no nodes shows "No items". `loading_text`, `empty_text` and
`no_items_text` are the words.

Each node is a row at least the target size tall, with
`--armature-space-1` above and below its words. Each level indents its rows
by `--armature-space-4`. The chevron column starts `--armature-space-2` in
and is `--armature-text-small` wide, and the words start
`--armature-space-2` after it. A selected node has the `--armature-selected`
surface and the accent bar, as a selected list row does.

### The tree hook

The `ArmatureTree` hook gives the tree its keys, its clicks and one Tab
stop. It never changes expansion or selection itself: it sends
`expand_event` and `select_event`, and the server renders the result, so a
redraw keeps both, and keeps focus on its node. A click on a parent's
chevron column expands or collapses it and leaves focus where it is; when it
collapses the parent that holds focus, focus moves to that parent. A click
on a node's words focuses it and selects it, or in a multi-select tree
selects or unselects it. Without the hook the tree renders, but only its
Tab stop is reachable. Register it beside the others:

```javascript
import ArmatureTree from "../../deps/armature/priv/static/armature-tree.js"
```

It imports `armature-roving.js` and `armature-tree-row.js`, which ship
beside it.

### Treegrids

`tree_grid` is an **organism** for records that hold other records and have
columns of their own, such as folders and files with their sizes: the APG
Treegrid, single-select on rows. Nodes are maps with a `key` and whatever
the columns render, with `children` as in `tree_view`. Each `col` renders a
node through `:let`; the first column carries the tree and names the row.

```heex
<.tree_grid id="files" caption="Project files" nodes={@files} expanded={@expanded}
  selected={@selected} expand_event="files-expand" select_event="files-select"
  sort_event="files-sort" sort_by={@sort_by} sort_direction={@sort_direction}>
  <:col :let={file} label="Name" sort_key="name">{file.name}</:col>
  <:col :let={file} label="Size" numeric sort_key="size">{file.size}</:col>
</.tree_grid>
```

`expand_event` is as in `tree_view`. `select_event` names one key, which
becomes `selected`. A `sort_key` column sorts through `sort_event`, as in
`data_table`; sort the rows within each parent, so children stay under
their parent row. Each level indents the first cell's contents by
`--armature-space-4` after the cell's padding; the row's surface and
selected bar span the whole row. `loading_text`, `empty_text` and
`empty_label` are the words.

### The treegrid hook

The `ArmatureTreegrid` hook gives rows and cells focus and the keys of
both: on a row the tree's keys, in a cell the grid's. It sends
`expand_event` and `select_event` and never changes either itself. A click
on a parent row's chevron column expands or collapses it without moving
focus, unless it collapses the parent that holds focus; a click elsewhere
focuses the cell and selects the row. When a redraw moves the focused row,
such as rows added above it, the hook gives focus back. Register it beside
the others:

```javascript
import ArmatureTreegrid from "../../deps/armature/priv/static/armature-treegrid.js"
```

It imports `armature-roving.js` and `armature-tree-row.js`, which ship
beside it.

### Feeds

`feed` is an **organism** for a list of articles that loads more at either
end as a person reads, such as an activity stream or a conversation: the
APG Feed. Articles are maps with a `key` and whatever the slots render.
`byline` renders the words that tell an article apart, such as its author
and time, and labels it; `body` renders its main content, which describes
it and may hold controls.

```heex
<.feed id="activity" label="Activity" articles={@entries}
  more_before={@first > 1} more_after={@last < @latest}
  loading={@loading} load_event="activity-load">
  <:byline :let={entry}>{entry.author}, {entry.time}</:byline>
  <:body :let={entry}><p>{entry.summary}</p></:body>
</.feed>
```

The application owns the articles and says with `more_before` and
`more_after` whether it has more in each direction. A request for more
sends `load_event` with `%{"direction" => "before" | "after"}`; set
`loading` to that direction until the articles arrive. While `loading` is
set the feed is busy and shows a spinner with `loading_text` ("Loading") at
that end. A feed with no articles and no more shows `empty_text`
("No items"). Each article has its position and the feed's size, which is
unknown (-1) while more can load. Articles are divided by
`--armature-border-width` lines in `--armature-line`, with
`--armature-space-3` around each, and the focus ring is drawn inside the
article.

### The feed hook

The `ArmatureFeed` hook gives the feed its keys and asks for more: when
focus reaches the first or last article, when a scroll brings it into view,
or when Page Up or Page Down goes past it. Nothing loads on a timer. Around
each redraw it keeps the reader's place: focus stays where it was, or moves
to the next article (else the previous one) when its article leaves; the
first article in view stays where it was when articles arrive before it;
and the feed stays at its end when its end was in view as articles arrive
after the last. It never moves focus to a new article or announces it. The
scroller is the nearest scrolling ancestor, else the page. Register it
beside the others:

```javascript
import ArmatureFeed from "../../deps/armature/priv/static/armature-feed.js"
```

### Messages and conversations

`message` is a **molecule** for one turn in a conversation. `side` says
whose it is: `"start"` for someone other than the reader, `"end"` for the
reader, and `"center"` for a marker, a quiet line such as a day or photos
arriving. A start or end message is an article with the speaker in words,
`from`, which it requires: the side never says who spoke on its own. It
reads the speaker, the time, the words, the status and the note, in that
order. Give `time` (the application's words) and `datetime` (for
machines) together. `status` is a short state such as "Sending" or
"Not sent"; with `status_tone="error"` it is drawn in
`--armature-error-emphasis`, and its words say what went wrong. Plain
words in `body` keep their own line breaks, and a long link wraps instead
of widening the message.

`conversation` is an **organism**, the message scroller: a named,
focusable `log`, oldest first and newest last. `messages` is a list or a
LiveView stream; the slot renders each one, usually as a `message`, in a
row that carries its DOM id (the stream's, or `row_id` applied to a list
item). Until the first message arrives the log shows `empty_text`.

```heex
<.conversation id="chat" label="Messages with Ada" messages={@streams.messages}
  :let={message}>
  <.message side={message.side} from={message.from} time={message.time}
    datetime={message.datetime} body={message.text} />
</.conversation>
```

It is a log, not a feed: the log role is a polite live region, so a new
message is announced, which a feed must not do; and the log is one Tab
stop, so a long conversation does not stand between the reader and the
controls after it. Keep a transient status such as "Thinking…" outside
the log; it is not a message. The jump control's words are `jump_text`
("Jump to newest"), `new_message_text` ("1 new message") and
`new_messages_text` ("%{count} new messages"). The log scrolls inside the
height its container gives it, at most 60% of the viewport height.

### The conversation hook

The `ArmatureConversation` hook opens the log at the newest message and
keeps it there while the reader is at the newest, which is within
`--armature-target-size` of the end: a new message, a longer one, or a
change of the log's size. A reader who has scrolled back stays where they
are and sees the jump control, which counts the messages added since they
left. Activating it goes to the newest and moves focus to the log. To send
the log to the newest wherever the reader was, such as after they send a
message, add `show_newest/2` to the sending control's JS command:

```heex
<.form for={@form} id="message-form" phx-submit={JS.push("send") |> show_newest("chat")}>
```

Every move is instant, and nothing runs on a timer. Register it beside the
others:

```javascript
import ArmatureConversation from "../../deps/armature/priv/static/armature-conversation.js"
```

### The composer

`composer` is an **organism**: where the reader writes their next message,
a labelled text area where Enter sends, and a Send button, inside your
form. Give it `field={@form[:text]}`, or `id`, `name` and `value`, and a
`label`; errors show as for `field`. The hint says "Enter sends.
Shift+Enter starts a new line." (`hint_text`). The button says "Send"
(`send_text`), has the id `<id>-send`, and `send_disabled` disables it,
such as while a reply is on its way. With the conversation's
`show_newest/2` the log goes to the newest as the message is sent:

```heex
<.form for={@composer} id="message-form" phx-change="draft"
  phx-submit={JS.push("send") |> show_newest("chat")}>
  <.composer field={@composer[:text]} label="Message to Ada"
    send_disabled={@replying?} maxlength="8000" />
</.form>
```

To clear it when you take a message, reset the form in the submit handler.
A message you refuse keeps its words when you keep them in the form, with
the error. Handle `phx-change` so the words survive a redraw while the box
does not have focus.

### The composer hook

The `ArmatureComposer` hook sits on the text area. Enter, Ctrl+Enter or
Cmd+Enter submits the form through Send; Shift+Enter and Alt+Enter start a
new line. Enter belongs to an input method while it composes, and does
nothing when the message is only spaces or Send is disabled. LiveView
blurs the focused element while a submit is on its way and refocuses it
after the reply; when focus is in the composer, such as on Send after a
click, the hook moves it to the box first, so the reader can write the
next message. Register it beside the others:

```javascript
import ArmatureComposer from "../../deps/armature/priv/static/armature-composer.js"
```

### Step lists

`step_list` is a **molecule** for the stages of a piece of work, such as a
launch or an order, or of a flow a person moves through. It is an ordered
list named by `label`. Each `step` slot has a `title` and a `state`, and
the words say the state:

| `state` | Shows | Words |
| --- | --- | --- |
| `"waiting"` | no icon | Not started (`waiting_text`) |
| `"current"` | no icon, the title emphasised | Current (`current_text`) |
| `"running"` | a turning ring; the words are a polite status | Running (`running_text`) |
| `"done"` | the check icon | Done (`done_text`) |
| `"error"` | the circle-alert icon, in the error emphasis | Failed (`error_text`) |

The current step, or else the first running one, carries
`aria-current="step"`. Content in a step's slot is its detail, a small
muted line under the title, such as why it failed or a `timestamp` of when
it changed. `numbered` shows each step's number.

```heex
<.step_list id="launch" label="Launch stages" numbered running_text="In progress">
  <:step title="Copy your system" state="done">
    <.timestamp at={@launch.copied_at} />
  </:step>
  <:step title="Start the agent" state="running">Waiting for its first report.</:step>
  <:step title="Open to visitors" state="waiting" />
</.step_list>
```

A step can say its state in its own words with `state_text`, in place of
the list's word for that state. The state still sets the icon, the emphasis,
the colour, the current step and the polite status, so pick the state that
means the same and give the words your application uses:

```heex
<.step_list id="checks" label="Site checks">
  <:step title="Send a test email" state="error" state_text="Needs attention">
    The mail server refused the message.
  </:step>
  <:step title="Renew the certificate" state="waiting" state_text="Waiting for attention" />
  <:step title="Restore a backup" state="waiting" state_text="Not yet verified" />
</.step_list>
```

A step with no `state` is an ordered stage and nothing more: no state words,
no icon and no space kept for them, so its title runs to the end of the row,
and it is never the current step. Leave out every step's state for a list
that only orders stages. `state_text` needs a `state`.

```heex
<.step_list id="journey" label="How a site takes shape" numbered>
  <:step title="Describe the work">What you do and where you do it.</:step>
  <:step title="Shape the pages" />
  <:step title="Publish" />
</.step_list>
```

A `trace` draws its steps with the same markup, so the two never drift
apart. Its steps always have a state and use the trace's words.

### Traces

`trace` is a **molecule** for the steps behind a reply, such as the tools
an agent called and its reasoning. It is a disclosure, collapsed by
default, over an ordered list of steps. `label` is its words, which can say
how far it has got. The application owns `open` and flips it on `event`,
as for `collapsible`.

Each `step` slot has an `id`, a `title` and a `state`: `"running"`,
`"done"` or `"error"`. The state shows as an icon and words ("Running",
"Done", "Failed", from `running_text`, `done_text` and `error_text`); a
running step has a turning ring, and its words are a polite status. A step
with content in its slot is a disclosure of its own: set its `open` and
flip it on `step_event`. A step without content is plain words.

```heex
<.message from="Bookkeeping assistant" body={@reply.text}>
  <:note>
    <.trace id="reply-trace" label={@reply.trace_label} open={@trace_open?}
      event="toggle-trace" step_event="toggle-step">
      <:step :for={step <- @reply.steps} id={step.id} title={step.title}
        state={step.state} open={step.id in @open_steps}>
        {step.output}
      </:step>
    </.trace>
  </:note>
</.message>
```

### Attachments

`attachments` is an **organism** for files that go with a message, in its
`note` slot, or with a form that sends them. It is a group named by `label`
that holds a list of files, one `file` slot each. A file has an `id` and a
`name`, and optionally its `kind` and `size` in your words. Its `state` is
`"ready"` (the default), `"uploading"` or `"error"`:

- A ready file with an `href` is a link that opens it.
- An uploading file shows progress named "Uploading" and its name, filled to
  `progress` percent, or a moving segment while `progress` is nil.
- An error file shows its `error` words, which say what went wrong, and the
  circle-alert icon.

```heex
<.attachments id="files" label="Files to send" remove_event="remove-file">
  <:file :for={file <- @files} id={file.id} name={file.name} kind={file.kind}
    size={file.size} state={file.state} href={file.url} progress={file.progress}
    error={file.error} />
</.attachments>
```

With `remove_event`, each file has a remove button named "Remove" and the
file's name; it sends the event with `%{"id" => id}`. With no files the group
says "No files attached." The words are `uploading_text`, `remove_text` and
`empty_text`; the first two take the name in place of `%{name}`. Nothing
here is a live region, as for `progress`: report how an upload ended
yourself, such as with a toast. For a LiveView upload, map each entry's
`progress` and errors to a file.

### The attachments hook

The `ArmatureAttachments` hook keeps focus in place when a file leaves.
When focus was inside the file, it moves to the same control on the file
now in its place, or on the file before it when the last one left; a file
without that control gives focus to its first control. When no file is
left, focus moves to the group. Register it beside the others:

```javascript
import ArmatureAttachments from "../../deps/armature/priv/static/armature-attachments.js"
```

### Drop zones

`drop_zone` is an **organism** where a person drops files to upload. It is
a group named by its `title` ("Drop files here") that holds the upload icon,
the title, "or" and a "Choose files" control: a label in the secondary
button's style around the upload's `live_file_input`, hidden visually, so
the keyboard path is the native file input. Enter or Space on it opens the
system's file chooser, and the focus ring goes around the label. Files
dropped anywhere on the zone are added as if chosen.

Pass the upload's config as `upload`. What it accepts, how many files and
how large is yours, from `allow_upload/3`: say so in `hint`, and give a
refusal in your own words as `errors`, which also make the control invalid.
Put the zone inside the form with the upload's `phx-change`. The zone does
not list the files: pair it with `attachments`, mapping each entry to a
file.

```heex
<.form for={%{}} id="upload-form" phx-change="validate-upload">
  <.drop_zone id="documents" upload={@uploads.documents}
    hint="PDF or image, up to 10 MB." errors={upload_words(@uploads.documents)} />
  <.attachments id="documents-files" label="Files to attach" remove_event="cancel-upload">
    <:file :for={entry <- @uploads.documents.entries} id={"file-" <> entry.ref}
      name={entry.client_name} progress={entry.progress}
      state={if entry.done?, do: "ready", else: "uploading"} />
  </.attachments>
</.form>
```

The words are `title`, `or_text` ("or") and `choose_text` ("Choose files").

### The drop zone hook

The `ArmatureDropZone` hook shows the drop state. While files are dragged
over the zone it carries `data-armature-dragover`, and the zone turns from a
dashed canvas panel to the selected surface with a solid border. The state
ends when the files leave, are dropped or the drag is cancelled; a drag of
something that is not files leaves the zone at rest. LiveView's
`phx-drop-target` adds the files; without the hook a drop still works, with
no drop state. Register it beside the others:

```javascript
import ArmatureDropZone from "../../deps/armature/priv/static/armature-drop-zone.js"
```

### Reorderable lists

`reorderable_list` is an **organism** for a list a person puts in order. The
APG has no drag-and-drop pattern, so Armature's contract sets the keys.
Each `item` slot is one item in the order you keep, with an `id` and a
`label`, and holds what the row shows. Each row has a move button at its
inline start, a toggle named "Move" and the label, with the grip-vertical
icon. A visible hint above the list says how to use the keys.

- Space or Enter on a move button picks the item up and presses the button.
  Up and Down move it one place, Home and End to the top or bottom. Space or
  Enter drops it. Escape, a press elsewhere, or focus leaving the button
  puts it back.
- A drag that starts on a move button moves the item to the place under the
  pointer and drops it on release. A click with no drag picks up or drops.
- Every pick-up, move, drop and cancel is announced in a polite status,
  hidden visually: "Moved Invoices to position 3 of 7."

A drop where the item started sends nothing. Any other drop sends
`reorder_event` with `%{"id" => id, "position" => position}`, counted from 1.
Keep the order and redraw the list in it: your order is the truth, so a move
you refuse goes back, and you say why, such as with a toast. A redraw while
an item is picked up keeps it picked up, at the place the redraw gives it.

```heex
<.reorderable_list id="queues" label="Queue order" reorder_event="reorder">
  <:item :for={queue <- @queues} id={"queue-#{queue.id}"} label={queue.name}>
    {queue.name}
  </:item>
</.reorderable_list>
```

```elixir
def handle_event("reorder", %{"id" => "queue-" <> id, "position" => position}, socket) do
  {:noreply, assign(socket, queues: Queues.move(socket.assigns.queues, id, position))}
end
```

The words are `move_text` ("Move %{label}"), `hint_text`, `picked_text`,
`moved_text`, `dropped_text` and `cancelled_text`; the announcements take
the item's `%{label}`, its `%{position}` and the `%{count}` of items.

### The reorderable list hook

The `ArmatureReorderableList` hook does the moving. It moves the item in the
page while it is picked up, announces each step, and pushes the event on a
drop. Once the server has answered, the items stand in the order it drew,
and focus stays on the move button. Without the hook the move buttons do
nothing. Register it beside the others:

```javascript
import ArmatureReorderableList from "../../deps/armature/priv/static/armature-reorderable-list.js"
```

## Calendars and dates

`calendar` is an **organism**: a month grid for choosing a day, under the
grid of the ARIA Date Picker Dialog pattern. The application owns `month`,
any date in the month to show, and `selected`, and passes `today`, so the
grid never reads the clock. Days before `min` or after `max` are disabled:
they stay reachable and cannot be chosen. Choosing a day sends `event` with
`%{"id" => id, "date" => iso}`; the month buttons and keys that leave the
month send `navigate_event` with `%{"id" => id, "month" => iso}`, the first
of the month to show. The week starts on Sunday; set `week_start` to the ISO
day you want, such as 1 for Monday. The calendar never shows a month with
no day between `min` and `max`: a `month` outside them shows the nearer
bound's month, the
previous-month button is disabled in the month of `min` and the next-month
button in the month of `max`, like pagination's boundary buttons, and Page
Up and Page Down stop there. `month_names`, `weekday_names`,
`weekday_abbreviations`, `previous_label` and `next_label` set the words;
the weekday lists run Monday to Sunday whatever the week start.

```heex
<.calendar id="visit" month={@visit_month} today={@today} selected={@visit}
  min={@today} event="choose-visit" navigate_event="visit-month" />
```

```elixir
def handle_event("choose-visit", %{"date" => date}, socket),
  do: {:noreply, assign(socket, :visit, Date.from_iso8601!(date))}

def handle_event("visit-month", %{"month" => month}, socket),
  do: {:noreply, assign(socket, :visit_month, Date.from_iso8601!(month))}
```

A day is a square cell, `max(--armature-control-height-compact,
--armature-target-size)` on a side. Today has an inset ring in
`--armature-selected-cue`; the selected day has the `--armature-accent`
fill; a disabled day has a line through its muted number; the adjacent
months' days that fill the first and last weeks are muted numbers, not
buttons. The focus ring is drawn inside the cell.

`date_picker` is an **organism** that keeps the native date input of
`field`, with its keys and validation, and adds a calendar `icon_button`.
Armature hides the browser's picker indicator on every date and time input,
so a plain input is typed and this is how a person gets a calendar. The button opens a `calendar` in a
modal dialog below the input. Choosing a day fills the input and sends its
input and change events, so the form's `phx-change` sees it as typed. `min`
and `max` bound the input and disable the calendar's days outside them. The
application passes `today` and handles `navigate_event` by setting `month`;
`month` defaults to the month of the input's date, else today's.

```heex
<.form for={@form} id="task" phx-change="validate">
  <.date_picker field={@form[:due]} label="Due date" min="2027-01-01" today={@today}
    month={@due_month} navigate_event="due-month" />
</.form>
```

`combobox` is an **organism** for choosing one option, such as a related
record, from options the application filters as a person types: the APG
Combobox with a listbox popup and list autocomplete with manual selection.
It composes `field`, so it has the field's label, hint and errors, with a
clear `icon_button` at the input's inline end. The value is the chosen
option, never the typed words: the input shows `selected_label`, and a
hidden input submits `value` under the field's name. As the words change,
the hook sends `search_event` with the input's `id` and the `query`; set
`options` to the matches, as `{label, value}` or `{label, value, detail}`.
Choosing sets the hidden input and sends its input and change events, so
handle the form's `phx-change` by setting `value` and `selected_label`.

```heex
<.form for={@form} id="invoice" phx-change="validate">
  <.combobox field={@form[:customer_id]} label="Customer" selected_label={@customer_name}
    options={@customer_options} search_event="search-customers" />
</.form>
```

```elixir
def handle_event("search-customers", %{"query" => query}, socket),
  do: {:noreply, assign(socket, :customer_options, Customers.options_matching(query))}
```

The popup is a list below the input, at least as wide; it shows up to eight
options before it scrolls, and the option in visual focus has the
`--armature-selected` background. With no options it says "No matches".
A polite status announces the count. `no_matches_text`, `clear_label` and
`results_text` (a function of the count) are the words.

### The calendar hook

The server renders the month with one day as the grid's Tab stop, and each
day is a native button, so a click, Enter or Space chooses without the hook.
The `ArmatureCalendar` hook adds the movement keys. When the target day is in
another month, it sends `navigate_event` with that month and focuses the day
once the month renders. A LiveView patch keeps the focused day as the Tab
stop.

### The date and time hook

`input` gives a date, time or date and time (`datetime-local`) input the
`ArmatureDateTime` hook. The browser
draws an empty part as "yyyy" or "--" in ink and gives a page no way to
style one part, so the hook mutes the whole input: it sets `data-empty`
while every part is empty, and removes it once any part has a value. The
stylesheet draws a `data-empty` input in `--armature-muted`. Without the
hook every part is ink.

### The combobox hook

The `ArmatureCombobox` hook gives the combobox its keys, its popup and its
announcements; without it the input is a text field that submits nothing.
It sends `search_event` on each change of the words, places the popup below
the input, keeps focus in the input and marks the option in visual focus
with `aria-activedescendant` and `aria-selected`. When the application
renders new options, visual focus returns to the input. A redraw keeps the
popup open and the visual focus where it was.

### The date picker hook

The dialog is a native popover that the calendar button opens, so a click
opens it and a click outside or Escape closes it without the hook. The
`ArmatureDatePicker` hook places the dialog below the input, focuses the
input's date or today on opening, fills the input when a day is chosen,
wraps Tab inside the dialog and keeps the button's `aria-expanded` with the
dialog. Register these hooks beside the others:

```javascript
import ArmatureCalendar from "../../deps/armature/priv/static/armature-calendar.js"
import ArmatureDatePicker from "../../deps/armature/priv/static/armature-date-picker.js"
import ArmatureDateTime from "../../deps/armature/priv/static/armature-date-time.js"
import ArmatureCombobox from "../../deps/armature/priv/static/armature-combobox.js"

const liveSocket = new LiveSocket("/live", Socket, {
  hooks: { ArmatureToolbar, ArmatureList, ArmatureGrid, ArmatureMenu, ArmatureDialog, ArmatureToasts, ArmatureTabs, ArmatureCalendar, ArmatureDatePicker, ArmatureDateTime, ArmatureCombobox, ArmatureTree, ArmatureTreegrid, ArmatureSearch, ArmatureSplitter, ArmatureSlider, ArmatureFeed, ArmatureConversation, ArmatureAttachments, ArmatureComposer, ArmatureDropZone, ArmatureReorderableList, ArmatureTimestamp, ArmatureCopy },
  params: { _csrf_token: csrfToken },
})
```

The calendar hook imports `armature-roving.js`, the combobox hook
`armature-popover.js`, and the date picker hook both; they ship beside
them. None has other dependencies, inline script or `eval`.

## Dialogs

`dialog` is an **organism**: a modal dialog for a short task, such as a
small form, under the ARIA modal dialog pattern. Use it when the task must
finish or be abandoned before the person goes on. For the details of one
thing beside the work, use `sheet`; to confirm one action, use
`confirm_dialog`.

`title` names the dialog in its title bar, beside a Close `icon_button`
named by `close_label` ("Close") that sends `on_close`. The content follows,
and the optional `actions` slot holds the buttons that finish the task. The
caller owns `open`; `on_close` should set it to false. Name the field to
start on in `initial_focus` when the first control is not the right place to
start, as when a help link comes before the field.

```heex
<.dialog id="rename" open={@renaming} title="Rename the record" on_close="close_rename"
  initial_focus="rename-name">
  <.form for={@form} id="rename-form" phx-submit="rename">
    <.field id="rename-name" field={@form[:name]} label="Name" />
  </.form>
  <:actions>
    <.button variant="secondary" phx-click="close_rename">Cancel</.button>
    <.button type="submit" form="rename-form">Save</.button>
  </:actions>
</.dialog>
```

### Sheets

`sheet` is an **organism**: a dialog at the inline-end edge, the full height
of the viewport, for the details of one thing. It takes the attributes and
slots of `dialog` and its title bar stays at the top while the content
scrolls. A modal sheet, the default, behaves exactly as `dialog`.

Set `modal={false}` when the sheet follows a selection in the page and the
page must stay usable, as in a photo library where a person selects one
photo after another. The page is not dimmed or inert. Opening does not move
focus, so the person keeps their place; the sheet's controls follow in the
page's Tab order where you render it, so render it after the list it
describes. Escape closes it while focus is in it. Closing returns focus to
where it was when the sheet opened only if focus was in the sheet.

```heex
<.sheet id="photo" modal={false} open={@photo != nil} title={@photo && @photo.name}
  on_close="close_photo">
  <img src={@photo && @photo.url} alt={@photo && @photo.alt} />
</.sheet>
```

### Confirmation

`confirm_dialog` is a **molecule**: a modal question that asks a person to
confirm an action before it happens, under the ARIA alert dialog pattern. Use
it before an action that destroys data or cannot be undone. Do not use it for
forms, for information, or for an action that can be undone; undo is kinder
than a question.

`title` asks the question, such as "Remove Birch?", and names the dialog. The
content explains what will happen and describes the dialog; keep it to text.
Cancel comes first and takes focus when the dialog opens, because it is the
least destructive action. `confirm_label` names the action, such as "Remove",
and `cancel_label` defaults to "Cancel". `on_confirm` and `on_cancel` are the
buttons' `phx-click`: an event name or a `JS` command. `tone="error"` gives
Confirm the error fill for a destructive action. The `button` atom takes the
same `tone`: a primary button takes the error fill, and a secondary one the
error text.

The caller owns `open`. A typical flow is a row's `action_menu` whose
"Remove…" item asks the server to confirm: the server records what it is
confirming and renders the dialog open; `on_cancel` and `on_confirm` clear
it. After a removal the opener is gone with its row, so name the element
that should take focus in `return_focus`, such as the list's heading with
`tabindex="-1"`.

```heex
<.confirm_dialog
  id="remove-record"
  open={@removing != nil}
  title={"Remove #{@removing && @removing.name}?"}
  confirm_label="Remove"
  tone="error"
  on_confirm="remove"
  on_cancel="keep"
  return_focus="records-heading"
>
  <p>The record leaves the list and its history is deleted.</p>
</.confirm_dialog>
```

### The dialog hook

`dialog`, `sheet` and `confirm_dialog` are native `<dialog>` elements that
the `ArmatureDialog` hook shows when the server renders them open. A modal
one opens with `showModal()`, so it sits in the top layer over a dimmed
backdrop and the rest of the page is inert. Focus goes to the element named
by `initial_focus`, else to the first focusable element after the title bar,
else to Close (Cancel in a confirmation dialog). Tab and Shift+Tab wrap
between the first and last control. A non-modal sheet opens with `show()`
instead and leaves focus where it is. Escape clicks the dismiss control
(Close or Cancel), so the server receives `on_close` or `on_cancel` as if
from a click, and the dialog closes when the server renders it closed. Focus
then returns to the element that had it when the dialog opened, or to
`return_focus` when that element is gone. The dialog stays open across
LiveView patches.

A dialog needs the hook: without it, it never opens. Register it from
`priv/static/armature-dialog.js` beside the others:

```javascript
import ArmatureDialog from "../../deps/armature/priv/static/armature-dialog.js"

const liveSocket = new LiveSocket("/live", Socket, {
  hooks: { ArmatureToolbar, ArmatureList, ArmatureGrid, ArmatureMenu, ArmatureDialog },
  params: { _csrf_token: csrfToken },
})
```

The hook imports `armature-roving.js`, which ships beside it. It has no
other dependencies, no inline script and no `eval`, and sets no inline
styles.

## Toasts

`toast_group` is an **organism** that shows the Phoenix flash as toasts. Put
one in the application's layout, in place of Phoenix's generated
`flash_group`:

```heex
<.toast_group flash={@flash} />
```

The `info`, `success`, `warning` and `error` keys of the flash each become a
toast: the message in a `notice` of the same tone (info uses the neutral
tone) and a dismiss `icon_button` named "Dismiss". Other keys are not shown.
At most one toast of each kind shows, so a new message of a kind replaces the
one showing. The stack sits at the top inline-end corner of the viewport, in
the order error, warning, success, info from the top, and spans the width
inside the page gutter on a narrow viewport.

Errors sit in an assertive `alert` region; the other kinds sit in a polite
`status` region. Both regions render even when they are empty, so a screen
reader announces a toast when it arrives. A toast never takes focus.
Dismissing a toast sends `clear_event` with `%{key: kind}` and hides it. The
default, `"lv:clear-flash"`, is the event LiveView itself uses to clear a key
from the flash; pass your own event when the messages come from your own
state, as the catalogue does.

A connection toast, in the alert region, shows while LiveView is
disconnected after a client or server error and hides again when the socket
reconnects. It has no dismiss button. Its words are `connection_title`
("Connection lost") and `connection_label` ("Reconnecting…"), and
`dismiss_label` words the dismiss buttons.

### The toasts hook

The `ArmatureToasts` hook times the toasts. Every toast but an error
dismisses itself after `timeout` milliseconds (8000 by default), through its
own dismiss button, so the server hears the same event as a click. An error
stays until a person dismisses it (WCAG 2.2.1). The timer pauses while the
pointer is over the toast or focus is in it, resumes with the time left, and
restarts when the toast's message changes. When a person dismisses a toast
from its button, focus returns to the element that had it before focus
entered the stack. Without the hook every toast stays until dismissed.

```javascript
import ArmatureToasts from "../../deps/armature/priv/static/armature-toasts.js"

const liveSocket = new LiveSocket("/live", Socket, {
  hooks: { ArmatureToolbar, ArmatureList, ArmatureGrid, ArmatureMenu, ArmatureDialog, ArmatureToasts },
  params: { _csrf_token: csrfToken },
})
```

On a controller page there is no LiveView, so a toast shows its message but
its dismiss button does nothing; show controller flash with `notice` in the
page instead. The hook has no dependencies, no inline script and no `eval`.

## Feedback

`status` labels must express meaning in words, such as "Complete" or "Needs review".
Tones are `neutral`, `success`, `warning` and `error`.

`progress` is an **atom** for work that takes a while: an upload, a build,
provisioning. It is a native `progress` element named by its visible
`label`, a bar `--armature-space-2` tall that fills with the accent from the
inline start. With a `value` out of `max` (default 100) the label row shows
the rounded percentage at its inline end, or `value_label` for the
application's own words, such as "3 of 8 files"; the same words are the
bar's value text. Without a `value` the bar is indeterminate and an accent
segment moves along the track; with reduced motion it stands still. Progress
is not a live region: report the outcome with a `notice` or a toast.

```heex
<.progress id="upload" label="Uploading photos" value={@sent} max={@total}
  value_label={"#{@sent} of #{@total} photos"} />
<.progress id="provision" label="Provisioning" />
```

`meter` is an **atom** for a value in a known range that is not progress:
disk use, a score, a response time. It is a native `meter` element named by
its visible `label`, with `value` between `min` and `max` (default 0 and
100). The label row shows the rounded percentage of the range at its inline
end, or `value_label`; the same words are the meter's value text. The bar is
`--armature-space-2` tall with round ends and no border, on a
`--armature-line` track. With no `low`, `high` or `optimum` it is neutral and
fills in `--armature-ink`. With any of them its tone follows HTML's meter
element: the region holding `optimum` is good (`--armature-success-emphasis`),
the next region fair (`--armature-warning-emphasis`) and the furthest poor
(`--armature-error-emphasis`). Put the tone's meaning in the words, such as
"18 GB free, low", because colour is never the only cue. A meter is not a
live region.

```heex
<.meter id="storage" label="Storage free" value={@free_gb} max={64}
  low={10} high={30} optimum={64} value_label={"#{@free_gb} GB free"} />
```

`notice` defaults to static guidance with no live region. Set `result` when reporting
an outcome: non-error results use `role="status"`, errors use `role="alert"`.
Optional `title` and `actions` support explanation and recovery.

A success, warning or error notice never shows its tone by colour alone,
titled or not. An icon stands before its title and content, at the icon size
in the tone's emphasis colour and centred on the first line: circle-check,
triangle-alert or circle-alert. The notice also starts with its tone in words
for assistive technology, "Success", "Warning" or "Error", so a screen reader
hears "Warning" before the words and a result announces it. `tone_text`
replaces those words, for a translation. The icon is decorative. A neutral
notice has no icon and no tone words. Toasts show their notice's icon too.

```heex
<.notice id="saved-result" tone="success" result title="Saved">
  Your changes are saved.
  <:actions><.button variant="secondary">Continue</.button></:actions>
</.notice>
```

`empty_state` says what an empty list, panel or inspector means. Its
optional `title` says what is missing, for example "No items yet", and its
content explains why, or what would put something here. Leave out the title
when one message says it all, such as "Enquiries appear here as they
arrive."; the message then reads in `--armature-ink`. The title is bold text,
not a heading, so an empty state never changes the page's heading outline. The optional
`actions` slot holds the controls that move on, such as a button that adds
the first item or clears a search. It is not a live region: whatever emptied
the region announces itself, such as a result count, so the empty state is
not read twice. It has no surface or border of its own. It centres its words
on the surface of the region that holds it, so it fits a panel, a table's
scroll region or an inspector. The title is `--armature-text-base` at
`--armature-weight-emphasis` in `--armature-ink`; the explanation is
`--armature-text-control`, in `--armature-muted` after a title and
`--armature-ink` alone. `rest` forwards attributes,
such as LiveView bindings, to its outer element.

```heex
<.panel id="items" heading="Items">
  <.empty_state id="no-items" title="No items yet">
    Items you add appear here.
    <:actions><.button phx-click="add">Add an item</.button></:actions>
  </.empty_state>
</.panel>
```

## Arrangement

`stack`, `cluster` and `grid` accept an inner slot; `split` also requires a
`secondary` slot. They add only arrangement, without landmarks, colour or borders.
Grid and split minimum item width comes from `--armature-layout-min-width`;
items stack when there is insufficient width. Gaps use `--armature-space-4`.

```heex
<.split id="regions">
  <p>First region</p>
  <:secondary><p>Second region</p></:secondary>
</.split>
```

Give `split` a `resize_event` to add a separator between the regions, the
APG Window Splitter. The first region is the primary region, and `value` is
its share of the split's width, a whole percentage from `min` to `max`
(default 20 to 80). The separator is one Tab stop between the regions: Left
and Right move it by `step` (default 5), Home and End to `min` and `max`, and
a drag moves it with the pointer without moving focus. In a right-to-left
page the primary region is on the right, so Right makes it smaller. Each
settled position, after a key or on release after a drag, goes to
`resize_event` as `%{"value" => value}`. Keep it where you choose, such as in
the person's preferences, and render it back as `value`. `id` and
`separator_label` are required. When the split is too narrow for both regions
side by side, it stacks them and hides the separator. Register the
`ArmatureSplitter` hook. It imports `armature-roving.js`, which ships beside
it; if you copy hook files on their own, copy both.

```heex
<.split
  id="records"
  resize_event="resize_list"
  separator_label="Resize the list"
  value={@list_share}
>
  <.record_list records={@records} />
  <:secondary><.record_details record={@record} /></:secondary>
</.split>
```

Controls use target-size and control-height tokens, which default to at least
44px on coarse pointers and narrow screens. Consumers own accessible names,
unique ids, token contrast and complete workflow accessibility.

## Data browsing

### Native tables with independent controls

Use `table_frame` for rows with their own links, buttons or forms. It supplies
a caption, scroll region and header row. Put `table_heading` components in
`head` and one or more native table bodies in the default slot. The scroll
region takes Tab and scrolls with the arrows. Tab and Shift+Tab visit the
controls in order. Enter follows a link. Enter or Space on a sort button
sends the same key as `data_table`. Sorting alone here keeps native table
navigation. Use the grid in `data_table` for a single selection with arrow keys.

```heex
<.table_frame id="trees" caption="Trees">
  <:head>
    <.table_heading label="Name" sort_event="sort" sort_key="name"
      sort_by={@sort_by} sort_direction={@direction} />
    <.table_heading label="Notes" />
  </:head>
  <:empty :if={@trees == []}>No trees found.</:empty>
  <tbody :for={tree <- @trees} :key={tree.id}>
    <% open = MapSet.member?(@expanded, tree.id) %>
    <tr>
      <th scope="row"><.link href={tree.path}>{tree.name}</.link></th>
      <td>
        <.disclosure :if={tree.editable} controls={"notes-#{tree.id}"}
          expanded={open} phx-click="toggle" phx-value-id={tree.id}>
          Notes for {tree.name}
        </.disclosure>
      </td>
    </tr>
    <.table_detail :if={tree.editable} id={"notes-#{tree.id}"} expanded={open} colspan={2}>
      <.note_form tree={tree} />
    </.table_detail>
  </tbody>
</.table_frame>
```

Enter or Space toggles a disclosure without moving focus. `table_detail`
leaves a hidden target when closed and renders its contents only when open.
The caller supplies `note_form`, checks permissions on every event and keeps
drafts by record id on change. Native editing keys work in the open form.
Give a responsive heading and its cells the same class. Row headers share
cell padding and borders. The detail wraps within the visible scroll region.

### Data table

`data_table` uses a native table with a required caption (visible by default;
`caption_hidden` makes it screen-reader-only), scoped column headings and a
keyboard-reachable named scroll region. An empty list renders `empty_label`
in words instead of an empty table. Each `col` slot receives a row; `numeric`
right-aligns values with tabular numbers. A `sort_key` with `sort_event` renders
a native button sending `%{"key" => key}`. Only the active sortable heading
has `aria-sort`; the caller sorts the rows and supplies `sort_by` and
`sort_direction` (`"asc"` or `"desc"`). The sort button's name is
`sort_label`, a function from the column label (default "Sort by Name"), so a
translation controls the word order. Sticky headings return to normal flow
while the scroll region contains focus, so they cannot cover a keyboard target.

Supply `select_event` and the id of an existing inspector to enable selection.
Mark exactly one `col` slot `row_label`. Its visible content becomes a native
button whose accessible name is the row label, with `aria-controls` pointing
to the inspector. It sends `%{"id" => row_id}`; the entire row also responds
to pointer clicks. Each body row carries `aria-selected`, `"true"` on the
selected row. Focus within outlines the row; selection retains its surface
and inset accent bar without moving focus.

A table that sorts or selects is a grid: the table has the `grid` role,
named by its caption, and the `ArmatureGrid` hook. Its rows, cells and
headings keep their native elements, which take the `row`, `gridcell` and
`columnheader` roles inside a grid, so the markup does not repeat them. The
grid is the Tab stop, so its scroll region is not one. A table that only
shows data, with no `select_event` and no sortable column, stays a plain
table: a screen reader reads it with its own table commands, and its scroll
region stays a Tab stop for scrolling.

`rows` can also be a LiveView stream, for a table whose rows change a few
at a time. The rows keep the stream's DOM ids, and `row_id` (default: the
item's `:id`) gives the id that selection sends. The table looks and
behaves as it does with a list: the same keys, sorting, selection and focus.
A stream needs three things from the caller:

- **Sorting.** Stream the rows again in the new order with `reset: true`.
- **Selection.** A stream redraws only the rows you insert. When the
  selection changes, insert the row that was selected and the row that now
  is (`stream_insert/3`), so their selected state is redrawn.
- **Emptiness.** Only the browser knows whether rows remain, so the table
  always renders, with a hidden marker row in its body and the empty words,
  or the `empty` slot, beside it. The stylesheet shows the words in place of
  the table while the marker is the body's only row; the grid hook passes
  over the marker.

The table never counts its rows. Counts and pages come from the caller
(`total` and the paging attributes of `table_inspector`), so a stream
changes nothing there. Armature has no select-all.

```heex
<.data_table id="tenants" rows={@streams.tenants} caption="Tenants"
  sort_by={@sort_by} sort_direction={@sort_direction} sort_event="sort"
  select_event="select" selected_id={@selected_id} inspector_id="tenant">
  <:col :let={tenant} label="Name" sort_key="name" row_label>{tenant.name}</:col>
</.data_table>
```

```elixir
def handle_event("select", %{"id" => id}, socket) do
  previous = Tenants.get!(socket.assigns.selected_id)
  current = Tenants.get!(id)

  {:noreply,
   socket
   |> assign(:selected_id, id)
   |> stream_insert(:tenants, previous)
   |> stream_insert(:tenants, current)}
end
```

### The grid hook

The `ArmatureGrid` hook gives a sorting or selecting `data_table` the keyboard
model of the APG data grid. The grid is one Tab stop. Tab enters it on the
cell focused last; when that cell is gone, on the first cell of the selected
row; else on the first data cell. Shift+Tab and Tab leave it, so the toolbar
and pagination stay their own Tab stops. The header row is part of the grid.

- Up and Down move one row and Left and Right one column. Movement stops at
  the edges; it does not wrap.
- Home and End move to the first and last cell in the row. Ctrl+Home moves to
  the first cell in the grid, which is the first heading, and Ctrl+End to the
  last cell of the last row.
- A cell whose only content is one control, such as a sort button or the
  row-label button, gives focus to that control. Enter and Space activate it
  natively, so a sort heading sorts and keeps focus.
- In a selectable grid, selection follows focus between body rows: Up, Down,
  Ctrl+Home and Ctrl+End select the row the focus lands on, with the same
  click event a pointer sends, so the inspector and the polite selection
  status update. Left, Right, Home and End stay in the row and leave the
  selection alone, and focus in the header row never changes it. Enter and
  Space on a body cell select its row.
- The focused cell scrolls into view. After a LiveView re-render, such as the
  one a selection or a sort causes, focus and the Tab stop stay on the same
  cell, found by its row's id and its column. That holds when the re-render
  replaces the row's element, as a stream streamed again with `reset: true`
  does. Focus that a person moved out of the grid stays where they put it.

The hook adds nothing to any live region. Without it, the sort buttons and
row-label buttons are ordinary Tab stops. Register it beside the other hooks:

```javascript
import ArmatureGrid from "../../deps/armature/priv/static/armature-grid.js"

const liveSocket = new LiveSocket("/live", Socket, {
  hooks: { ArmatureToolbar, ArmatureList, ArmatureGrid },
  params: { _csrf_token: csrfToken },
})
```

Where this departs from the APG data grid: there is no Page Up or Page Down,
because `pagination` pages the records. A cell with more than one control,
which only a non-selectable table can have, is reached as a cell and its
controls stay ordinary Tab stops; the grid has no Enter-to-enter, Escape-to-
leave cell navigation. Use one control per cell in a sorting table. Like the
toolbar hook, it is plain JavaScript that imports `armature-roving.js`, with
no other dependencies, no inline script, no `eval` and no inline styles.
The default `row_id` reads `row.id`; override it with a function returning a
unique, DOM-safe identifier. Match `selected_id` to that function's return type.
A selectable table whose rows have no `:id` and no `row_id` raises a clear
error. A table without selection needs no identifier at all: rows without
one take their DOM ids from their position, such as `records-row-0`.

A selectable row contains **exactly one interactive element**, its row-label
button. All column content must be non-interactive, including the row label.
Declare action columns `interactive`; supplying one to a selectable table
raises a clear error. Rows needing further actions must use a non-selectable
table with explicit links or a details pattern instead. Row-label buttons
inherit cell typography with emphasis weight, no border or fill, and a minimum
24px target (44px on coarse pointers).

`table_toolbar`, `table_inspector` and `list_inspector` accept
`search_debounce={250}` (milliseconds, immediate by default),
`search_placeholder` and `search_maxlength`. Keep a descriptive
`search_label` even when a hint is present.

`table_toolbar` renders a labelled search form sending `%{"query" => query}`
to `search_event` on change or submit, an atomic polite result count from `total`,
and an optional `actions` slot. Searching is always the caller's responsibility.
Its words are attributes: `search_label` (default "Search records"),
`clear_label` for the clear button (default "Clear search") and `count_label`,
a function from `total` to the count text (default "1,234 results"), so a
translation controls the word order. `table_inspector` passes all three to its toolbar.
Register the `ArmatureSearch` hook: after a person presses the clear button,
or a `table_inspector` or `list_inspector` empty state's clear action, it moves
focus to the emptied search input. A query emptied any other way, such as by
the server, leaves focus where it is. Another button can be a clear action:
give it `data-clears` set to the search input's id.
`pagination` receives `page`, `pages`, `first`, `last`, `total` and `page_event`;
its named buttons send `%{"page" => page}`. At a boundary a button is
`aria-disabled="true"` with the disabled look and sends nothing, but stays
focusable, so the button that reached the first or last page keeps focus. For
an empty result set pass page 1 of 1 and range 0–0. Supplying `page_sizes` and
`size_event` adds a labelled select sending `%{"page_size" => size}`. Its range
is an atomic polite status, with grouping separators, such as "26–50 of 2,000".
`label` names the navigation (default "Table pages"), `previous_label` and
`next_label` are the buttons' visible text and accessible names (default
"Previous" and "Next"), and `page_size_label` labels the size select (default
"Records per page"). `range_label` is a function from `first`, `last` and
`total` to the range text (default "26–50 of 2,000"), so a translation
controls the word order and grouping. The buttons have the ids `<id>-previous`
and `<id>-next`. Phoenix delivers these event values as strings.

`inspector` is an `aside` named by its heading, with a stable `id` and
`tabindex="-1"` for skip-link access. It is never a live region. `record_header`
provides an h2, optional `context`, optional status in words and `actions`.

`table_inspector` is a **template**: it composes the complete data browsing
workflow rather than one semantic unit. It uses `split` to place the inspector
beside the table when there is room, then below it as the regions wrap. It
forwards the `col` slots, renders `actions` in the toolbar and `details` inside
the inspector. IDs derive from the template id, keeping the row-label buttons'
`aria-controls` and skip link connected to the actual landmark. Update
`selection_label` when selection changes; only this short status is announced,
without moving focus or announcing all details. Keep selection outside the
filtered and paged collection so it survives those operations. The skip link
reads `skip_label` (default "Skip to " followed by `inspector_title`), and
`sort_label` passes to the table.

When a search finds nothing (`rows` is empty and `query` is not), the table's
scroll region shows an `empty_state` instead of the table, with the id
`<id>-no-results`. Its title reads `no_results_title` (default "No matching
records"). Its explanation is `no_results_label`, a function from the query
to the text (default "No records match “query”."), so a translation controls
the word order. Its one action, `<id>-no-results-clear`, reads `clear_label`
and sends an empty `query` to `search_event`, as the toolbar's clear button
does. Clearing removes the toolbar's clear button in the same render, which
returns focus to the search input, so a keyboard user can type the next
search at once. The empty state is not a live region: the toolbar's count
already announces "0 results". Selection is unaffected, so the inspector
keeps the selected record while no results show. An empty collection with
no search keeps the table's `empty_label` words.

`list_inspector` is a **template** for the same workflow when records need
no columns, sorting or paging: a labelled search, a list of selectable rows
and the inspector beside it, stacking below it in a narrow container. The
caller owns `items`, `query` and selection. The toolbar search sends
`%{"query" => query}` to `search_event`, and clearing sends an empty query.
The list is a single-select `listbox` named by `list_label`, with
`aria-controls` pointing at the inspector. Each row is an `option` whose
`aria-selected` shows the selection; a click or Enter sends
`%{"id" => id}` to `select_event`. The `item` slot is the option's label and
accessible name; the optional `secondary` slot is a muted second line that
describes it (`aria-describedby`). Both receive the item. `item_id` maps an
item to its unique, DOM-safe identifier (default its `:id`; an item without
one raises). The rows are options rather than buttons because screen readers
in browse mode take the arrow keys for themselves on a list of buttons; a
listbox puts them in focus mode, so the arrows reach the list. A row is at least `--armature-table-row-height`
(44px) tall with `--armature-table-cell-padding` insets and a
`--armature-line` divider; its label is `--armature-text-control` at
`--armature-weight-emphasis` and its second line `--armature-text-micro` in
`--armature-muted`. Hover and focus show `--armature-hover`; a selected row
shows `--armature-selected` with a `--armature-cue-width` `--armature-accent`
bar on its leading edge, as a selected `data_table` row does, and keeps its
ring in forced colours. The skip link, selection announcement, no-results
empty state (`no_results_title`, `no_results_label`, `clear_label`) and focus
return are the same as `table_inspector`'s. With no query and no items, the
list shows `empty_label` (default "No records to display.").

```heex
<.list_inspector id="records" items={@items} list_label="Records"
  query={@query} search_event="search"
  selected_id={@selected_id} select_event="select"
  selection_label={@selection_label} inspector_title="Record details">
  <:item :let={record}>{record.name}</:item>
  <:secondary :let={record}>{record.group}</:secondary>
  <:details><.record_header :if={@selected} id="selected" title={@selected.name} /></:details>
</.list_inspector>
```

`list_row` is a **molecule**: one selectable row of a list, rendered as an
`li` with `role="option"`. Put rows in a `ul` with `role="listbox"`, an `id`,
an accessible name and `phx-hook="ArmatureList"`. Its content is the row's
label and accessible name; the optional `secondary` slot is a muted second
line that describes it. `selected` sets `aria-selected` and shows the
selected-row surface and marker bar. A click or Enter sends
`%{"id" => value}` to `select_event`. `rest` forwards other attributes. The
caller owns the selection. `list_inspector` builds its list from these rows,
so a consumer can compose its own list from the same part.

```heex
<ul id="trees" class="armature-list" role="listbox" aria-label="Trees" phx-hook="ArmatureList">
  <.list_row :for={tree <- @trees} id={"tree-" <> tree.id} value={tree.id}
    select_event="select" selected={tree.id == @selected_id}>
    {tree.name}
    <:secondary>{tree.kind}</:secondary>
  </.list_row>
</ul>
```

### The list hook

The `ArmatureList` hook gives the listbox the keyboard model of a mail or
file browser. The list is one Tab stop: Tab enters it on the selected option,
or on the first option when none is selected or the selected record is not
listed, and Shift+Tab leaves it. Up and Down move to the previous and next
option, and Home and End to the first and last. Movement stops at the ends;
it does not wrap. Selection follows focus: the option the focus lands on is
selected, by the same click event a pointer sends, so the inspector and the
polite selection status update. Space also selects the focused option, and
Enter selects it through LiveView's own `phx-keydown` binding. The focused
option scrolls into view and keeps focus and the tab stop across the
LiveView re-render. The hook adds nothing to any live region.

Without the hook, every option is a Tab stop and Enter or a click selects
it. Register the hook beside `ArmatureToolbar`:

```javascript
import ArmatureList from "../../deps/armature/priv/static/armature-list.js"

const liveSocket = new LiveSocket("/live", Socket, {
  hooks: { ArmatureToolbar, ArmatureList },
  params: { _csrf_token: csrfToken },
})
```

Like the toolbar hook, it is plain JavaScript that imports
`armature-roving.js`, with no other dependencies, no inline script, no `eval`
and no inline styles.

`data_table` takes an optional `empty` slot. When `rows` is empty it renders
the slot inside the scroll region in place of `empty_label`, which is how
`table_inspector` hosts its empty state. Put an `empty_state` there for your
own empty collections.

```heex
<.table_inspector id="records" rows={@rows} caption="Example records"
  query={@query} search_event="search" total={@total}
  sort_by={@sort_by} sort_direction={@sort_direction} sort_event="sort"
  selected_id={@selected_id} select_event="select"
  selection_label={@selection_label} inspector_title="Record details"
  page={@page} pages={@pages} first={@first} last={@last} page_event="page"
  page_sizes={[10, 25, 50]} page_size={@page_size} size_event="size">
  <:col :let={row} label="Name" sort_key="name" row_label>{row.name}</:col>
  <:col :let={row} label="Score" numeric sort_key="score">{row.score}</:col>
  <:details>
    <%= if @selected do %>
      <.record_header id="selected-record" title={@selected.name} context={@selected.id} />
    <% else %>
      <p>Select a record to see its details.</p>
    <% end %>
  </:details>
</.table_inspector>
```

The mountable catalogue (also served by `examples/preview.exs`) demonstrates this contract with 200 generated records,
search across the complete set, text and numeric sorting, 10/25/50 page sizes,
selection retained across search and paging, and the no-results empty state
(search for "no match"). Its theme controls exercise
the same table, hover, selected and focus tokens in light and dark modes.

## Times and identifiers

`timestamp` is an **atom** for a moment in words. It renders a `<time>`
whose `datetime` carries the exact moment in UTC, so the words can be short
and a machine still has the value. `at` is a `DateTime`, a `NaiveDateTime`
(taken as UTC), a `Date`, an ISO 8601 string such as recorded evidence, or
nil. `format` chooses the words:

| `format` | Words |
| --- | --- |
| `"date"` | September 26, 2026 |
| `"datetime"` (default) | September 26, 2026, 14:05 UTC |
| `"precise"` | September 26, 2026, 14:05:09 UTC |

```heex
<.timestamp at={@site.published_at} format="date" missing_text="Never published" />
<.timestamp at={@check.observed_at} label="Observed" />
<.timestamp id="last-seen" at={@device.seen_at} relative now={@now} />
```

With no moment it shows `missing_text`, "Not recorded" by default, and no
label. A string that is not a moment shows as it was recorded. Put your own
words in the slot for a form the three cannot give, such as a shorter one;
`datetime` still carries the exact moment. `message` renders its time this
way.

Set `relative` for how long ago or how far ahead: "just now" within a
minute either way, then whole minutes, hours and days, such as "5 minutes
ago" or "in 2 hours". The exact moment follows in `format`, in
parentheses, as muted words: "5 minutes ago (September 26, 2026, 14:05
UTC)". Every reader has the exact moment, so it never rests on a hover or
a `title` (see the Tooltip row in the roadmap). A relative timestamp needs
an `id` and `now`, the moment the server counts from; take it in your
LiveView when you render, never in a component. The month names, "UTC" and
the relative words are parameters, listed in the function's documentation.

### The timestamp hook

The `ArmatureTimestamp` hook keeps relative words current in the browser:
they change within a second of the next whole unit passing, and the server
never redraws to move a clock. One timer serves every timestamp on the
page. The element is `phx-update="ignore"`, so LiveView updates only its
`data-*` attributes; the hook copies the new moment and words from them.
Register it beside the others:

```javascript
import ArmatureTimestamp from "../../deps/armature/priv/static/armature-timestamp.js"
```

`identifier` is a **molecule** for a technical value shown exactly: a
record ID, a commit SHA, a digest or an address. It is a `<code>` in
`--armature-font-mono` at the size of the words around it, and it wraps
anywhere, so a long value never widens the page.

```heex
<.identifier value={@record.id} />
<.identifier id="release-sha" value={@release.sha} copy label="commit SHA" />
```

`copy` adds a copy button after it, an `icon_button` named "Copy" and
`label`: "Copy commit SHA". It needs an `id`. A copy says "Copied" in a
polite status after the button. When the clipboard is unavailable or
refuses, it says "Could not copy. Select the text to copy it." and selects
the value, so the reader can copy it another way. The words clear after 4
seconds, and a redraw does not clear them early. The words are
`copy_text` (with `%{label}`), `copied_text` and `failed_text`.

### The copy hook

The `ArmatureCopy` hook sits on an identifier with copy. It writes the
value to the clipboard and says how that went. Register it beside the
others:

```javascript
import ArmatureCopy from "../../deps/armature/priv/static/armature-copy.js"
```

## Density and facts

`data_table` and `table_inspector` accept `density="default"` (the default) or
`density="compact"`. Default cells use 12px × 16px insets and 44px rows;
compact cells use 6px × 16px insets and 34px rows. Row heights are minimums:
wrapping content may grow them. Narrow screens and coarse pointers retain
44px control targets in either density. Secondary cell text can use a `small`
element; it occupies its own line at 11px.

```heex
<.facts>
  <:fact label="Identifier">R-001</:fact>
  <:fact label="Score">42</:fact>
</.facts>
```

Facts render as a native description list with muted labels and tabular,
emphasised values. They hold no record state. The toolbar's decorative search
icon and named Clear search button are built in; clearing sends an empty
`query` to the same `search_event`. The clear button appears for a nonempty query.
When a render removes it, its `phx-remove` command moves focus to the search
input, so clearing leaves keyboard focus where the next search starts.

## Reference measurements

All names below have the `--armature-` prefix. Rem values use the browser's
16px default; they scale with the reader's font preferences. Row heights and
control sizes are minimums, allowing text to grow.

| Measurement | Token or component rule |
| --- | --- |
| Barlow 400/600, system fallback, swap loading | `font-sans`, `weight-normal`, `weight-emphasis`; optional `armature-fonts.css` |
| Body 14px, line height 1.5 | `text-base`, `line-height` |
| Cells, buttons, notices, search 13px | `text-control` |
| Hints, context, counts, ranges and fact labels 12px | `text-small` |
| Table headings, cell metadata and status chips 11px | `text-micro` |
| Record title 20px/600; inspector heading 14px/600 | `text-heading`, `text-base`, `weight-emphasis` |
| Numbers and counts tabular | Numeric cells, facts values, toolbar counts and pagination use `font-variant-numeric: tabular-nums` |
| Buttons: 32px minimum, 6px × 12px, 5px radius, 1px border | `control-height-compact`, `space-control`, `space-3`, `radius-base`, `border-width` |
| Buttons: accent/paper primary; paper secondary; subtle hover; 6px icon gap | Button variant rules, `hover-mix`, `space-control` |
| Icon buttons: square, 32px; coarse/narrow at least 44px; pressed surface, cue border and 3px lower bar | `control-height-compact`, `target-size`, `selected`, `selected-cue`, `cue-width` |
| Icons: 16px square in the current colour | `text-large`; `currentColor` stroke |
| Toolbar: 8px between groups, 4px within a group, 1px decorative separators | `space-2`, `space-1`, `border-width`, `line` |
| Inputs/selects: 36px minimum, 7px × 10px, 5px radius, control border | `control-height`, `space-input`, `space-detail`, `radius-base`, `control-border` |
| Toolbar fields: 32px minimum | `control-height-compact`; compact vertical inset in the search rule |
| Select chevron; native in forced colours | `chevron-size`, `chevron-angle`, `chevron-stop`; forced-colour appearance override |
| Status: 11px/600, 2px × 7px, 4px radius, 1px line border, tone background, no wrap | `text-micro`, `weight-emphasis`, `space-half`, `space-input`, `radius-small`, `border-width`, tone rules |
| Notice: unfilled, 3px rule, 11px × 14px, 13px, title 600 | `cue-width`, `space-notice`, `space-text`, `text-control`, `weight-emphasis`; accent/warning/error rule colours |
| Table headings: 11px/600, muted/canvas, 10px × 16px, sticky | `text-micro`, `weight-emphasis`, `muted`, `canvas`, `space-detail`, `space-4`; heading rule |
| Default cells: 13px, 12px × 16px, 44px rows | `text-control`, `table-cell-padding`, `table-row-height` |
| Compact cells: 6px × 16px, 34px rows | `table-cell-padding-compact`, `table-row-height-compact`; `data-density="compact"` |
| Rows: 1px line dividers, hover/focus surface, selected surface and 3px inset accent bar | `border-width`, `line`, `hover`, `selected`, `cue-width`, `accent`; first-cell shadow |
| Secondary cell line: muted, 11px | `td small`, `muted`, `text-micro` |
| Inline sorting with faint arrow, stronger on hover/active | `.armature-table > thead .armature-button`, `sort-opacity`, `opacity-full`, active heading rule |
| Toolbar: 8px × 16px, bottom divider, actions at end | `space-2`, `space-4`, `border-width`, `line`; action auto margin |
| Search: 240px, decorative leading icon, named clear action inside | `search-width`; search layout and Clear search button |
| Pagination: 10px × 16px, top divider, 12px muted tabular range, compact buttons | `space-detail`, `space-4`, `border-width`, `line`, `text-small`, `muted`, `control-height-compact` |
| Composition/panels: paper, 1px line border, 6px radius | `paper`, `border-width`, `line`, `radius-panel` |
| Inspector: about 290px, canvas, left divider, 20px padding | `inspector-width`, `canvas`, `border-width`, `line`, `space-panel`; stacks in a narrow container |
| Record header: 20px padding, bottom divider, 12px muted context | `space-panel`, `border-width`, `line`, `text-small`, `muted` |
| Facts: 12px muted labels, tabular values/600, 10px pair gap | `text-small`, `muted`, `weight-emphasis`, `space-detail` |
| Focus: 3px outline and 3px offset; headings never obscure it | `focus-width`, `focus-offset`, `focus`; headings become static during keyboard interaction |
| Targets: at least 24px; coarse/narrow at least 44px | `target-size` media override and minimum dimensions, in both densities |
| Reflow at 400% zoom; navigation above content; tables scroll locally | Responsive shell and grouped navigation, zero content minimum width, overflow table region, container stacking |
