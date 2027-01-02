# Changelog

All notable changes to Armature are recorded in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
Until 1.0.0, a minor version can change the public surface.

## [Unreleased]

### Added

- A design library for OpenPencil, `design/Armature.fig`, with the tokens and
  every component from atoms to templates. Design screens with it in an
  application's own document, and propose components in it before they are
  built. See `guides/design-library.md`. The file is in the repository, not in
  the Hex package.
- `scripts/design-tokens.exs` writes the token contract, or an application's
  overrides of it, for OpenPencil to import.
- `Armature.Tokens.Values.defaults/0` returns the shipped token stylesheet
  (`priv/static/armature.css`) as text, compiled into the library. Prepend it
  to your overrides and pass the result to `evaluate/1` to check token
  contrast in a test that reads no file.

### Changed

- `Armature.Tokens.Values.read/1` and `check!/1` use the compiled-in defaults
  instead of reading `priv/static/armature.css` on every call. Results are
  unchanged; consumer stylesheet paths are still read on every call.
- The catalogue reads `:token_stylesheets` each time its Tokens page is opened,
  not when any catalogue page mounts. Component pages open faster, and a
  missing file fails on the Tokens page instead of on every catalogue page.
- The test suite that runs on every build no longer reads, globs, writes or
  compiles files, and no longer starts the catalogue's endpoint. Checks
  against real files, compiled examples and the running catalogue are in a
  separate suite: `mix test test integration_test`. CI runs that suite every
  night, and a release is not published to Hex unless it passes.
- The tree, table row and date rules behind `tree_view`, `tree_grid`,
  `data_table` and `date_picker` moved to internal modules. Rendered output
  is unchanged.
- The bodies of the molecules and organisms moved to internal modules, one for
  each component family. The public functions of `Armature.Components.Molecules`
  and `Armature.Components.Organisms` and their rendered output are unchanged.
  Two undocumented helpers were removed from `Molecules`: `resolve_field/2` and
  `field_descriptions/4`.
- The cell model of the grids (positions, tab stops, movement keys and focus
  recovery) moved from `armature-grid.js` and `armature-treegrid.js` into
  `armature-roving.js`. If you copy hook files on their own, refresh
  `armature-roving.js` together with both grid hooks; the new grid hooks do
  not load with an older `armature-roving.js`.
- CI runs on the current major versions of its GitHub Actions: `checkout` v7,
  `cache` v6, `setup-node` v7 and `upload-artifact` v7. `setup-node` v4 and
  `upload-artifact` v4 targeted the deprecated Node 20 runtime.
- The slider and splitter hooks now import `armature-roving.js`, and the menu
  and tree hooks use its new type-ahead search. If you copy hook files on
  their own, put the current `armature-roving.js` beside `armature-slider.js`
  and `armature-splitter.js`, and refresh it together with `armature-menu.js`
  and `armature-tree.js`; the new hooks do not load without it.
- Type-ahead in `tree_view` ignores case the same way on every machine. It
  followed the machine's locale before.
- The arrow keys on a slider with `step="any"` move by 1 from the current
  value, such as 33.3 to 34.3. They went to a whole number before.

### Fixed

- A disabled `segmented_control` shows its words again. Each choice was
  covered by a box with a thick dashed border. Refresh the stylesheet.
- `tree_grid` keeps focus on the focused row or cell when a redraw replaces
  a row whose element had already left the page. Focus was lost to the page
  before.
- `Armature.Tokens.Values.check!/1` no longer adds `:1` to the error of a pair
  that has no contrast ratio. The message now reads, for example,
  `Unsupported or unresolved colour: oklch(0 0 0), requires 4.5:1`.
- The server renders a slider's value, words and fill as the browser settles
  them, so they no longer change when the page loads. A value between steps
  goes to the nearest step from the minimum, a tie going up, and never past
  the last step that fits. A step of zero no longer raises; a step that is
  not a positive number counts as 1. `step="any"` keeps the value as given. A
  maximum below the minimum counts as the minimum. A tiny value shows as
  `0.00001`, not `1.0e-5`.
- The slider hook reads a limit or step that is not a number, such as `2x`,
  as not set, as the server and the browser do.
- End on a slider already at its last step sends no `change` event when that
  step falls short of the maximum.
- The first render of a relative `timestamp` drops a part second ahead of now,
  as the hook does: 59.5 seconds ahead reads "just now", not "in 1 minute".

## [0.10.0] - 2026-12-13

### Upgrading from 0.9

Refresh the stylesheet. The new `.armature-segmented-control` fieldset
contains `.armature-segmented-control-options` and a label with
`.armature-segmented-control-option` for each radio. Theme switch labels
also gain `.armature-segmented-control-option` and retain their existing
class. All existing attributes and calls still work. No hook is required.

### Added

- `segmented_control` offers one choice among short text options. The caller
  supplies the group name, option labels and selected value. The native
  radios share one Tab stop. The arrow keys select and wrap, and Space
  chooses the focused option. The selected pill has an inset border and
  accent fill. A dashed track marks a disabled group. The enclosing form
  handles changes. The theme switch keeps its icons, labels and behaviour.

### Changed

- The baseline examples are reorganised internally, one module for each
  demonstration that owns state. `Armature.Catalogue.BaselineExamples`, the
  catalogue, every `#example-*` id and every event are unchanged.

## [0.9.0] - 2026-12-12

### Upgrading from 0.8

No selector, attribute or hook changed, and no call needs migration. Refresh the
stylesheet for the fix below. `.armature-table-scroll` and
`.armature-list-scroll` are now `position: relative`, so anything you position
absolutely inside one is placed against the scroll region.

### Added

- GitHub Actions publishes the [static component catalogue](https://vetzal.ca/armature/)
  to GitHub Pages after validation on main. Each component has a direct link,
  examples, usage notes and links to related components.
- The `armature-design` agent skill, in `usage-rules/skills/`, guides an agent
  in composing a screen from Armature components. Its reference holds complete
  example screens. To install it, add `skills: [package_skills: [:armature]]` to
  `usage_rules` in your `mix.exs` and run `mix usage_rules.sync`.

### Fixed

- On a narrow screen, a wide table with a menu or icon button in its rows no
  longer makes the whole page scroll sideways. Refresh the stylesheet.

## [0.8.0] - 2026-12-12

### Upgrading from 0.7

Existing `data_table`, `tree_grid` and `table_inspector` calls keep their
selectors, attributes, stream behaviour and keyboard model. No existing
selector or attribute needs migration. If you import all components, check
for local functions named `table_frame`, `table_heading` or `table_detail`.

Refresh the stylesheet for `.armature-table-detail` and scoped row headers
(`.armature-table > tbody > tr > th[scope="row"]`). The new native composition
uses no hook. The optional search attributes set `phx-debounce`,
`placeholder` and `maxlength` on the search input. Keep the existing hooks
for any grids and search toolbars you use, including in inspector templates.

```javascript
import ArmatureGrid from "../../deps/armature/priv/static/armature-grid.js"
import ArmatureSearch from "../../deps/armature/priv/static/armature-search.js"
import ArmatureTreegrid from "../../deps/armature/priv/static/armature-treegrid.js"
```

Register each applicable import under its own name in the LiveSocket
`hooks` object. If you copy JavaScript by hand, refresh the hook files and
their three shared modules listed under Changed.

### Added

- Compose a native table with `table_frame`, `table_heading` and
  `table_detail`. Sortable headings expose their order. Links, actions
  and independently disclosed forms keep native Tab order and editing
  keys. Closed detail rows retain an empty hidden target. Open details
  wrap inside the visible width. Row headers share cell padding and borders.
- `table_toolbar`, `table_inspector` and `list_inspector` accept optional
  `search_debounce` in milliseconds, `search_placeholder` and
  `search_maxlength`. The default search still sends changes immediately.

### Changed

- Updated the project lockfile to Phoenix 1.8.18 and Plug 1.20.6 after
  Hex flagged the previous Phoenix version. Consumer dependency ranges
  are unchanged.

- Two shared modules ship in `priv/static` beside the hooks:
  `armature-popover.js`, which places the menu, combobox and date picker
  popovers, and `armature-tree-row.js`, which holds what the tree and
  treegrid hooks share. Neither is a hook, and neither has a default export.
  `armature-roving.js` now also holds the grids' cell helpers and the Tab
  wrap of the dialog and date picker. The dialog, date picker and combobox
  hooks now import sibling modules, as the menu, tree and treegrid hooks do
  more of. A bundler follows the imports; if you copy hook files by hand,
  copy `armature-roving.js`, `armature-popover.js` and
  `armature-tree-row.js` beside them.
- `radio_group` without an id or a FormField now names `radio_group`, not
  `field`, in the error it raises.

### Fixed

- On a right-to-left page, `action_menu` now aligns its menu to the
  trigger's start edge, its right edge, as the guide says. It aligned to
  the left edge before.
- `combobox` and `date_picker` without an id or a FormField now raise an
  `ArgumentError` that names the component and says an id is needed, in
  place of a generic error.
- `date_picker` takes its value from the FormField only when `value` is nil,
  as `field` and `combobox` do.

## [0.7.0] - 2026-12-09

Closes four gaps from Bedrock's use of Armature: stream-fed tables, notices
that show their tone without colour, an empty state without a title, and
step lists in their own words. This minor release changes the public
surface; read "Upgrading from 0.6" first.

### Upgrading from 0.6

#### Notice markup and test selectors

- A notice's title, content and actions now sit inside
  `.armature-notice-body`. A success, warning or error notice has an
  `.armature-icon` before that body and lays the two out with flexbox. A
  neutral notice has no icon, but its content is still inside the body.
  Replace `.armature-notice > div` with `.armature-notice-body > div`,
  `.armature-notice > .armature-notice-title` with
  `.armature-notice-body > .armature-notice-title`, and
  `.armature-notice > .armature-notice-actions` with
  `.armature-notice-body > .armature-notice-actions`. Selectors without
  `>` (`.armature-notice .armature-notice-title`) keep working.
- The whole text of a success, warning or error notice now starts with its
  tone in words ("Success", "Warning" or "Error", in an `.armature-sr-only`
  span). A test that compares the notice's whole text, or reads it with a
  text matcher anchored at the start, must allow for them, or read
  `.armature-notice-body > div` instead. `tone_text` changes the words.
- `toast_group`'s toasts and its connection notice are notices, so they get
  the icon, the body wrapper and the tone words too.

#### Tokens

- `--armature-success-emphasis` and `--armature-warning-emphasis` have two
  new required contrast pairs each: 3:1 against `--armature-paper` and 3:1
  against `--armature-canvas`, because the tone icons are drawn on the
  page's surface, not on the tone's background. The shipped values pass in
  both themes. If your theme overrides either emphasis token, or paper or
  canvas, run `Armature.Tokens.Values.check!/1` against it: it now fails
  until the override reaches 3:1 on both surfaces.

#### Table stripes

- `data_table`'s stripe rule is now
  `.armature-table-striped > tbody > tr:where(:nth-child(even of :not([hidden])))`.
  It counts only rows that show, so a hidden row (such as a stream-fed
  table's marker row) does not shift the stripes.
- Its specificity drops from that of
  `.armature-table-striped > tbody > tr:nth-child(even)` to that of
  `.armature-table-striped > tbody > tr`. A host rule with that same or
  higher specificity, later in the cascade, now wins over the stripe on
  even rows. A host rule that targeted the old selector to change the
  stripe still wins, but it counts hidden rows; set
  `--armature-stripe` instead.
- The `:nth-child(… of …)` form needs Chrome or Edge 111, Firefox 113 or
  Safari 9. An older browser drops the rule and shows no stripes.

#### Empty state and step list

- `empty_state` with no `title` draws its content in `--armature-ink`, not
  `--armature-muted`. With a title it is unchanged.
- A `step_list` step without a `state` is now valid and renders no
  `.armature-step-state`, no icon and no `.armature-step-<state>` class.
  Before, it was a compile warning and failed at render. A step with
  `state_text` but no `state` raises `ArgumentError`.

#### Hooks

- No new hooks. `ArmatureGrid` changed: it skips hidden rows and gives
  focus back after a stream redraw. A bundler that reads
  `deps/armature/priv/static/` picks it up. If you copied
  `armature-grid.js` into your assets by hand, copy it again.

#### Catalogue

- `Armature.Catalogue.Examples` has an optional `streams/1` callback. A
  catalogue module that wraps `BaselineExamples` must delegate `streams/1`
  as well, or the baseline's stream-fed `data_table` example gets its rows
  as a list.

### Added

- `data_table` and `table_inspector` take a LiveView stream as `rows`, as
  well as a list. Before, a stream raised "streams can only be consumed
  directly by a for comprehension". A stream's rows keep its DOM ids, and
  `row_id` (default: the item's `:id`) gives the id that selection sends.
  Sorting, selection, focus and the grid keys behave as with a list. Only
  the browser knows whether a stream has rows left, so a stream-fed table
  always renders: its body holds a hidden marker row
  (`.armature-table-stream-marker`), and the empty words, or the `empty`
  slot, sit beside the table in `.armature-table-stream-empty`. The
  stylesheet shows them in place of the table while the marker is the
  body's only row. To sort, stream the rows again with `reset: true`; when
  the selection changes, insert the rows that were and are now selected
  again, because a stream redraws only the rows it is given. The table
  never counts its rows, so counts and pages still come from the caller.
  The contract records this as a Phoenix-only mechanism.
- A success, warning or error `notice` shows a tone icon (circle-check,
  triangle-alert or circle-alert, in the tone's emphasis colour) and starts
  with its tone in words for assistive technology ("Success", "Warning",
  "Error"; `tone_text` replaces them). Before, a notice without a title
  showed its tone by colour alone, which fails WCAG 1.4.1. A neutral notice
  is unchanged. Toasts, which show a notice, gain the icon too.
- `--armature-success-emphasis` and `--armature-warning-emphasis` must reach
  3:1 against `--armature-paper` and `--armature-canvas`, as the tone icons
  are drawn on the host's surface. The shipped values reach it in both
  themes; an override that does not fails `Armature.Tokens.Values.check!/1`.
- `empty_state`'s `title` is optional, so one message with no title is a
  whole empty state. Alone, the message reads in `--armature-ink`; after a
  title it stays `--armature-muted`. The title was never a heading, so the
  page's heading outline does not change either way.
- A `step_list` step's `state_text` says its state in its own words, such
  as "Waiting for attention" or "Not yet verified", in place of the list's
  word for that state. The state still sets the icon, emphasis, colour,
  current step and polite status.
- A `step_list` step's `state` is optional. A step without one is an
  ordered stage: no state words, no icon and no space for them, and never
  current. `state_text` without a `state` raises `ArgumentError`. `trace`
  is unchanged: its steps still require one of its three states.
- `Armature.Catalogue.Examples` has an optional `streams/1` callback. The
  catalogue streams the items it returns through its own socket and passes
  them to render callbacks as `@streams`. The baseline's `data_table`
  example adds a stream-fed table; a catalogue that wraps
  `BaselineExamples` should delegate `streams/1` too, or that table takes
  its rows as a list.

### Changed

- A notice's title, content and actions sit inside
  `.armature-notice-body`, after the tone icon. A selector such as
  `.armature-notice > div` no longer reaches its content; use
  `.armature-notice-body > div`. The notice's text now includes its tone
  words, so a test that compares a notice's whole text sees them.
- The `ArmatureGrid` hook passes over hidden rows, such as a stream-fed
  table's marker row, when it moves focus or chooses the Tab stop.
- The `ArmatureGrid` hook gives focus back to the same cell after a patch
  that replaces the focused row's element, as a stream streamed again with
  `reset: true` does. It now keeps whether focus is in the grid from focus
  events, because such a patch removes the focused element before the hook
  hears of the update. It gives focus back only when focus has fallen to
  the page's body, so focus a person moved elsewhere stays there.
- A striped table counts only the rows that show, so a hidden row does not
  shift its stripes. The stripe rule's specificity drops to that of
  `.armature-table-striped > tbody > tr`, below hover and selection, as
  before.

## [0.6.1] - 2026-12-09

A fix for 0.6.0. Nothing in the public surface changes: every class,
attribute and hook is the same. The listed components' markup has no
whitespace between its parts, so a test that compares their rendered HTML
or text exactly can see fewer spaces and line breaks.

### Fixed

- A `timestamp` in a marker (`message` with `side="center"`) or in a
  message's words showed on its own line, with a blank line between it and
  the words after it. The words of a message and a marker keep their own
  line breaks, and the timestamp's markup had line breaks of its own around
  the time. `timestamp` now adds no line breaks or spaces around its words,
  in all its forms.
- `link`, `button` (busy or not), `spinner`, `icon_button` and
  `identifier` with a copy button had the same fault in a message's words
  or a marker: a line break inside their markup showed as a line break.
  They now add none. Their look elsewhere does not change, because each
  lays out its parts with flexbox, which ignores that whitespace.
- The message example in the catalogue has a marker that starts with a
  timestamp and a marker that ends with a link.

## [0.6.0] - 2026-12-09

Five components and radio group descriptions and cards, all from
Armature's consumer applications by Stacey's decision on 2026-12-09, with
four new LiveView hooks. This minor release changes the public surface; read "Upgrading from
0.5" first.

### Upgrading from 0.5

#### Test selectors

- `trace` draws its steps with `step_list`'s markup. Replace
  `.armature-trace-step` with `.armature-step`,
  `.armature-trace-step-<state>` with `.armature-step-<state>` (for
  example `.armature-step-done`), `.armature-trace-row` with
  `.armature-step-row`, `.armature-trace-title` with `.armature-step-title`
  and `.armature-trace-state` with `.armature-step-state`. The trace's own
  `.armature-trace`, `.armature-trace-steps` and `.armature-trace-details`
  classes stay, and its step ids, disclosure ids and words do not change.
  The steps list also carries `.armature-step-list`.

#### Message times

- `message`'s `datetime` now goes through `timestamp`. The `<time>`
  element's `datetime` attribute is the moment in UTC, not the string you
  passed: `2026-12-08T05:42:00-05:00` renders as
  `datetime="2026-12-08T10:42:00Z"`. A test that asserts the attribute
  with your original offset must assert the UTC form.
- A date and time without an offset (`2026-12-08T05:42:00`) is read as UTC.
  Pass an offset, or `DateTime.to_iso8601/1` of a `DateTime`, if the time
  is local.
- A `datetime` that is not an ISO 8601 date and time or date no longer
  reaches the page: the `<time>` keeps your `time` words and has no
  `datetime` attribute. Give machines an ISO 8601 value.

#### Hooks to register

0.6.0 adds four hooks: `ArmatureTimestamp`, `ArmatureCopy`,
`ArmatureDropZone` and `ArmatureReorderableList`. None imports another
file. Register each one that your pages use, beside the hooks from 0.5:

```javascript
import ArmatureTimestamp from "../../deps/armature/priv/static/armature-timestamp.js";
import ArmatureCopy from "../../deps/armature/priv/static/armature-copy.js";
import ArmatureDropZone from "../../deps/armature/priv/static/armature-drop-zone.js";
import ArmatureReorderableList from "../../deps/armature/priv/static/armature-reorderable-list.js";

let liveSocket = new LiveSocket("/live", Socket, {
  hooks: {
    // ...the hooks you already register...
    ArmatureTimestamp,
    ArmatureCopy,
    ArmatureDropZone,
    ArmatureReorderableList
  },
  params: { _csrf_token: csrfToken },
});
```

- `ArmatureTimestamp` keeps a `relative` timestamp's words current. Without
  it, the words stay as the server drew them.
- `ArmatureCopy` does the copying for an `identifier` with `copy`. Without
  it, the copy button does nothing.
- `ArmatureDropZone` shows the drop state while files are dragged over a
  `drop_zone`. Without it, dropping still uploads and "Choose files" still
  works, but the zone does not change while files are over it.
- `ArmatureReorderableList` does all moving in a `reorderable_list`, by
  pointer and by keyboard. Without it, the list cannot be reordered.

#### New names in `use Armature.Components`

`use Armature.Components` now also imports `timestamp/1`, `identifier/1`,
`step_list/1`, `drop_zone/1` and `reorderable_list/1`. A module that uses
Armature and defines or imports its own function with one of those names
and arity fails to compile at the call. Rename your component, or move to
Armature's.

#### Moving your own components to Armature's

- `identifier` takes the text as the required `value` attribute, not as a
  slot: `<.identifier value={@sha} />`. A copy button needs `copy`, an `id`
  and a `label` that says what it copies; `identifier` raises
  `ArgumentError` without them.
- `timestamp` takes the moment as `at` (a `DateTime`, `NaiveDateTime`,
  `Date` or ISO 8601 string). A `relative` timestamp needs an `id` and
  `now`, the moment it counts from, and it raises `ArgumentError` without
  them or with a date and no time.
- `drop_zone` takes the upload's `@uploads.<name>` entry and renders its
  `live_file_input` for you. Remove your own file input for that upload.

### Added

- `timestamp` atom: a moment in words as a `<time>` that carries the exact
  moment in UTC. Three forms (`date`, `datetime`, `precise`), the
  application's own words in the slot, an optional `label`, words for a
  missing moment (`missing_text`, "Not recorded"), and recorded words that
  are not a moment shown as recorded. `relative` says "5 minutes ago" and
  shows the exact moment beside it in words; the new `ArmatureTimestamp`
  hook keeps the words current in the browser. Its contract is in
  `UX-CONTRACT.md`.
- `identifier` molecule: a technical value shown exactly in the monospace
  face, wrapping anywhere. `copy` adds a copy button named for what it
  copies (`label`); the new `ArmatureCopy` hook writes the value to the
  clipboard and says "Copied", or that it could not copy, in a polite
  status. It is a molecule, not an atom, because its copy button composes
  `button` and `icon`.
- `step_list` molecule: the stages of a piece of work or a flow, each
  waiting, current, running, done or failed in words, with an optional
  detail and optional numbers. The current step, or else the first running
  one, carries `aria-current="step"`; a running step's words are a polite
  status.
- `radio_group` option descriptions and a cards layout. A keyword option's
  `:description` is one line under its label that describes its radio
  through `aria-describedby`. `layout="cards"` draws each option as a card
  in equal columns that stack on a narrow row; a click anywhere on a card
  checks its radio. The radios stay native, and `{label, value}` options
  and the default list layout are unchanged.
- `drop_zone` organism: where a person drops files to upload, with a
  "Choose files" control, a label in the secondary button's style around the
  upload's visually hidden `live_file_input`, so the keyboard path is the
  native file input. The `hint` and `errors` describe the zone and the
  control. The new `ArmatureDropZone` hook shows the drop state while files
  are dragged over it. Pair it with `attachments` to list the files.
- `reorderable_list` organism: a list a person puts in order by dragging
  an item's move button or with the keys (Space or Enter picks up, the
  arrow keys, Home and End move, Space or Enter drops, Escape puts it
  back). Every pick-up, move, drop and cancel is announced in a polite
  status. A drop pushes `reorder_event` with the item's `id` and its new
  `position`, and the server's redraw is the order. The new
  `ArmatureReorderableList` hook does the moving. The APG has no
  drag-and-drop pattern, so the contract sets the keys.
- A `grip-vertical` icon, from Lucide 1.58.0, for the reorderable list's
  move buttons.
- The catalogue has an upload for examples, `@uploads.catalogue_files`,
  passed to every example beside `@state`.

### Changed

- `message` renders its time with `timestamp`. Its `datetime` must be an
  ISO 8601 date and time or date, and the `<time>` carries it in UTC, such
  as `2026-12-08T10:42:00Z` for `2026-12-08T05:42:00-05:00`.
- `trace` draws its steps with `step_list`'s markup, so the two cannot
  drift. Its keys, states, words and appearance are unchanged. Test
  selectors change: `.armature-trace-row`, `.armature-trace-title` and
  `.armature-trace-state` are now `.armature-step-row`,
  `.armature-step-title` and `.armature-step-state`, and a step's
  `.armature-trace-step-<state>` class is `.armature-step-<state>`.

## [0.5.1] - 2026-12-08

0.5.0 never reached Hex: its release run failed in the browser tests, so
the publish step did not run. 0.5.1 is the first version on Hex with the
0.5.0 changes. Read 0.5.0's "Upgrading from 0.4" below before you upgrade
from 0.4.

### Fixed

- CI installs WebKit, which runs the slider's right-to-left tests.
- Four browser tests that failed only on CI's Linux runner now test the
  same behaviour there: the space before AM/PM is the locale's own, the
  log's scroll keys are read after the scroll ends, the pressed icon button
  is clicked after LiveView connects, and the font weight test has time
  for every catalogue page.

## [0.5.0] - 2026-12-08

Not published to Hex. 0.5.1 replaces it.

Many new components, each with its entry in the UX contract shared with
armature-egui, and nineteen new LiveView hooks. This minor release changes
the public surface; read "Upgrading from 0.4" first.

### Upgrading from 0.4

#### Test selectors

- A selectable `data_table` row carries the selection as `aria-selected` on
  the row. The row-label button no longer has `aria-pressed`. Replace
  `button[aria-pressed=true]` in a table with `tr[aria-selected=true]`.
- `pagination` marks Previous on the first page and Next on the last page
  `aria-disabled="true"` instead of `disabled`, and the button stays
  focusable. Replace `button[disabled]` with `[aria-disabled=true]`.
- `pagination`'s buttons have the ids `<id>-previous` and `<id>-next` and
  no `aria-label`; their names are "Previous" and "Next", not "Previous
  page" and "Next page". Replace `button[aria-label='Next page']` with
  `#<id>-next`.
- The classes `.armature-sort`, `.armature-sort-hint` and
  `.armature-row-select` are gone. Select a sort button with
  `.armature-table thead .armature-button` or `th[aria-sort] .armature-button`,
  and a row's selection button with `.armature-clickable-row .armature-button`.
- A sorting or selecting table's scroll region is no longer a Tab stop; the
  grid is.
- `grouped_nav`'s narrow-screen form has `phx-submit` only. A test that sent
  a change to it should submit it.

#### Hooks to register

0.4.0 shipped one hook, `ArmatureToolbar`. 0.5.0 adds `ArmatureList`, `ArmatureGrid`, `ArmatureMenu`, `ArmatureDialog`, `ArmatureToasts`, `ArmatureTabs`, `ArmatureDateTime`, `ArmatureSearch`, `ArmatureCalendar`, `ArmatureDatePicker`, `ArmatureCombobox`, `ArmatureTree`, `ArmatureTreegrid`, `ArmatureSplitter`, `ArmatureSlider`, `ArmatureFeed`, `ArmatureConversation`, `ArmatureAttachments`, `ArmatureComposer`. Each
component that names a hook still works with Tab, Enter and Space without
it, but its arrow keys and focus handling need it. Register all of them:

```javascript
import ArmatureToolbar from "../../deps/armature/priv/static/armature-toolbar.js";
import ArmatureList from "../../deps/armature/priv/static/armature-list.js";
import ArmatureGrid from "../../deps/armature/priv/static/armature-grid.js";
import ArmatureMenu from "../../deps/armature/priv/static/armature-menu.js";
import ArmatureDialog from "../../deps/armature/priv/static/armature-dialog.js";
import ArmatureToasts from "../../deps/armature/priv/static/armature-toasts.js";
import ArmatureTabs from "../../deps/armature/priv/static/armature-tabs.js";
import ArmatureDateTime from "../../deps/armature/priv/static/armature-date-time.js";
import ArmatureSearch from "../../deps/armature/priv/static/armature-search.js";
import ArmatureCalendar from "../../deps/armature/priv/static/armature-calendar.js";
import ArmatureDatePicker from "../../deps/armature/priv/static/armature-date-picker.js";
import ArmatureCombobox from "../../deps/armature/priv/static/armature-combobox.js";
import ArmatureTree from "../../deps/armature/priv/static/armature-tree.js";
import ArmatureTreegrid from "../../deps/armature/priv/static/armature-treegrid.js";
import ArmatureSplitter from "../../deps/armature/priv/static/armature-splitter.js";
import ArmatureSlider from "../../deps/armature/priv/static/armature-slider.js";
import ArmatureFeed from "../../deps/armature/priv/static/armature-feed.js";
import ArmatureConversation from "../../deps/armature/priv/static/armature-conversation.js";
import ArmatureAttachments from "../../deps/armature/priv/static/armature-attachments.js";
import ArmatureComposer from "../../deps/armature/priv/static/armature-composer.js";

let liveSocket = new LiveSocket("/live", Socket, {
  hooks: {
    ArmatureToolbar,
    ArmatureList,
    ArmatureGrid,
    ArmatureMenu,
    ArmatureDialog,
    ArmatureToasts,
    ArmatureTabs,
    ArmatureDateTime,
    ArmatureSearch,
    ArmatureCalendar,
    ArmatureDatePicker,
    ArmatureCombobox,
    ArmatureTree,
    ArmatureTreegrid,
    ArmatureSplitter,
    ArmatureSlider,
    ArmatureFeed,
    ArmatureConversation,
    ArmatureAttachments,
    ArmatureComposer
  },
  params: { _csrf_token: csrfToken },
});
```

Several hooks import `armature-roving.js` from beside them. A bundler that
reads the hooks from `deps/` or `vendor/` follows that import; if you copy
hook files by hand, copy `armature-roving.js` too.

#### Other breaking changes

- `grouped_nav`'s narrow-screen picker no longer navigates when the select
  changes. It has a Go button and sends `destination` on submit. Its prompt
  default is "Choose a destination" (pass `prompt` to keep the old words),
  and its hint default is "Choose a page, then Go.".
- `Armature.Registry.snapshot/2` returns an `%Armature.Registry.Snapshot{}`
  and `Armature.Tokens.all/0` returns `%Armature.Tokens.Token{}` structs.
  Field access keeps working; bracket access (`token[:name]`) does not. A
  hand-built snapshot map passed to a check must become the struct.
- `Armature.Tokens.Values.check!/1` fails when a required contrast pair
  depends on a declaration it cannot evaluate, instead of passing. Keep
  contract colour overrides on the documented theme selectors.
- Every date, time and date and time input hides the browser's picker
  indicator. Use `date_picker` where a person needs a calendar.
- A panel's heading uses `--armature-weight-emphasis`.


### Added

- A `composer` organism, with the `ArmatureComposer` hook: where the
  reader writes their next message, a labelled text area and a Send button
  inside the application's form. Enter, Ctrl+Enter and Cmd+Enter send;
  Shift+Enter and Alt+Enter start a new line. Enter belongs to an input
  method while it composes and does nothing when the message is only
  spaces or Send is disabled. Focus returns to the box after a send.
  Register the hook in your LiveSocket.

- A `trace` molecule: the steps behind a reply, such as an agent's tool
  calls and reasoning. A disclosure, collapsed by default, over an ordered
  list of steps; each step is running, done or failed, in words as well as
  an icon, and a step with details is a disclosure of its own. The
  application owns what is open.

- An `attachments` organism, with the `ArmatureAttachments` hook: files
  that go with a message or a form, as a named group around a list. Each
  file shows its name, kind and size, and is ready (a link when it has an
  `href`), uploading (progress named "Uploading" and its name) or in error
  (its words and the circle-alert icon). With `remove_event` each file has
  a remove button, and the hook keeps focus in place when a file leaves.
  Register the hook in your LiveSocket.

- A `file` icon in the base set, from Lucide 1.58.0.

- A `message` molecule: one turn in a conversation. `side` is `"start"`
  for someone other than the reader, `"end"` for the reader, or
  `"center"` for a marker such as a day line. A start or end message is an
  article that requires its speaker in words and reads speaker, time,
  words, status and note; an error status says what went wrong in words
  as well as colour. Bubble and Marker are folded into it.

- A `conversation` organism, the message scroller, with the
  `ArmatureConversation` hook: a named, focusable `log` of messages from a
  list or a stream. It opens at the newest message, keeps the newest in
  view while the reader is within `--armature-target-size` of it, and
  leaves a reader who has scrolled back where they are, with a jump
  control that counts the messages that arrived since. `show_newest/2`
  sends it to the newest from a JS command, such as after a send. Register
  the hook in your LiveSocket.

- A `feed` organism, the APG Feed: a list of articles that loads more at
  either end as a person reads, such as an activity stream, with the
  `ArmatureFeed` hook. Each article is a Tab stop, labelled by its `byline`
  slot and described by its `body` slot. Page Down and Page Up move between
  articles and, past either end, ask for more through `load_event`; Ctrl+End
  and Ctrl+Home leave the feed. Focus or a scroll that reaches the first or
  last article also asks. While `loading` is set the feed is busy and shows
  a spinner at that end. Around each redraw the hook keeps focus, keeps the
  articles in view in place, and keeps the feed at its end when its end was
  in view. A feed with nothing to show says "No items". Register the hook
  in your LiveSocket.

- A `meter` atom on the native `meter` element: a value in a known range,
  such as disk use or a score, named by its visible label. The label row
  shows the rounded percentage of the range, or `value_label`, which is
  also the value text. With no `low`, `high` or `optimum` it is neutral;
  with them its tone follows HTML's meter regions, drawn in the success,
  warning and error emphasis colours in every browser. Round ends and no
  border keep it apart from `progress`.

- A slider: `field` with `type="range"`, the APG Slider on a native range
  input, with the `ArmatureSlider` hook. `min`, `max` and `step` default to
  0, 100 and 1, and `unit`, such as `"%"`, follows the value in the label
  row and in the value text. The track fills in accent from the minimum to
  the thumb; the fill and the value words follow the thumb as it moves. The
  hook gives every browser the same keys: Right and Up increase, Left and
  Down decrease, mirrored in a right-to-left page; Page Up and Page Down move
  a tenth of the range; Home and End go to the ends. An invalid slider
  draws the error border of other invalid inputs. Register the hook in
  your LiveSocket.

- A separator for `split`, with the `ArmatureSplitter` hook: the APG Window
  Splitter. Give `split` a `resize_event`, an `id` and a `separator_label`;
  `value` is the first region's share of the width, a whole percentage from
  `min` to `max` (default 20 to 80). Left and Right move it by `step`
  (default 5), Home and End to the ends, and a drag moves it without moving
  focus. Each settled position goes to `resize_event`, and the application
  renders it back. A narrow split stacks its regions and hides the
  separator. The settled position is a class, so the split renders no
  inline style; during a drag the hook sets the first region's width from
  script, so it follows the pointer, and clears it on release.
  Register the hook in your LiveSocket.

- A `tree_grid` organism, with the `ArmatureTreegrid` hook: the APG
  Treegrid, a table whose rows form a tree, single-select on rows. Rows
  and cells both take focus; on a row the tree's keys move, expand and
  collapse, and in a cell the grid's keys move. Selection never follows
  focus. Columns sort within each parent. Each level indents the first
  cell's contents with spacers, so it needs no inline style. Register the
  hook in your LiveSocket.

- A `tree_view` organism, with the `ArmatureTree` hook: the APG Tree View,
  single-select or, with `multiple`, multi-select. The tree is one Tab
  stop; the arrow keys, Home, End, `*` and a character move, expand and
  collapse, and selection never follows focus. The application owns
  `expanded` and `selected` and handles `expand_event` and `select_event`.
  A parent whose `children` are `:not_loaded` is busy until the application
  loads them; an expanded parent with no children shows "Empty", and a tree
  with no nodes shows "No items". Rows are full width: the selected
  surface, bar and focus ring start at the tree's inline edge, and each
  level indents a row's contents with spacers, so no inline style is
  needed at any depth. Register the hook in your LiveSocket.

- A `combobox` organism, with the `ArmatureCombobox` hook: the APG
  Combobox with a listbox popup and list autocomplete with manual
  selection, for choosing one option, such as a related record, from
  options the application filters as a person types. It composes `field`
  for its label, hint and errors. The value is the chosen option, never
  the typed words; Tab never chooses, Escape closes and then clears, and
  leaving puts back the chosen option's words. A polite status announces
  the count, "No matches" shows when there are none, and a clear button
  sits at the input's inline end. Register the hook in your LiveSocket.
- A `breadcrumb` molecule for the APG Breadcrumb: a navigation landmark
  named "Breadcrumb" (a parameter) holding an ordered list of `link` atoms
  to the pages above the current one, then the current page as plain text
  with `aria-current="page"`. Muted chevrons hidden from assistive
  technology separate the items and flip in a right-to-left page. On a
  narrow screen the trail wraps and hides nothing. Each link is as wide as
  its words, so the gaps between items are equal on a coarse pointer too.
- A date and time input: `type="datetime-local"` on `input` and `field`,
  with the date's parts, then the time's. It carries the `ArmatureDateTime`
  hook, so it is muted while every part is empty, and it is as tall as a
  text input. The catalogue's `input` example shows one with a value and one
  empty.
- A `calendar` organism on a `calendar_day` atom: a month grid with the APG
  Date Picker Dialog's keys, shipped with the `ArmatureCalendar` hook. The
  application owns the month and the selected day and passes today; days
  outside `min` and `max` are disabled but reachable. The calendar shows
  only the months from `min`'s to `max`'s: its month buttons are disabled at
  those months, as pagination's boundary buttons, and Page Up and Page Down
  stop there. The week starts on Sunday by default.
- A `date_picker` organism, with the `ArmatureDatePicker` hook: the native
  date input with a calendar button that opens `calendar` in a modal dialog.
  Choosing a day fills the input and sends its input and change events.
- Placeholder text in an input or a textarea is muted
  (`--armature-muted`), in light and dark, instead of the browser's grey.
- An `ArmatureDateTime` hook, which `input` gives every date and time
  input: it mutes the input while every part is empty, like a placeholder,
  and returns it to ink once any part has a value. Register it in your
  LiveSocket beside the other hooks.
- A `trailing` slot on `field`, for controls in a row after an input.
- A `calendar` icon, from Lucide.
- The catalogue's `input` example shows number, date and time inputs with
  `min`, `max` and `step`, some starting outside their bounds.
- A `collapsible` molecule and its `disclosure` atom: a full-width button
  that shows or hides the content below it, with the open state owned by the
  application so a redraw never closes it. Stack them for an accordion.
- A `busy` state for `button`, for an action that is still running: a
  spinner turns over the hidden words, the button keeps its size and name,
  stays a Tab stop and does nothing until the application clears it.
- A `spinner` atom: a polite status named "Loading", or the application's
  words, drawn as a turning ring that stands still with reduced motion.
- A `progress` atom: a native progress bar named by its visible label, with
  the rounded percentage or the application's own value words, and an
  indeterminate state whose moving segment stands still with reduced motion.
- The `--armature-duration-loop` token: one cycle of a looping busy
  animation (1s).
- A `radio_group` molecule: native radios in a fieldset with a visible
  legend, hint and errors bound as in `field`, for one choice among a few
  options. The group is one Tab stop and the arrow keys move and check.
- A `switch` type for `field`: a native checkbox with the switch role, for a
  setting that applies at once. Space turns it on and off; it submits like a
  checkbox and draws a track and thumb whose position shows the state.
- The catalogue serves Armature's `armature-fonts.css` and Barlow files under
  `armature-fonts/` below its path. Previews that render in their own
  document, such as `app_shell` and `record_header`, link it and draw in
  Barlow instead of the system fallback, with nothing for the host to
  configure. The font-weight browser test now covers every catalogue page
  and preview.
- A `tabs` organism and a `tab` atom: a named tab list with one panel per
  tab, under the APG tabs pattern with manual activation. The caller owns
  `selected`; a click, Enter or Space sends `event` with the tab's key, and
  only the selected tab's panel renders. The new `ArmatureTabs` hook
  (`priv/static/armature-tabs.js`) makes the tab list one Tab stop with
  Left and Right (Up and Down when vertical), Home and End. UX-CONTRACT.md
  gains the tabs section and the reason for manual activation.
- A `sheet` organism: a dialog at the inline-end edge, the full height of
  the viewport, with the attributes and slots of `dialog`. Modal by default,
  it behaves as `dialog`. With `modal={false}` the page stays usable, for a
  sheet that follows a selection: opening leaves focus where it is, Tab does
  not wrap, and Escape closes it while focus is in it. The `ArmatureDialog`
  hook now skips hidden inputs when it chooses the first control.
- A `dialog` organism, following the WAI-ARIA modal dialog pattern: a title
  bar with a Close `icon_button`, the content, and an optional `actions`
  slot. It shares the `ArmatureDialog` hook with `confirm_dialog`. Opening
  focuses `initial_focus`, else the first control after the title bar, else
  Close; Tab wraps; Escape sends `on_close`; closing returns focus to the
  opener or to `return_focus`. The catalogue shows a rename form and two
  read-only dialogs.
- A `toast_group` organism that shows the Phoenix flash as toasts, in place
  of the generated `flash_group`. The `info`, `success`, `warning` and
  `error` keys each become one toast with a `notice` and a dismiss
  `icon_button`; errors sit in an assertive alert region and the rest in a
  polite status region, and a connection toast shows while LiveView is
  disconnected. Dismissing sends `clear_event` (default `"lv:clear-flash"`).
  The new `ArmatureToasts` hook (`priv/static/armature-toasts.js`) dismisses
  every toast but an error after 8 seconds, pauses while it is hovered or
  focused, and returns focus after a keyboard dismissal. A toast never takes
  focus.
- `guides/roadmap.md` compares Armature with the shadcn/ui component list,
  judges each missing component against the charter, and orders the ten
  that fit by their value to Bedrock, Roost and the system template.
- A `confirm_dialog` molecule, following the WAI-ARIA alert dialog pattern:
  a `title` that asks the question, an explanation, Cancel then Confirm, and
  `tone="error"` for a destructive Confirm. The caller owns `open`. The new
  `ArmatureDialog` hook (`priv/static/armature-dialog.js`) shows the native
  `<dialog>` as a modal, so the page behind it is inert; opening focuses
  Cancel, Tab wraps, Escape runs `on_cancel`, and closing returns focus to
  the opener, or to `return_focus` when the opener is gone. The catalogue
  shows a list whose row menus have a "Remove…" item that opens it.
- `button` takes `tone="error"` for a destructive action: an error fill on a
  primary button, error text on a secondary one. `--armature-on-accent` now
  declares a 4.5:1 contrast pair with `--armature-error-emphasis`.
- An `action_menu` organism, following the WAI-ARIA menu button pattern, and
  a `menu_item` atom. The trigger is an `icon_button` (default icon
  `"ellipsis"`) named by `label`, or, with `text` in place of `label`, a
  `button` with a chevron named by its words alone. Both or neither raise
  `ArgumentError`. Each `item` slot is one action with an `event`, a
  `value` map, `disabled` (focusable, `aria-disabled`, sends nothing),
  `tone="error"` for a destructive action and `group` (named groups with
  separators between them). The menu is a native popover. The new
  `ArmatureMenu` hook (`priv/static/armature-menu.js`) adds the keys: Enter,
  Space or Down on the trigger opens on the first item and Up on the last;
  Down and Up wrap; Home and End; typeahead; Enter and Space activate and
  close; Escape closes and returns focus; Tab closes and moves on. The
  catalogue shows an icon trigger and a text trigger. `button` and
  `icon_button` now pass `popovertarget` through.
- An `empty_state` molecule: a `title` that says what is missing, an
  explanation, and an optional `actions` slot for the way forward. It is not
  a live region and has no surface of its own, so it sits inside a list,
  panel or inspector. The catalogue shows it in a panel and an inspector, and
  the `panel` example's empty panel now uses it.
- `table_inspector` shows an `empty_state` in its table region when a search
  finds nothing. Its words are the new attributes `no_results_title` (default
  "No matching records") and `no_results_label` (a function from the query to
  the explanation), and its "Clear search" action reads `clear_label` and
  sends an empty query to `search_event`. An empty collection with no search
  still shows the table's `empty_label`. `table_inspector` now uses `button`
  and `empty_state` in the registry.
- A `list_inspector` template: a labelled search, a list of selectable rows
  and the inspector beside them, for records that need no columns, sorting or
  paging. It matches armature-egui's `ListInspector`. The caller owns
  `items`, `query` and selection; `search_event` and `select_event` carry
  them. The list is a single-select listbox: the `item` slot names each
  option and the optional `secondary` slot describes it. Options use the
  selected-row surface and marker bar of `data_table`. The new `ArmatureList`
  hook (`priv/static/armature-list.js`) makes the list one tab stop where Up,
  Down, Home and End move without wrapping and selection follows focus;
  without it every option is a Tab stop and Enter selects. It shares `table_inspector`'s skip link, selection
  announcement, no-results empty state and focus return, and its
  `empty_label` reads "No records to display." by default.
- A `list_row` molecule: one selectable row of a list, as a listbox option
  with a label, an optional `secondary` line, a `selected` state and a
  `select_event`. It matches armature-egui's `ListRow`. `list_inspector`
  builds its list from it, and the catalogue shows it in a listbox of its
  own.
- `page_heading` takes an optional `description`: a muted sentence below
  the title, matching armature-egui's `PageHeading::description`.
- A `data_table` that sorts or selects is now a keyboard grid, following the
  WAI-ARIA data grid pattern, and `table_inspector` inherits it. The table
  has the `grid` role, named by its caption, and the new `ArmatureGrid` hook
  (`priv/static/armature-grid.js`) makes it one Tab stop: Tab enters on the
  cell focused last, else the selected row, else the first data cell. The
  arrow keys move cell by cell through the header row and the body without
  wrapping; Home and End go along the row; Ctrl+Home and Ctrl+End go to the
  first heading and the last cell. A cell holding only a sort or row-label
  button focuses the button. In a selectable grid, Up, Down, Ctrl+Home and
  Ctrl+End select the row they land on, Left, Right, Home, End and the header
  row leave the selection alone, and Enter and Space select. Focus stays on
  its cell across a re-render and scrolls into view. Register the hook beside
  `ArmatureToolbar` and `ArmatureList`; without it the buttons stay Tab
  stops. A table that neither sorts nor selects is unchanged. armature-egui
  should build to the same keys.
- The guide's new keyboard table lists the keys of every interactive
  component, and AGENTS.md states full keyboard behaviour as a rule.
- `data_table` takes an optional `empty` slot, rendered in its scroll region
  in place of `empty_label` when there are no rows.
- A `label` atom: a native label bound to its control by `for`, with
  `visually_hidden` to name a control for assistive technology only.
  `use Armature.Components` now imports `label/1`, which clashes with a
  `label/1` the consumer imports or defines. To keep your own, exclude this
  one: `import Armature.Components.Atoms, except: [label: 1]` after the `use`.

### Changed

- Every date, time and date and time `input` and `field` hides the
  browser's picker indicator, the calendar or clock glyph at the input's
  inline end, so Tab leaves the input after its last part. This is a
  visible change: a plain input is typed, and `date_picker` is how a person
  gets a calendar. A tap on a touch screen still focuses the input.
- The browser suite is a required local quality gate, and fixes the browser's
  locale so the date and time key tests give the same result on every host.

- The `ArmatureToolbar`, `ArmatureTabs`, `ArmatureMenu`, `ArmatureList` and
  `ArmatureGrid` hooks share one arrow-key and tab-stop model, which they
  import from a new sibling module, `priv/static/armature-roving.js`. Their
  keys and behaviour are unchanged. An `app.js` that imports the hooks from
  `deps/` or `vendor/` needs no change; the bundler follows the import. If you
  copy hook files by hand, copy `armature-roving.js` beside them.
- The baseline examples are split by level internally, one module per
  level plus the shared record scenario. The public API of
  `Armature.Catalogue.BaselineExamples` and the catalogue are unchanged.
- The `ArmatureDialog` hook handles Escape on the key press, by clicking the
  dialog's dismiss control, and closes the dialog when the server renders it
  closed. It watches the open state itself, so a dialog reopened quickly
  after Escape stays open.
- `grouped_nav`'s narrow-screen picker no longer navigates when the select
  changes. It has a Go button (`go_label`, default "Go") and sends
  `destination` to `event` on submit: Go, or Enter in the select. On
  Windows the arrow keys change a closed select, so the old picker left the
  page at the first arrow press. The default `hint` now reads "Choose a
  page, then Go." The form now has `phx-submit` only; tests that sent a
  change to it should submit it. After Go or Enter, LiveView returns focus
  to the control that submitted. `grouped_nav` now uses `button` in the
  registry.
- `pagination` marks Previous on the first page and Next on the last page
  `aria-disabled="true"` instead of `disabled`, as the WAI-ARIA guidance
  for disabled controls advises. The button keeps the disabled look and
  sends no event, but stays focusable, so pressing Next onto the last page
  no longer drops focus to the page. Tests that looked for
  `button[disabled]` should look for `[aria-disabled=true]`.
  armature-egui builds its pagination the same way.
- A selectable `data_table` row now carries the selection as
  `aria-selected` on the row; the row-label button no longer has
  `aria-pressed`. Tests that looked for `button[aria-pressed=true]` in a
  table should look for `tr[aria-selected=true]`. A sorting or selecting
  table's scroll region is no longer a Tab stop, because the grid is.
- The layout rules `table_inspector` used now target a shared
  `armature-inspector-workflow` class, which both inspector templates carry.
  `table_inspector` keeps its `armature-table-inspector` class, so a
  consumer rule on that class still matches.
- `Armature.Registry.snapshot/2` returns an `%Armature.Registry.Snapshot{}`
  struct instead of a bare map, and `Armature.Tokens.all/0` returns
  `%Armature.Tokens.Token{}` structs whose `contrast` field is always present
  (empty when a token has no contrast requirement). `Armature.Registry.Checks`
  and `Armature.Tokens.Values` now declare typespecs for every public function,
  including named violation and contrast result types. Dialyzer verifies the
  specs in the quality gates and CI.
  - Migration: field access (`snapshot.nodes`, `token.name`), map pattern
    matches and `%{snapshot | nodes: nodes}` updates keep working. Bracket
    access (`token[:name]`, `snapshot[:docs]`) does not, because structs do
    not implement `Access`; use field access instead. A hand-built snapshot
    map passed to a check should become `%Armature.Registry.Snapshot{...}`.
- The baseline now composes its native controls from atoms, so the registry
  tells the truth about the graph and a consumer can see which parts each
  component uses. `data_table` uses `button` and `icon`, `theme_switch` uses
  `input`, and `field`, `table_toolbar`, `pagination` and `grouped_nav` use
  `label`. Behaviour and accessible names are unchanged.
  - The classes `.armature-sort`, `.armature-sort-hint` and
    `.armature-row-select` are removed. Style a sort button through
    `.armature-table thead .armature-button` and `th[aria-sort] .armature-button`,
    and a row's selection button through `.armature-clickable-row .armature-button`.
    Tests that select these classes should use the same selectors.
- `table_inspector` now takes its toolbar words, query, density and ordering
  attributes from the same declarations as `table_toolbar` and `data_table`,
  and `icon_button` takes its `type` and `variant` values from `button`, so
  the forwarded contracts cannot drift. Names, defaults and allowed values are
  unchanged; only the attribute order in the generated docs moves.
  - Sort arrows are SVG icons (`arrow-up`, `arrow-down`, `arrow-up-down`)
    rather than text characters. An unsorted column's glyph still takes
    `--armature-sort-opacity`.
  - Theme radios carry `armature-input`, and every label a component renders
    carries `armature-label`. Consumer CSS on those classes now reaches them.
- The stylesheet declares each theme-independent token once, on `:root`. This
  covers all non-colour tokens and the `--armature-rail-*` colours. The light
  and dark theme rules now declare only the 23 colours that differ between
  themes. Resolved values are unchanged in every theme context.
  - Explicit theme containers (`data-armature-theme="light"` or `"dark"`) now
    inherit theme-independent tokens. A `:root` override of spacing,
    typography, motion or the rail reaches themed subtrees, and an override on
    an ancestor is no longer reset to the default inside one.
  - No migration is needed. Overrides written against
    `:root, [data-armature-theme]` keep working.
- `panel`'s heading uses `--armature-weight-emphasis`, as every other
  component heading does.
- Update the development and test dependency `lazy_html` from 0.1.13 to
  0.1.14.
- Update `phoenix` from 1.8.15 to 1.8.17, `plug` from 1.20.3 to 1.20.4 and
  `yaml_elixir` from 2.12.2 to 2.13.0 in the lock, for the advisories
  EEF-CVE-2026-128361, EEF-CVE-2026-129344, EEF-CVE-2026-120287 and
  EEF-CVE-2026-140436, with `telemetry` and `websock_adapter` following.
- Update the browser-test dependency `@playwright/test` from 1.64.1 to 1.65.0.
- Update the browser-test dependency `@playwright/test` from 1.65.0 to 1.65.1.
- Update the browser-test dependency `@playwright/test` from 1.65.1 to 1.65.2.
- Update the LiveView dependency `phoenix_live_view` from 1.2.13 to 1.2.15.
- Update the development and test dependencies `bandit` from 1.14.1 to
  1.15.0, `lazy_html` from 0.1.14 to 0.1.16 and `ex_doc` from 0.40.4 to
  0.40.5.
- `Armature.Tokens.Values.check!/1` now fails when a required contrast pair
  depends on a declaration it cannot evaluate, instead of passing silently.
  This covers selectors other than the documented theme selectors (such as
  `html`, `body`, `:root.brand` or `.card`), nested style rules, `@supports`,
  `@container`, anonymous or nested `@layer` blocks, and colour-scheme media
  queries it cannot read. The pair has no ratio and an error that names the
  selector or at-rule, in every context, and the catalogue Tokens page shows
  that error. A `var()` reference to such a declaration fails the same way.
  - Migration: move contract colour overrides to the documented theme
    selectors (`:root`, `[data-armature-theme="light"]`,
    `[data-armature-theme="dark"]`, and `:root:not([data-armature-theme="light"])`
    under `@media (prefers-color-scheme: dark)`). Otherwise keep
    component-scoped overrides out of the files passed to `check!/1` and
    check those surfaces separately.
  - Unbalanced braces now raise `ArgumentError` with an "unbalanced braces"
    message rather than a `MatchError`.

### Fixed

- Focus moves to the search input only when a person clears the search. The
  `table_toolbar` clear button moved focus there whenever a render removed it,
  so a query emptied by the server took focus from a list row or table cell.
  The new `ArmatureSearch` hook moves focus after the toolbar's clear button
  or an empty state's clear action is pressed, once the field is empty.
  Register it in your LiveSocket.

- A LiveView patch that moves the focused element no longer drops focus to
  the page body. When a sort reorders the rows of a `data_table` or
  `table_inspector`, the `ArmatureGrid` hook gives focus back to the same
  cell. When rows are inserted above the focused option of a
  `list_inspector`, the `ArmatureList` hook gives focus back to that option.

- The catalogue's list reset no longer reaches into live examples, where it
  removed the indentation of nested lists and gave links in lists a minimum
  width. It now applies to the catalogue's own lists only.

- Date and time inputs sit at the control height, like the other inputs.
  Chromium padded their parts and picker indicator, which made them 1.5px
  taller.
- A panel, an inspector and a record header style only their own heading.
  Their rules matched every `h2` inside them, so a calendar placed in a
  panel showed its month heading at the heading size instead of the base
  text size, and a panel in an inspector lost its heading size.
- Tables, side navs, fields, record headers and table toolbars style only
  their own parts. Their rules matched any cell, row, paragraph, navigation
  link or form inside them, so a date picker's calendar in a table cell took
  sticky table headers and row heights, a field's hint in a record header's
  actions took the context line's style, and a navigation in a side nav's
  footnote took the side nav's link style.
- A disabled checkbox's or switch's label is muted, as a disabled radio's
  already was. It was drawn in full ink.
- The inspector templates' skip link is hidden until it has focus, as the
  app shell's is, instead of showing at rest in the flow.
- `--armature-weight-brand` is 600, not 750. Armature ships only Barlow 400
  and 600, so the browser drew the side-nav brand in a weight with no face
  of its own. Every weight Armature uses is now a shipped face; a Playwright
  test checks each text element in the catalogue.
- `side_nav` no longer breaks a one-word brand title mid-word in the
  narrow rail, such as "Armatur / e" in the catalogue below 800 pixels. The
  title steps down to three quarters of `--armature-text-brand` there.
- Clearing a search with the `table_toolbar` clear button no longer drops
  keyboard focus onto the page body. The button disappears once the query is
  empty, and its `phx-remove` command now moves focus to the search input.
- The token evaluator now reads the dark override that the README
  recommends, `:root:not([data-armature-theme="light"])`, with its higher
  specificity. Before, a low-contrast colour there passed unchecked and the
  README's own example failed in the automatic dark context.
- The evaluator now reads colour-scheme media queries in any case and
  spacing, with a leading `screen`, `all` or `only`, and
  `(prefers-color-scheme: light)`. A bare `@media screen` always applies.
  Before, these overrides were skipped without a check.
- The evaluator accepts single-quoted theme attributes in every recognised
  selector, not only on theme containers.
- Native CSS nesting no longer crashes the evaluator with a `MatchError`.
- The evaluator reads `@layer` followed by any whitespace (several spaces, a
  tab or a newline) as one named layer. Before, an `!important` declaration
  there raised `ArithmeticError`, and a tab or newline left the declaration
  unapplied. A block `@layer` with a name list, such as `@layer a, b { … }`,
  no longer raises: it is reported as not evaluated, because a block layer
  takes exactly one name.

- Components no longer hard-code English that a consumer cannot replace. Each
  new attribute defaults to the words the component rendered before, so an
  application that sets none of them renders the same text.
  - `pagination` takes `label` (default "Table pages"), `previous_label`
    (default "Previous"), `next_label` (default "Next") and `page_size_label`
    (default "Records per page"). `table_inspector` declares and forwards the
    same four attributes.
  - `pagination`'s buttons now have the ids `<id>-previous` and `<id>-next`
    and no `aria-label`: their visible text is their accessible name. Their
    names change from "Previous page" and "Next page" to "Previous" and
    "Next". Tests that selected `button[aria-label='Next page']` should
    select `#<id>-next` instead.
  - `table_toolbar` takes `clear_label` (default "Clear search") for the
    clear button and `count_label`, a function from `total` to the count
    text (default "1,234 results"), so a translation controls word order.
    `table_inspector` now declares and forwards `search_label`,
    `clear_label` and `count_label` to its toolbar.
  - `app_shell` takes `skip_label` (default "Skip to main content").
  - `grouped_nav` takes `prompt` and `hint`. The prompt default changes from
    the catalogue's "Choose a component" to "Choose a destination"; pass
    `prompt` to keep the old words. The hint default is unchanged
    ("Choosing an option opens its page."). The catalogue passes its own
    "Choose a component".
  - `data_table` takes `sort_label`, a function from the column label to the
    sort button's name (default "Sort by Name"), so a translation controls
    word order. `table_inspector` declares and forwards it.
  - `side_nav` takes `home_label` for the brand link's name (default: the
    title followed by " home"). `app_shell` declares and forwards it.
  - `theme_switch` takes `auto_label`, `light_label` and `dark_label`
    (default "System", "Light" and "Dark"). `armature-theme.js` announces
    whichever name is rendered.
  - `pagination` takes `range_label`, a function from `first`, `last` and
    `total` to the range text (default "26–50 of 2,000"), so a translation
    controls word order and grouping. `table_inspector` declares and
    forwards it.
  - `table_inspector` takes `skip_label` for its skip link (default "Skip to "
    followed by `inspector_title`).

## [0.4.0] - 2026-11-01

A base icon set, `icon_button` and `toolbar`, and one module per level. This
minor release changes the public surface: replace `import Armature.Components`
with `use Armature.Components` (see Changed for every migration).

### Added

- `Armature.Components.themes/0` lists the themes `theme_switch` sends, and
  `Armature.Components.theme_attribute/1` gives the `data-armature-theme`
  value for one: `nil` for `"auto"`, so the attribute is omitted.
- `Armature.Registry.level_name/1` gives a level's plural heading, such as
  `"Atoms"`. The catalogue and the registry's guide check both use it.
- A base icon set: 33 general-purpose glyphs vendored unchanged from Lucide
  (`lucide-static` 1.58.0, ISC licence). The licence ships in
  `priv/icons/LICENSE.txt`. `Armature.Icons.names/0` lists the names, which
  are Lucide's own: `arrow-down`, `arrow-up`, `arrow-up-down`, `check`,
  `chevron-down`, `chevron-left`, `chevron-right`, `chevron-up`,
  `circle-alert`, `circle-check`, `copy`, `download`, `ellipsis`,
  `ellipsis-vertical`, `external-link`, `eye`, `eye-off`, `funnel`, `info`,
  `menu`, `minus`, `monitor`, `moon`, `pencil`, `plus`, `refresh-cw`,
  `search`, `settings`, `sun`, `trash-2`, `triangle-alert`, `upload` and `x`.
- `icon` takes a `name` and draws that glyph. Its slot still takes your own
  inline SVG; give one or the other. An unknown name raises `ArgumentError`
  when rendered, and a literal unknown name warns at compile time. The icon
  is still hidden from assistive technology and drawn in `currentColor`.
- `icon_button`, a molecule: a square, icon-only `button` with a required
  `label`, rendered as visually hidden text and as the native `title`. It
  takes `icon` or a slot for your own SVG, `variant` (`"secondary"` by
  default, or `"primary"`), `disabled`, and `pressed` for a toggle, which
  renders `aria-pressed`. A pressed button shows the selected surface in a
  selected-cue border with a marker bar along its lower edge, so the state
  does not rest on colour; forced colours draw it as an inner ring. It is one
  compact control square on a fine pointer and at least 44px under a coarse
  pointer or a narrow viewport. No tooltip beyond the native `title`.
- `toolbar`, a molecule following the ARIA toolbar pattern: `role="toolbar"`
  named by a required `label`, `aria-orientation` from `orientation`
  (`"horizontal"` or `"vertical"`), and `group` slots separated by
  `role="separator"` dividers. A group with a `label` is a named
  `role="group"`. It holds no application state.
- `priv/static/armature-toolbar.js`, the `ArmatureToolbar` LiveView hook: a
  dependency-free ES module that gives a toolbar a roving tabindex, so it is
  one tab stop. Arrow keys along the orientation move between enabled
  controls and wrap, Home and End reach the ends, and natively disabled
  controls are skipped. It reapplies the tabindex after every LiveView patch.
  Import it in `app.js` and add it to your LiveSocket `hooks`; the component
  guide shows how. Without it every control stays reachable with Tab.
- Catalogue examples for `icon_button` and `toolbar`, and a gallery of every
  vendored glyph on the `icon` page.

### Changed

- The baseline components now live in one module per level:
  `Armature.Components.Atoms`, `Armature.Components.Layouts`,
  `Armature.Components.Molecules`, `Armature.Components.Organisms` and
  `Armature.Components.Templates`. `Armature.Components` is now a `use`
  target that imports all five, and it keeps `themes/0` and
  `theme_attribute/1`. Phoenix keeps component declarations per module, so
  the old single import cannot carry them. `Armature.UI.Registry` names the
  level modules. Migration: replace `import Armature.Components` with
  `use Armature.Components`, and place it before
  `import Phoenix.Component, except: [link: 1]`.
  Replace qualified calls such as `Armature.Components.button` with the level
  module, such as `Armature.Components.Atoms.button`.
- The registry docs check now compares a purpose column (a prose second
  column, or a third column) with each node's `purpose` and reports
  `{:docs_purpose_mismatch, id, registry_purpose, documented_purpose}`, so a
  guide and its registry cannot drift apart. To migrate, make each documented
  purpose match the registry's `purpose`, or drop the purpose column.
- `armature.css` no longer carries the development catalogue's rules (the
  `.armature-catalogue-*`, `.armature-token-*` and `#catalogue-*` selectors).
  The catalogue renders them itself, inline, in an `armature.catalogue`
  cascade layer. Migration: none, unless a consumer styled those selectors,
  which were never part of the token contract.
- The catalogue's token reference and contrast tables now compose
  `data_table` with compact density. Their first column is a plain cell, no
  longer a row header. The preview-width control is now a `field` in a
  `cluster` instead of borrowing the theme switch's class.
- `theme_switch` draws its monitor, sun and moon from the base icon set, and
  `table_toolbar` its search and clear glyphs. The shapes are Lucide's, so
  they differ slightly from the hand-drawn ones; markup roles, names, ids and
  events do not change.
- A `button` with `aria-pressed="true"` now shows the pressed look, whether
  or not it is an `icon_button`.

### Fixed

- The components guide now gives `facts` the same purpose as the registry:
  "Labelled record facts in a description list."
- `field type="textarea"` now forwards `wrap` to its textarea. `field`'s
  forwarded attributes now come from those of `input`, `select` and `textarea`,
  so they cannot drift apart again.

## [0.3.2] - 2026-10-24

No markup, attribute, event or script change.

### Fixed

- `theme_switch`'s focus ring now sits at the standard `--armature-focus-offset`
  around the focused choice. In 0.3.1 it sat one pixel off the thumb, so on its
  inner side it touched the thumb's control border. A consumer whose focus
  colour is close to its control border got a ring well under 3:1 there. The
  gap now shows the track, a pair the contrast contract already checks.
- The track has no inner shadow, and the thumb's shadow is a crisp one-pixel
  edge with no blur. Both had darkened the gap the focus ring is judged
  against.

## [0.3.1] - 2026-10-24

No markup, attribute, event or script change: only the
look of `theme_switch`, and three new tokens.

### Changed

- `theme_switch` is restyled as a pill toggle, not boxed segments. The three
  choices sit in a rounded track on a recessed fill, with no borders between
  them. The checked choice is a raised thumb: a paper surface inside a
  control border, with a soft shadow and an ink icon. The other icons sit on
  the track, muted, and turn to ink with a faint fill on hover. On a fine
  pointer the track is `--armature-control-height-compact` (32px) tall
  around 24px thumbs; under a coarse pointer or a narrow viewport each choice
  is at least 44px and the track grows with it. The focus ring follows the
  pill and fits the track's inset. Forced colours keep the inner ring for the
  choice and the outer double ring for a focused choice, and now draw the
  track's border. The pressed offset on `:active` is gone.
- `--armature-recessed` joins the content surfaces in the contrast contract.
  Ink, muted and accent text need 4.5:1 on it, and control borders, input
  borders, focus and the selected cue need 3:1. A consumer that overrides
  those colours is now checked against the recessed surface too.

### Added

- `--armature-recessed`, the sunken surface behind a group of choices.
- `--armature-shadow`, a translucent shadow colour for a raised surface,
  mixed from `--armature-ink` in light and `--armature-recessed` in dark.
- `--armature-radius-pill`, a radius that fully rounds a pill.

## [0.3.0] - 2026-10-24

`theme_switch` changes its markup. Code that selects its parts breaks; see
Changed for what to select instead. Its attributes, slot and event payload
do not change.

### Changed

- `theme_switch` is now a three-way segmented control, not a labelled
  `select`. It renders a `fieldset` whose `legend` carries `label`, and three
  native radios named `theme` with the values `auto`, `light` and `dark`.
  Each segment shows an inline SVG icon (a monitor, a sun, a moon) and has a
  name in words: "System", "Light" and "Dark". The checked segment is pressed:
  a selected surface inside a double-weight border, and an inner ring in
  forced colours. The control is one `--armature-control-height` tall, with
  each segment at least `--armature-target-size` square.
  - Breaking for code that selects the old parts: `select[name=theme]`,
    `#<id>-choice`, `label[for=<id>-choice]` and its `option` elements are
    gone. Select `input[name=theme]` (`:checked` for the current choice), the
    radio ids `#<id>-auto`, `#<id>-light` and `#<id>-dark`, and
    `#<id> legend` for the label. A test that called `selectOption` on the
    select now checks a radio.
  - `event` still receives `%{"theme" => value}` on change and submit, and
    `value` still takes `"auto"`, `"light"` or `"dark"`.
  - The visible label is gone by default; the legend still names the group
    for assistive technology. The new `label_visible` attribute (default
    `false`) shows it beside the segments.
  - The announcement from `armature-theme.js` reads "Theme: System" for
    `auto`, where it read "Theme: Auto".
- `armature-theme.js` enhances the radios instead of a select. It still
  applies, remembers and announces the choice, keeps several switches in
  step, skips switches inside a LiveView and restores the remembered theme
  before paint. Load the new script with the new markup; the old script does
  not enhance the new switch.
- The registry node for `theme_switch` now uses `icon`, not `select`.

### Added

- `Armature.Tokens.Values.evaluate/1` evaluates stylesheet text in memory and
  returns the same result as `read/1`. Pass the full text, including the
  shipped defaults. `read/1` now reads the files and calls it; its behaviour
  does not change.

### Security

- Update the locked `plug_crypto` from 2.2.0 to 2.2.1, which fixes
  EEF-CVE-2026-105963 (GHSA-ffw9-w85g-f2vh), reported by `mix hex.audit`.

## [0.2.4] - 2026-10-23

No change breaks the public surface: only the layout of a brand that has a
mark changes.

### Fixed

- When the side navigation brand has a mark, its subtitle now starts under
  the first letter of the title, not under the mark. The brand becomes a
  two-column grid and the title link or span a subgrid across it; a brand
  without a mark lays out exactly as before.

## [0.2.3] - 2026-10-23

No change breaks the public surface: the new slot and token are optional,
and no call site that compiled against 0.2.2 stops compiling or rendering.

### Added

- `side_nav` and `app_shell` take an optional `mark` slot: a logo or symbol
  (an `<img>` or inline SVG) shown before the brand title, on the same row and
  inside the home link when there is one. It renders only with a title, is
  hidden from assistive technology because the title names the brand, and
  takes its height from the new `--armature-brand-mark-size` token, with its
  width following the image's aspect ratio. `app_shell` forwards it to
  `side_nav`. No existing call site changes.

### Changed

- Move catalogue page resolution, usage lookup and preview isolation out of
  the catalogue LiveView into internal, unit-tested modules. No public API
  change.
- Execute theme switching, responsive layout and accessibility behavior in a
  required Playwright browser gate using real components and packaged assets.
  Replace behavioral CSS/JavaScript source matching with computed appearance,
  measured geometry and keyboard interactions; retain token, composition,
  packaging and rendered semantics contracts in ExUnit.
- Update the browser-test dependency `@playwright/test` from 1.61.1 to 1.64.1.
- Update the LiveView dependency `phoenix_live_view` from 1.2.12 to 1.2.13.
- Share the nav-item renderer between `side_nav` and `grouped_nav`, declare
  the tone vocabulary once, and forward `table_inspector` columns to
  `data_table` unchanged. No public API change.

### Fixed

- `grouped_nav`'s narrow-screen picker composes `select`, so it now gets the
  same chevron as every other select.
- Keep selected table rows visible in forced-colour mode after focus leaves.
  Selected rows use an inset outline; focused selected rows use a distinct
  double outline that stays inside the scrolling region.

## [0.2.2] - 2026-10-10

No change breaks the public surface: attributes only became optional, and
no call site that compiled against 0.2.1 stops compiling or rendering.

### Added

- `priv/static/armature-theme.js`, a progressive enhancement that makes
  `theme_switch` work on controller-rendered pages under a strict content
  security policy. It sets or removes `data-armature-theme` on the `html`
  element, remembers the choice in `localStorage`, restores it on load and
  announces it politely. It leaves switches inside a LiveView alone. The
  README's `Plug.Static` example now serves it.
- `theme_switch` renders `data-armature-theme-switch` on its form for the
  script, and its `event` is now optional; omit it on pages without LiveView.

### Changed

- Documentation: the app shell's skip link is a plain fragment link that moves
  focus to the `tabindex="-1"` heading without JavaScript, and its LiveView
  `JS.focus` command is an enhancement. The README says that a content
  security policy needs `font-src 'self'` for the bundled Barlow fonts, or the
  application can omit `armature-fonts.css` and use the system font.
- Usage rules for controller-rendered pages: load `armature-theme.js` for the
  theme switch, treat sorting, paging, selectable rows, the toolbar search and
  the grouped-navigation picker as LiveView-only, and use ordinary links and
  `GET` forms instead.

### Fixed

- `side_nav` and `app_shell` no longer carry the catalogue's words as defaults.
  The navigation name defaults to "Main" instead of "Library sections", and
  `title`, `subtitle` and the section caption (`section_label`) default to
  nothing and render only when given. `app_shell` now passes `section_label`
  through to its rail. The catalogue passes its own "Library" labels. A shell
  that relied on the old defaults keeps working but shows no "Armature" brand,
  "Component catalogue" subtitle or "Library" caption; pass `title`,
  `subtitle`, `nav_label` and `section_label` to set your own.
- `data_table` no longer requires a row identifier when rows are not
  selectable. Rows without an `:id` and without `row_id` take DOM ids from
  their position in the render. A selectable table still needs one and raises
  an `ArgumentError` that says so, instead of a `KeyError`.

## [0.2.1] - 2026-10-10

### Changed

- Usage rules warn against broad `:focus-visible` or `outline` rules in a
  consuming application, which override per-surface focus rings such as the
  rail's and can drop below 3:1 contrast.

## [0.2.0] - 2026-10-10

### Added

- `usage-rules.md`, shipped in the package: short, imperative rules for agents
  building with Armature, synced into a consuming application's `AGENTS.md` with
  `usage_rules`. A test keeps every module, function, component, attribute and
  slot it names in step with the code.
- Application-shell template, side and grouped navigation, top bar, page heading,
  native Light/Dark/Auto theme switch, content panel and contextual eyebrow atom,
  with registered compositions, accessible names and live examples.
- Rail palette and shell measurement tokens, with text and focus contrast
  contracts verified in all six theme contexts and forced-colour support.
- Optional catalogue `:title` and level query navigation; the catalogue now uses
  the application shell, narrow-screen component picker and responsive panels.
  Component URLs, relationship links, history and inherited Auto tokens remain.
- Optional additive `class` on the link atom, preserving its baseline class so
  the shell can expose its skip link on focus.

### Fixed

- Redesign catalogue Tokens as container-responsive demonstration panels, with
  component specimens for every token group, a complete generated six-context
  reference and a single consumer-aware contrast results table.

- Isolate landmark-rendering catalogue examples in titled stylesheet-equipped
  documents, with native width presets and announced choices.
- Reflow shells, grouped navigation and panel tiling by their own inline size
  through container queries, including embedded and narrow previews.
- A grouped list collapses to its select against the layout around it, the
  `armature-nav-layout` container, which the app shell's content area provides;
  its own width cannot tell a side column from a narrow stacked page.
- Isolate an example only when it would add a page-level landmark: a `main`, an
  explicit main, banner or contentinfo role, or a `header` or `footer` outside
  any sectioning element. Interactive compositions with a header inside an
  aside stay inline and interactive.

### Changed

- **Breaking:** selectable tables now use exactly one `row_label` column button instead of a
  separate selection column. Mark a column `row_label` when migrating, including
  in `table_inspector`; keep every cell's content non-interactive. Declared
  `interactive` columns require a non-selectable table or details pattern.
  Row clicks, focus outlines, selection announcements and persistence remain.

## [0.1.0] - 2026-10-10

First release. The public surface can change in minor versions until 1.0.0.

### Added

- Contract-generated Tokens entry before Atoms in the catalogue, with colour
  swatches and server-computed contrast results in automatic and explicit light
  and dark themes, type specimens, spacing, shape and density samples.
- `Armature.Tokens.Values.read/1` and `check!/1` for shared stylesheet resolution
  and consumer contrast tests; optional catalogue `:token_stylesheets` paths
  read at request time. Document supported CSS and failure reporting.
  Contrast is checked in six contexts, because the system colour preference and
  an explicit theme are independent: an override that breaks contrast only when
  an explicit theme meets the opposite system preference now fails the check.
  Empty rules such as `:root {}` in a consumer stylesheet declare nothing.

- Optional Barlow 400/600 font stylesheet, bundled font files and SIL Open
  Font License; documented static serving and imports.
- Registered `facts` description-list molecule and compact table density,
  including rendered and token-contract regression tests.
- A drawn select chevron in token colours on a thin wrapper around the native
  select; list boxes and forced colours keep the native control. Every
  stylesheet rule now sits inside an Armature cascade layer, so consumer
  overrides always win.

- Mountable development catalogue through `Armature.Catalogue.Router`, with
  consumer registries, independent examples modules and LiveView-local state.
  Level-grouped navigation, directly linkable query parameters, heading focus,
  derived Uses/Used by links, component documentation and theme controls.
  The default Auto theme sets no attribute, so mounted components keep the
  consumer's own token overrides. No token rule targets an "auto" value.
- Baseline examples for every registered component, including validation and
  synthetic record search, sorting, pagination and retained selection. Mounting
  and examples guide, LiveView integration tests and token-only catalogue styles.

- Native data tables, labelled search toolbars, pagination, record headers and
  complementary inspectors through `Armature.Components`, with caller-owned state.
  Sort headings read as heading text with an arrow on the sorted column and a
  muted hint on other sortable columns.
- `table_inspector` at the template level, because it composes the complete
  table-and-details workflow from organisms and molecules. No composition rules change.
- Registry entries and documented dependencies for every data component, rendered
  accessibility tests and token-only table styles, including focus-safe sticky
  headings, non-colour selection cues and responsive targets in both themes.
- Preview coverage of 200 neutral synthetic records, complete-set search, text
  and numeric sorting, 10/25/50-row pages and persistent selection.

- Baseline native atoms, arrangement layouts and labelled form/notice molecules
  through `Armature.Components`, with token-only component styles, accessibility
  tests and a governed `Armature.UI.Registry` checked against the component guide.
  Add `--armature-layout-min-width` to govern responsive grid and split wrapping.
  Checkbox fields check themselves from the bound value and send `false` through
  a hidden input when unticked; a disabled checkbox sends nothing.
  A checkbox renders as a small box before its label in one row. Disabled
  buttons and form controls share one muted, dashed treatment, whatever the
  button variant. Invalid controls take a double-weight error-colour border.
- `examples/preview.exs`, a one-file browser preview of every component in its
  states with a theme switch (`elixir examples/preview.exs`).

- Plain-data `Armature.Tokens` contract with semantic roles and required WCAG
  contrast pairs, plus a generated token guide and consumer import examples.
- Layered light and dark token defaults in a warm paper and deep green palette
  with an amber focus ring and muted success, warning and error hues, all
  meeting every declared contrast pair, and an accessibility base
  stylesheet with focus, screen-reader-only, reduced-motion and forced-colour
  support, and larger control targets for coarse pointers and narrow screens.
  In forced colours, focus, selection and a focused selection use three
  distinct outline shapes, because both cues map to the same system colour.
- Contract-derived checks of actual CSS tokens, contrast in both themes,
  documentation agreement and colour literals confined to token definitions.

- Project charter, licence and build configuration.
- Plain-data registry behaviour and node struct, pure checks over compiled-call/metadata
  snapshots, and an ExUnit case template with optional docs and test inventories.
- Compiler-resolved component-call analysis that follows private components,
  with neutral compiled fixtures and consumer-facing examples.
- Include the licence in generated documentation so the README link resolves.

### Requirements and notes

- Elixir 1.15 or later and Phoenix LiveView 1.1 or later.
- Registry checks read component calls from compiled BEAM debug info, which is
  on by default in dev and test. A module without debug info fails the check
  with a message that says so.
- The optional test-coverage check needs `Armature.Registry.TestTracer.install()`
  in `test/test_helper.exs`, and the registry case that runs it must not be
  `async: true`, because Mix compiles test files while asynchronous tests run.
- Each level composes only the levels beneath it. Organisms may also use other
  organisms, never themselves. Layouts use atoms only. Tokens are CSS custom
  properties, not registry nodes.

[Unreleased]: https://github.com/svetzal/armature/compare/v0.10.0...HEAD
[0.10.0]: https://github.com/svetzal/armature/compare/v0.9.0...v0.10.0
[0.9.0]: https://github.com/svetzal/armature/compare/v0.8.0...v0.9.0
[0.8.0]: https://github.com/svetzal/armature/compare/v0.7.0...v0.8.0
[0.7.0]: https://github.com/svetzal/armature/compare/v0.6.1...v0.7.0
[0.6.1]: https://github.com/svetzal/armature/compare/v0.6.0...v0.6.1
[0.6.0]: https://github.com/svetzal/armature/compare/v0.5.1...v0.6.0
[0.5.1]: https://github.com/svetzal/armature/compare/v0.5.0...v0.5.1
[0.5.0]: https://github.com/svetzal/armature/compare/v0.4.0...v0.5.0
[0.4.0]: https://github.com/svetzal/armature/compare/v0.3.2...v0.4.0
[0.3.2]: https://github.com/svetzal/armature/compare/v0.3.1...v0.3.2
[0.3.1]: https://github.com/svetzal/armature/compare/v0.3.0...v0.3.1
[0.3.0]: https://github.com/svetzal/armature/compare/v0.2.4...v0.3.0
[0.2.4]: https://github.com/svetzal/armature/compare/v0.2.3...v0.2.4
[0.2.3]: https://github.com/svetzal/armature/compare/v0.2.2...v0.2.3
[0.2.2]: https://github.com/svetzal/armature/compare/v0.2.1...v0.2.2
[0.2.1]: https://github.com/svetzal/armature/compare/v0.2.0...v0.2.1
[0.2.0]: https://github.com/svetzal/armature/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/svetzal/armature/releases/tag/v0.1.0
