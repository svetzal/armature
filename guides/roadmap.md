# Component roadmap

This guide compares Armature with the component list of
[shadcn/ui](https://ui.shadcn.com/docs/components), read on 2026-12-04, and
with the WAI-ARIA APG patterns (see [APG coverage](#apg-coverage)), and
orders the missing components that fit the charter by their value to Bedrock,
Roost and the Bedrock system template. It is one living document: update it
when a component ships or a judgement changes. All ten are built;
nothing after them is a commitment. Since 2026-12-09 the candidates come from
what the consumer applications build for themselves, not from shadcn (see
[From the consumer applications](#from-the-consumer-applications)).

Each new component also needs its entry in `UX-CONTRACT.md` and a matching
component in armature-egui, so a row's cost counts both libraries.

## How to read the inventory

- **Has**: Armature has a component that does the same job under the same
  name, or under a name the table gives.
- **Equivalent**: Armature covers the job differently, usually with a native
  element, a CSS mechanism or a composition of existing parts.
- **Missing**: Armature has nothing for the job. The row judges charter fit,
  the level the component would take, what it would compose and its WAI-ARIA
  APG pattern.

The value judgement comes from what the three consumers render today. In
each repository's source on 2026-12-04:

- Bedrock has its own `menu_item`, `side_sheet` and `progress_bar`
  components, seven browser `data-confirm` prompts and checkbox inputs.
- Roost has hand-built graph tabs (`beam-tabs`) and a checkbox.
- The system template has checkbox and date inputs, `<details>` disclosures
  and a `data-confirm` prompt.
- All three render Phoenix flash messages with their own markup.

## Top ten

1. **Checkbox.** Built. `field` already had a checkbox type when this
   roadmap was first written, which the first version missed. Its contract
   entry and keyboard tests are now in place.
2. **Toast (flash).** Built as `toast_group`.
3. **Dialog.** Built as `dialog`.
4. **Sheet.** Built as `sheet`, modal or non-modal.
5. **Tabs.** Built as `tabs`, with manual activation because Roost's graph
   groups render on the server.
6. **Switch.** Built as the `switch` type of `field`.
7. **Radio group.** Built as `radio_group`.
8. **Progress.** Built as `progress`.
9. **Spinner and button busy state.** Built as `spinner` and the `busy`
   state of `button`. Skeleton follows only if a consumer shows a measured
   need.
10. **Collapsible (disclosure).** Built as `collapsible`, on the
    `disclosure` atom. An accordion is a stack of them.

After the ten, `calendar` and `date_picker` are built (Stacey approved them
on 2026-12-08), and so are the `datetime-local` type for `input` and
`field`, the `breadcrumb` molecule and the `combobox` organism, which the
charter's domain-informed forms need for choosing a related record.

Next, by Stacey's decision on 2026-12-08, relayed by the coordinator: tree
view, treegrid, window splitter, slider, meter and feed, in that order, all
before the conversation components. The `tree_view` and `tree_grid` organisms and
the window splitter, on `split`, the slider, as `field` with
`type="range"`, the `meter` atom and the `feed` organism are built. They come from the APG coverage below,
not from shadcn, which has no tree.

Then, by Stacey's decision relayed by the coordinator on 2026-12-08, the
conversation components: the `message` molecule, with Bubble and Marker
folded in, and the `conversation` organism, the message scroller. Both are
built, and so is the `composer` organism, in a later round; see below.

Then, by Stacey's decision relayed by the coordinator on 2026-12-08, the
`attachments` organism and the `trace` molecule. Both are built. After
them the coordinator asked for the next gaps worth having, one contract
section at a time; the `composer` came first, because Bedrock has a
working one and it completes the conversation components.

### From the consumer applications

On 2026-12-09 Stacey decided, relayed by the coordinator, that the next
components come from what Armature's consumer applications already build for
themselves, not from shadcn's list. Each one has its contract section first,
so armature-egui can build to the same behaviour. In this order, all are
built for 0.6.0:

1. **`timestamp` atom**, from the times Bedrock, Roost and another consumer
   format by hand. A relative time shows the exact moment beside it in muted
   words, never on hover: the same reasoning that leaves Tooltip out. The
   `ArmatureTimestamp` hook keeps the relative words current in the browser,
   so no LiveView refreshes a time on a timer. `message` now renders its
   time with it.
2. **`identifier` molecule**, for record IDs, SHAs and digests, with an
   optional copy button. It is a molecule because the copy button composes
   `button` and `icon`. Bedrock's and Roost's own versions take their value
   as a slot; Armature's takes `value`, and Roost's "as recorded" display of
   a raw value is the application's own words, not a mode.
3. **`step_list` molecule**, from Bedrock's progress steps and another
   consumer's flow, each step waiting, current, running, done or failed in
   words. `trace` is rebuilt on its step markup. A horizontal row layout,
   which one consumer draws, is not built: in a row the state words do not
   fit, and a step's state would rest on its icon alone. It waits for a
   design that keeps the words.
4. **`radio_group` descriptions and cards.** An option's one-line
   description describes its radio, and a cards layout draws each option as
   a card a click anywhere on checks. The radios stay native.
5. **`drop_zone` organism**, for uploads, with a "Choose files" control that
   is the native file input. It pairs with `attachments`, which lists the
   files.
6. **`reorderable_list` organism**, a list put in order by dragging a move
   button or with the keys. The APG has no drag-and-drop pattern, so the
   contract sets the keys: Space or Enter picks up, the arrow keys move,
   Space or Enter drops, Escape puts it back, and each step is announced.
   The application's redraw is the order.

### Bedrock's conversation and Armature's

Bedrock's `chat_message`, `conversation` and `NewestInView` hook are the
working versions these come from. Bedrock is unchanged. To adopt the
Armature versions, Bedrock would change these things:

- **`chat_message` to `message`.** The `side` values are the same. `from`
  is required for a start or end message. Both of Bedrock's live screens
  already name the speaker on every start and end message, and put system
  messages, which have no speaker, on the center side, which needs none. `note` is the same slot. A time needs `time` and `datetime`
  together. Bedrock's `data-role` passes through as a global attribute.
  The look moves from Bedrock's Tailwind classes to Armature's tokens:
  paper and recessed surfaces with a line border instead of cream and
  panel with a two-pixel rule.
- **`conversation` to `conversation`.** The name, `id`, `label`,
  `messages` (a list or a stream), `row_id` and the slot are the same.
  `empty` becomes `empty_text`. Drop `aria-live="polite"`: the log role
  is already a polite live region. The log's id becomes `<id>-log`, since
  `<id>` is now the wrapper that holds the log and the jump control.
  Register `ArmatureConversation` in place of the colocated
  `.NewestInView` hook.
- **Going to the newest after a send.** Bedrock's
  `scroll_to_newest_message(socket, id)` pushes a server event after the
  message is saved. Armature's `show_newest/2` is a JS command on the
  control that sends, such as
  `phx-submit={JS.push("send") |> Organisms.show_newest(id)}`, so it needs
  no server push and no handler in the view.
- **What Bedrock gains.** The jump control with its count, and a margin of
  `--armature-target-size` for "at the newest" in place of Bedrock's 48
  pixels.
- **What stays in Bedrock.** The "Thinking…" status and the retry row sit
  outside the log, as they do now; they are not messages.

- **`message_composer` to `composer`.** `field`, `label` and the textarea
  attributes are the same, and Armature's hint says the same thing. The
  send button moves inside the component: drop Bedrock's own Send button
  and pass `send_disabled` where Bedrock disables it while the assistant is
  answering. Register `ArmatureComposer` in place of `MessageComposer`.
  Bedrock's `"message_composer:sent"` push is not needed: reset the form in
  the submit handler, as LiveView blurs the box while a submit is on its
  way. `"message_composer:focus"` becomes `JS.focus/1` on the box, or no
  step at all: the hook returns focus to the box after a send.

## APG coverage

shadcn's list was the first source of candidates. This table is the second:
every pattern in the
[WAI-ARIA APG pattern list](https://www.w3.org/WAI/ARIA/apg/patterns/), read
on 2026-12-08, with Armature's status. **Left out** means Armature will not
build it, for the reason given; the other statuses read as in the inventory.

| APG pattern | Armature | Status | Notes |
| --- | --- | --- | --- |
| Accordion | `collapsible` | Equivalent | A stack of disclosures, each its own Tab stop. APG's optional arrow keys between headers are not used. |
| Alert | `notice`, `toast_group` | Has | An error notice is an alert region; toasts follow the UX contract. |
| Alert and Message Dialogs | `confirm_dialog` | Has | The alert dialog, with focus on Cancel. |
| Breadcrumb | `breadcrumb` | Has | |
| Button | `button`, `icon_button` | Has | Toggle buttons through `pressed`. |
| Carousel | — | Left out | It hides content and can move on its own; no operator task needs it. |
| Checkbox | `field` checkbox | Has | Dual-state. The mixed state waits for a "select all" group. |
| Combobox | `combobox` | Has | Listbox popup, list autocomplete with manual selection. |
| Dialog (Modal) | `dialog`, `sheet` | Has | `sheet` is also non-modal. |
| Disclosure | `disclosure`, `collapsible` | Has | |
| Feed | `feed` | Has | Loads more at either end; keeps the reader's place. A conversation is a log, not a feed: see the UX contract. |
| Grid | `data_table`, `table_inspector` | Has | The data grid, cell by cell. The layout grid is not used. |
| Landmarks | `app_shell`, `side_nav`, `top_bar`, skip links | Has | Banner, navigation and main, with a skip link to the page heading. |
| Link | `link` | Has | |
| Listbox | `list_row`, `list_inspector` | Has | Single select, selection follows focus. Multi-select waits for a need. |
| Menu and Menubar | `action_menu` | Equivalent | The menu, opened from a menu button. A menubar is left out: web operators use navigation and menu buttons. |
| Menu Button | `action_menu` | Has | |
| Meter | `meter` | Has | The native meter, neutral or toned by its thresholds and optimum. |
| Radio Group | `radio_group`, `theme_switch` | Has | |
| Slider | `field` with `type="range"` | Has | Single thumb, horizontal, on a native range input. |
| Slider (Multi-Thumb) | — | Left out | A native input has one thumb; two sliders serve until a product needs one control. |
| Spinbutton | `input` number | Equivalent | The native number input, with the keys in the UX contract. |
| Switch | `field` switch | Has | |
| Table | `data_table` | Has | A table that only shows data is a plain table with a scroll region. |
| Tabs | `tabs` | Has | Manual activation. |
| Toolbar | `toolbar` | Has | |
| Tooltip | — | Left out | The native `title` only. Revisit only with a WCAG 1.4.13 design. A relative `timestamp` shows its exact moment as words beside it for the same reason. |
| Tree View | `tree_view` | Has | Single-select and multi-select, with children the application loads on expand. |
| Treegrid | `tree_grid` | Has | Single-select on rows; rows and cells take focus; sorts within each parent. |
| Window Splitter | `split` | Has | An optional separator between the two regions; the application keeps the position. |

`reorderable_list` has no row: the APG has no drag-and-drop pattern. Each
move button is an APG toggle Button, and the UX contract sets the keys.

## Inventory

| shadcn/ui | Armature | Status | Notes |
| --- | --- | --- | --- |
| Accordion | `collapsible` | Equivalent | A stack of `collapsible`s, each its own Tab stop, with no arrow keys between them. |
| Alert | `notice` | Has | Static guidance, or a reported result in a status or alert region. |
| Alert Dialog | `confirm_dialog` | Has | APG Alert Dialog. |
| Aspect Ratio | — | Equivalent | CSS `aspect-ratio` on the consumer's media. No component needed. |
| Attachment | `attachments` | Has | An organism: a named group around a list of files, each ready, uploading or in error, with an optional link and remove button. It goes in a message's note or beside a form. No APG pattern; upload progress is a `progress`, and nothing is a live region. |
| Avatar | — | Missing | Weak fit. An image with initials as fallback, an atom. No consumer shows a need. |
| Badge | `status` | Has | Both libraries call it `status`. |
| Breadcrumb | `breadcrumb` | Has | A navigation landmark with an ordered list of `link` atoms; the current page is plain text with `aria-current`. It wraps on a narrow screen instead of collapsing. |
| Bubble | `message` | Equivalent | Folded into `message`: the surface of a start or end message. Reactions are left out. |
| Button | `button` | Has | Primary and secondary, `tone="error"`. |
| Button Group | `toolbar` group, `cluster` | Equivalent | A toolbar group when the buttons are one widget; a cluster when they are separate. |
| Calendar | `calendar` | Has | A month grid with the APG Date Picker Dialog's keys; the application owns the month and the day. |
| Card | `panel` | Has | Panel is the considered surface. |
| Carousel | — | Missing | No fit. Hides content and moves on its own; no operator task needs it. |
| Chart | — | Missing | No fit now. A chart is a business composition or a separate library; Armature's job is the frame around it. |
| Checkbox | `field` with `type="checkbox"` | Has | Native checkbox with label, hint and errors. |
| Code Block | — | Missing | Weak fit. A `pre` region with a copy button would fit; syntax highlighting would add a JavaScript dependency. Molecule from `icon_button`, with a focusable named scroll region and a status for "Copied", as `identifier` has for one value. No APG pattern. Need: none shown; Bedrock has only the inline `code` atom and its owners are not technical. |
| Collapsible | `collapsible`, `disclosure` | Has | The application owns the open state, so a redraw never closes it. |
| Combobox | `combobox` | Has | The APG Combobox with a listbox popup and list autocomplete with manual selection; the application filters on the server. An organism on `field`, with a hook. |
| Command | — | Missing | Weak fit. A command palette is an application feature; it could compose Combobox later. |
| Context Menu | `action_menu` | Equivalent | A right-click menu hides actions from keyboard and touch users; the menu button shows them. |
| Data Table | `data_table`, `table_inspector` | Has | Sorting, selection, paging and the keyboard grid. |
| Date Picker | `date_picker` | Has | The native date input with a calendar button that opens `calendar` in a dialog. |
| Dialog | `dialog` | Has | APG Dialog (Modal); shares its hook with `confirm_dialog`. |
| Direction | — | Equivalent | The stylesheet uses logical properties, so right-to-left follows the document's `dir`. |
| Drawer | `sheet` | Equivalent | A bottom drawer is a mobile variant of the same dialog. |
| Dropdown Menu | `action_menu` | Has | APG Menu Button. |
| Empty | `empty_state` | Has | |
| Field | `field` | Has | Label, hint and errors bound to text, select and textarea. |
| Hover Card | — | Missing | No fit. Hover-only content fails keyboard and touch users. |
| Input | `input` | Has | |
| Input Group | `table_toolbar` search | Equivalent | The search field has a clear button inside it. A general input with prefix and suffix waits for a need. |
| Input OTP | — | Missing | Weak fit. One native input with `autocomplete="one-time-code"` serves the job better than split boxes. |
| Item | `list_row` | Has | |
| Kbd | — | Missing | Fits, small. An atom that marks up a key name with `<kbd>`. Value only if a consumer documents shortcuts. |
| Label | `label` | Has | |
| Marker | `message` with `side="center"` | Equivalent | A quiet centred line in the log, such as a day or photos arriving. A transient status such as "Thinking…" stays outside the log as a status. |
| Menubar | — | Missing | No fit. A desktop-application menu bar; web operators use navigation and menu buttons. |
| Message | `message` | Has | A molecule: an article with the speaker in words, an optional time, the words, a status and a note, at the start or end side. |
| Message Scroller | `conversation` | Has | A named, focusable `log` that follows the newest message while the reader is at it and shows a jump control with a count when they have scrolled back. Log, not feed: see the UX contract. The `composer` is where the reader writes the next message. |
| Native Select | `select` | Has | |
| Navigation Menu | `side_nav`, `grouped_nav`, `top_bar` | Equivalent | Armature's navigation is a rail and a grouped picker, not a fly-out mega menu. |
| Pagination | `pagination` | Has | |
| Popover | — | Equivalent | The native popover API, which `action_menu` uses. A general popover waits for a need that is not a menu or a dialog. |
| Progress | `progress` | Has | A native progress bar with a visible label and an indeterminate state. |
| Questionnaire | — | Missing | Poor fit now. A multi-step wizard is close to the business compositions the charter leaves out, and `radio_group`, `field`, `progress` and `button` already compose it. Organism if ever built; each step a fieldset. Need: weak; Bedrock asks one free-text question at a time. |
| Radio Group | `radio_group`, `theme_switch` | Has | Native radios in a fieldset; `theme_switch` is one fixed radio group. |
| Resizable | `split` | Has | A `split` with a `resize_event` has a separator to drag or move with the keys: the APG Window Splitter. |
| Scroll Area | — | Equivalent | Native scrolling with focusable scroll regions, as `data_table` does. Custom scrollbars hurt more than they help. |
| Select | `select` | Equivalent | The native select. A custom listbox select costs much and adds little. |
| Separator | toolbar and menu separators | Equivalent | Inside composites. A standalone divider is CSS on the consumer's layout. |
| Sheet | `sheet` | Has | Modal, or non-modal for a sheet that follows a selection. |
| Sidebar | `app_shell`, `side_nav` | Has | |
| Skeleton | — | Missing | Weak fit for now. See top ten #9. |
| Slider | `field` with `type="range"` | Has | The APG Slider on a native range input, with a unit in the value text. |
| Spinner | `spinner`, `button` busy | Has | A polite status ring, and a busy state for buttons. |
| Switch | `field` with `type="switch"` | Has | APG Switch on a native checkbox. |
| Table | `data_table` | Has | A table that only shows data is a plain table with a scroll region. |
| Tabs | `tabs` | Has | APG Tabs with manual activation; see the UX contract. |
| Textarea | `textarea` | Has | |
| Toast | `toast_group` | Has | Phoenix flash as toasts; see the UX contract's rules. |
| Toggle | `icon_button` with `pressed` | Has | |
| Toggle Group | `toolbar`, `theme_switch` | Equivalent | Pressed buttons in a toolbar for many-of; a radio group for one-of. |
| Tooltip | — | Missing | Deliberately left out: the native `title` only, as the component guide explains. Revisit only with a WCAG 1.4.13 design. |
| Trace | `trace` | Has | A molecule from `disclosure`, `spinner` and `icon`: the APG Disclosure over an ordered list of steps, collapsed by default, each step running, done or failed in words, and a step with details a disclosure of its own. It goes in a message's note. |
| Typography | tokens, `eyebrow`, `page_heading` | Equivalent | The type scale is in the tokens; the base stylesheet styles prose. |

Components from the consumer applications have no shadcn row. They are:

| Consumer need | Armature | Status | Notes |
| --- | --- | --- | --- |
| A moment in words | `timestamp` | Has | An atom: a `<time>` in UTC, absolute or relative, with the exact moment beside a relative time. The `ArmatureTimestamp` hook keeps relative words current. |
| A technical value | `identifier` | Has | A molecule: the value in the monospace face, wrapping anywhere, with an optional copy button and a polite status for the outcome. |
| The stages of work | `step_list` | Has | A molecule: an ordered list of steps, each waiting, current, running, done or failed in words. `trace` draws its steps with the same markup. A horizontal row layout is not built. |
| Choices that need explaining | `radio_group` descriptions and cards | Has | A description per option, tied with `aria-describedby`, and a cards layout of native radios. |
| An upload | `drop_zone` | Has | An organism: a named group with a "Choose files" control on the native file input. It pairs with `attachments`. |
| An order a person sets | `reorderable_list` | Has | An organism: move buttons for pointer and keys, a polite status for each step, and the server's redraw as the order. No APG pattern. |
