# Armature usage rules

Armature is the component library and design-system governance for this
application. Build interface from its components, style through its tokens,
and register what you add. Full guides: `deps/armature/README.md` and
`deps/armature/guides/` (components, tokens, catalogue).

## Components

- Use `Armature.Components` for interface elements. Add it to the web
  module's HTML helpers with `use Armature.Components`, which imports the
  level modules `Armature.Components.Atoms`, `Layouts`, `Molecules`,
  `Organisms` and `Templates`, followed by
  `import Phoenix.Component, except: [link: 1]`. To alias instead, alias the
  level modules.
- Prefer Armature components over Phoenix's generated core components and over
  hand-written markup: `button`, `link`, `label`, `field`, `status`, `notice`,
  `facts`, `empty_state`, `panel`, `data_table`, `table_toolbar`,
  `pagination`, `inspector`, `record_header`, `icon_button`, `toolbar`,
  `list_row`, `progress`, `spinner`, and the layouts `stack`, `cluster`,
  `grid` and `split`.
- Forms: use `field` with `field={@form[:name]}` and a visible `label`. Use
  `type` for `select`, `textarea` and `checkbox`. For a setting that applies
  at once, with no Save, use `type="switch"`. For one choice among a few
  options, use `radio_group` with a `label` and `options`; give an option a
  `:description` to explain it, and set `layout` to "cards" when the reader
  compares the descriptions. For many options, use `type="select"`. Do not hand-build label, hint and error markup;
  `field` binds them with `aria-describedby` and `aria-invalid`. Pass
  `translate_error` to use the application's Gettext.
- For a date in a form, use `date_picker` with `today` and a
  `navigate_event` that sets `month`; to choose a day in the page, use
  `calendar`. Pass today's date in; never let a component read the clock.
- Use `collapsible` instead of `<details>`, with `open` held in assigns and
  flipped by its `event`, so a redraw never closes it. Stack collapsibles for
  an accordion.
- Show a moment with `timestamp`, never a hand-formatted `<time>`: `at`, a
  `format` of "date", "datetime" or "precise", and `missing_text` for what
  no moment means. For "5 minutes ago", set `relative` with an `id` and
  `now` taken in the LiveView, and register the `ArmatureTimestamp` hook
  from `deps/armature/priv/static/armature-timestamp.js`. Never refresh a
  relative time from the server on a timer.
- Show an ID, a SHA, a digest or an address with `identifier` and its
  `value`, never a bare `<code>` that can widen the page. For a copy
  button, set `copy` with an `id` and a `label` that says what it copies,
  and register the `ArmatureCopy` hook from
  `deps/armature/priv/static/armature-copy.js`.
- Show the stages of a piece of work or a flow with `step_list`: a `label`
  and one `step` slot per stage with a `title` and a `state` ("waiting",
  "current", "running", "done" or "error"). Put why a step failed, or when
  it changed, in the step's slot. A step's `state_text` gives its state in
  the application's own words; a step with no `state` is an ordered stage
  with no state words. Do not build a stepper from a list and status badges.
- For an upload, put `drop_zone` with `upload` set to the upload's config
  inside the form that has its `phx-change`, never a bare file input or a
  hand-built drop area. Say what it accepts in
  `hint`, give refusals as `errors`, list the files with `attachments`, and
  register the `ArmatureDropZone` hook from
  `deps/armature/priv/static/armature-drop-zone.js`.
- For a list a person puts in order, use `reorderable_list` with a `label`,
  a `reorder_event` and one `item` slot per item with an `id` and a
  `label`. Keep the order on the server and redraw in it, and register the
  `ArmatureReorderableList` hook from
  `deps/armature/priv/static/armature-reorderable-list.js`. Do not build
  drag and drop with up and down buttons or a JavaScript library.
- Set `busy` on a `button` while the action it started runs, and clear it
  when the action ends. A quick action needs no busy state. Use `spinner`
  for a region that is loading.
- Text a component renders on its own is an attribute with a neutral English
  default: `skip_label`, `label`, `previous_label`, `next_label`,
  `page_size_label`, `search_label`, `clear_label`, `count_label`, `prompt`,
  `hint`, `empty_label`, `no_results_title`, `no_results_label`,
  `sort_label`, `home_label`, `auto_label`, `light_label`, `dark_label` and
  `range_label`. Pass the application's Gettext strings there. `count_label`
  is a function from the total to the count text, `no_results_label` a
  function from the query to the no-results explanation, `sort_label` a
  function from the column label to the sort button's name, and
  `range_label` a function from the first, last and total to the range text,
  so a translation controls the word order.
- Application frame: build page frames from `app_shell`, `side_nav`, `top_bar`,
  `page_heading` and `grouped_nav`. Use `theme_switch` for light, dark and
  automatic themes. It renders three radios named "theme" with the values
  "auto", "light" and "dark" and the ids "<id>-auto", "<id>-light" and
  "<id>-dark", not a select. Its legend is hidden unless `label_visible` is
  set.
- `icon` draws a vendored glyph by `name` (see `Armature.Icons.names/0`, for
  example "search", "x", "plus", "pencil", "trash-2") or wraps your own inline
  SVG in its slot, as decoration only. Put the accessible name on the control,
  never on the icon.
- For an action shown only as an icon, use `icon_button` with a `label`; do
  not hand-build a button with an `aria-label`. Set `pressed` only for a
  toggle, and keep its state in the LiveView.
- Group related controls in `toolbar` with a `label` and `group` slots.
  Register the `ArmatureToolbar` hook from
  `deps/armature/priv/static/armature-toolbar.js` in the LiveSocket's hooks
  so the toolbar is one tab stop with arrow-key movement. Do not write your
  own roving tabindex.
- For a record's or a row's secondary actions, use `action_menu` with a
  `label` that names the record and one `item` slot per action. For a
  trigger with visible words, pass `text` instead of `label`. Mark a
  destructive action `tone="error"` and an unavailable one `disabled`; group
  related actions with `group`. Register the `ArmatureMenu` hook from
  `deps/armature/priv/static/armature-menu.js` beside the others. Do not use
  it for navigation or to choose a value, and do not build your own popup
  menu.
- Before an action that destroys data or cannot be undone, ask with
  `confirm_dialog`: a `title` that asks the question, an explanation, a
  `confirm_label` that names the action and `tone="error"` when it destroys.
  Keep `open` in the LiveView, and set `return_focus` when confirming removes
  the opener. Register the `ArmatureDialog` hook from
  `deps/armature/priv/static/armature-dialog.js`; the dialog needs it to open.
  Do not hand-build a modal.
- For a short task that must finish or be abandoned before the person goes
  on, such as a small form, use `dialog` with a `title`, an `on_close` that
  sets `open` to false, and the finishing buttons in `actions`. Name the
  first field in `initial_focus` when a link or text control comes first.
- For the details of one thing at the edge of the page, use `sheet`. Keep it
  modal unless the page must stay usable while it is open, as when it follows
  a selection; then set `modal={false}` and render it after the list it
  describes.
- To show one of several views of the same thing in one place, such as
  groups of graphs, use `tabs`: one `tab` slot per view with a `key` and a
  `label`, `selected` kept in the LiveView, and an `event` that sets it from
  the `tab` value. Put each view's content in its slot; only the selected one
  renders. Register the `ArmatureTabs` hook from
  `deps/armature/priv/static/armature-tabs.js`. Do not use tabs to link
  pages; that is navigation.
- Show the Phoenix flash with one `toast_group` in the layout, in place of
  Phoenix's generated flash group, and register the `ArmatureToasts` hook
  from `deps/armature/priv/static/armature-toasts.js`. Use the info,
  success, warning and error flash keys. Never move focus to a toast. For a
  message that must stay on the page, use `notice` instead.
- Do not put Tailwind or other utility classes on Armature components or copy
  their markup. Extend instead (see below).

## Tables

- `data_table` takes `rows`, a `caption` and `:col` slots. Mark numeric columns
  `numeric`. Sorting sends `sort_event` with the column's `sort_key`; the
  application owns ordering, filtering and paging state.
- `rows` may be a list or a LiveView stream (`@streams.records`). With a
  stream, sort by streaming again with `reset: true`, and insert the
  previously and newly selected rows when the selection changes; a stream
  redraws only the rows it is given.
- Selectable rows: set `select_event`, `selected_id` and `inspector_id`, and
  mark one column `row_label`. That column's content becomes the row's only
  button. A selectable row contains exactly one action. For rows that need more
  actions, use a non-selectable table with links, or a details pattern.
- A table that sorts or selects is a grid. Register the `ArmatureGrid` hook
  from `deps/armature/priv/static/armature-grid.js` beside `ArmatureToolbar`
  and `ArmatureList` so the grid is one tab stop where the arrow keys move
  cell by cell and Up and Down select. Keep one control per cell in a
  sorting table. Do not add your own keyboard handling to the table.
- For records that need no columns, sorting or paging, use `list_inspector`:
  `items`, a `list_label`, an `item` slot for each row's name and an optional
  `secondary` slot for its second line. Each row is a listbox option; do not
  put controls in the slots. Register the `ArmatureList` hook from
  `deps/armature/priv/static/armature-list.js` beside `ArmatureToolbar` so
  the list is one tab stop where the arrow keys move and select. Do not write
  your own roving tabindex. Search, selection and the no-results empty state
  work as in `table_inspector`. To build your own list, put `list_row`
  molecules in an unordered list with the listbox role, an `id`, an
  `aria-label` and the `ArmatureList` hook.
- For an empty collection, put an `empty_state` in the table's `empty` slot.
  `table_inspector` already shows one, with a Clear search action, when a
  search finds nothing.
- Use `density="compact"` for data-heavy screens.

## Controller-rendered pages

- Armature components render without a LiveView socket, but their events do
  not. Sorting (`sort_event`), paging (`page_event`, `size_event`), selectable
  rows (`select_event`), the `table_toolbar` search and the `grouped_nav`
  picker are LiveView-only today. On a controller page, use `link` with
  `href` and ordinary `GET` forms instead, and leave those events unset.
- For `theme_switch` on a controller page, omit `event` and load
  `/armature/armature-theme.js` with a `script` tag in the root layout's
  `head`, served by `Plug.Static` from Armature's `priv/static`. Do not write
  your own theme script or an inline one. LiveView pages do not need it.
- Under a content security policy, allow `font-src 'self'` for the bundled
  fonts, or leave out `armature-fonts.css`.

## Tokens and styling

- Armature styles everything through `--armature-*` CSS custom properties in
  cascade layers. Change the look by overriding token values in unlayered CSS
  imported after `armature.css`. Never edit Armature's stylesheet or copy it.
- Override a theme-independent token (spacing, typography, motion, the rail)
  on `:root` alone; themed elements inherit it. Override a colour that differs
  between themes under every theme selector: `:root, [data-armature-theme="light"]`,
  then the `@media (prefers-color-scheme: dark)` block and
  `[data-armature-theme="dark"]`. A themed element declares only that theme's
  colours.
  Omit `data-armature-theme` for automatic theming; there is no `"auto"` value.
- Write your own component styles with Armature tokens, not literal colours,
  sizes or fonts.
- Never declare a broad `:focus-visible` or `outline` rule (for example on a
  page wrapper). Armature gives each surface its own focus ring, such as the
  rail's, and your unlayered rule would override it and can drop below 3:1
  contrast. Scope any focus style to your own component.
- Keep contrast enforced: add a test that calls
  `Armature.Tokens.Values.check!(["assets/css/your-tokens.css"])` for the files
  that override tokens. It fails when an override breaks a required pair, and
  when it cannot evaluate an override that a required pair depends on, such
  as one on an unsupported selector or inside `@supports`.

## Extending

- Levels compose downward: tokens, atoms, layouts, molecules, organisms,
  templates. An organism may use another organism, never itself. Layouts
  arrange only and use atoms only.
- Build an application component from Armature components at lower levels,
  give it `attr` and `slot` declarations and `@doc`, and style it with tokens.
- Declare every component in a module that implements `Armature.Registry`
  (`nodes/0` and `modules/0`), listing Armature's baseline from
  `Armature.UI.Registry` plus your own nodes as `%Armature.Registry.Node{}`
  with `id`, `level`, `module`, `function`, `purpose` and `uses`.
- Check it in a test with `use Armature.RegistryCase, registry: MyApp.UI.Registry`.
  It verifies levels, uses against the compiled markup, and that every public
  component is declared. Component modules need debug info, which dev and test
  have by default.
- Add a component to Armature itself only when it is generic and a second real
  use needs it. Keep business compositions in the application.

## Catalogue

- Mount the catalogue in development only, inside the application's dev-routes
  guard: `import Armature.Catalogue.Router`, then
  `armature_catalogue "/dev/ui", registry: MyApp.UI.Registry, examples: MyApp.UI.Examples`.
- Supply examples by implementing `Armature.Catalogue.Examples` (`examples/1`,
  `init/0`, `handle_event/3`). Delegate unknown ids to
  `Armature.Catalogue.BaselineExamples`.
- Pass `token_stylesheets:` so the catalogue's contrast results use your
  overrides.

## Accessibility

- WCAG 2.2 AA is the floor. Use native elements; every control has a visible
  label or an accessible name; never show state by colour alone.
- Notices: use `result` for an outcome the person should hear; error results
  become alerts. Static guidance stays a plain notice.
- A success, warning or error notice shows a tone icon and starts with its
  tone in words for screen readers, so a notice needs no title to carry its
  tone. Set `tone_text` to translate those words.
- Empty regions: use `empty_state` with an explanation, a `title` when the
  region needs one to say what is missing, and the way forward in its
  `actions` slot. One message with no title is a whole empty state. Do not make it a live region; let the
  change that emptied the region announce itself.
- Check visual changes in a browser through the catalogue, in light and dark
  and at a narrow width, as well as with tests.
