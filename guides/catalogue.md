# Component catalogue

The catalogue is a development page for the registry your application declares.
It lists baseline components and your extensions together, grouped in level
order. Each node shows its purpose, live examples and its function's `@doc`
text as usage and accessibility notes. Uses and Used by links come directly
from `nodes/0`; do not maintain a second graph. Document accessibility behaviour
in each component's `@doc`.

## Static catalogue

[Browse the baseline catalogue on GitHub Pages](https://vetzal.ca/armature/).
Each component has a shareable page. The level links, mobile picker, token
samples, theme switch and preview widths work without a server. Examples
show their initial state. To try actions that need LiveView, run
`elixir examples/preview.exs` from the repository root.

On pushes to main, Playwright exports the browser host's initial catalogue
HTML, follows the registry links and tests the result under the project path.
After validation, GitHub Actions deploys only the contents of `tmp/pages`.
To reproduce the export locally with the browser tooling installed, run
`npx playwright test pages.spec.js`. Serve `tmp/pages` with any static HTTP server.

## Mounting

Import the router macro, then mount it inside your existing browser scope:

```elixir
import Armature.Catalogue.Router

if Application.compile_env(:example, :dev_routes) do
  scope "/" do
    pipe_through :browser
    armature_catalogue "/dev/ui",
      registry: Example.UI.Registry,
      examples: Example.UI.Examples,
      title: "Armature",
      token_stylesheets: ["assets/css/tokens.css"]
  end
end
```

Use your application's existing `:dev_routes` compile-time setting. Keep this
scope out of production; the catalogue does not add authentication. It defines
LiveView routes only and inherits your pipeline, root layout and LiveSocket.
Load `armature.css` and your token overrides in that layout, just as for your
other components. No additional JavaScript bundles are required. Register the
`ArmatureToolbar`, `ArmatureList`, `ArmatureGrid`, `ArmatureMenu`,
`ArmatureDialog`, `ArmatureToasts`, `ArmatureTabs`, `ArmatureCalendar`,
`ArmatureDatePicker`, `ArmatureDateTime`, `ArmatureCombobox`, `ArmatureTree`, `ArmatureTreegrid`, `ArmatureSearch`, `ArmatureSplitter`, `ArmatureSlider`, `ArmatureFeed`, `ArmatureConversation`, `ArmatureAttachments` and `ArmatureComposer` hooks in your
LiveSocket, as the [component guide](components.md#the-toolbar-hook) shows,
so the `toolbar`, `list_inspector`, `data_table`, `table_inspector`,
`action_menu`, `confirm_dialog`, `toast_group`, `tabs`, `calendar`,
`date_picker`, `combobox`, `tree_view`, `tree_grid`, `split`, `field` slider, `feed`, `conversation`, `attachments` and `composer` examples have their
full behaviour. Without them the
examples still work with Tab, Enter selects a list option or a table row, and
a click opens the menu or selects a tab; only the confirmation dialog needs
its hook to open.
The catalogue renders its own presentation inline from
`priv/catalogue/catalogue.css`, so your layout loads only `armature.css`. A
content security policy must allow inline styles on the catalogue route, as its
token specimens already require.
Nested and aliased scopes are supported. The live session defaults to
`:armature_catalogue`; give multiple mounts distinct `:live_session_name` atom
options, following the mountable Phoenix page pattern.

A URL such as `/dev/ui?node=field` selects a component. Navigation uses patches,
so browser Back and Forward restore entries without resetting example state.
Unknown identifiers display the index safely. The component navigation marks
its current entry with `aria-current="page"`, and navigation moves focus to
the new page heading.

The theme control defaults to Auto, which sets no attribute: the catalogue
inherits your page's tokens, so components look exactly as they do in your
application. Light and Dark set `data-armature-theme` on the catalogue
container, which declares that theme's colour tokens there and inherits the
rest. They show your colours only if your colour overrides also match
`[data-armature-theme="light"]` and `[data-armature-theme="dark"]`; see the README token stylesheet example.

## Application shell

The catalogue uses the baseline application components. Its configurable `:title`
(default "Armature") appears in the wordmark and top-bar path; the subtitle is
"Component catalogue". The rail lists Tokens, then Atoms through Templates.
The wordmark links back to the catalogue index with a LiveView patch.
Each level link uses `?level=atom` (or the corresponding level) and opens that
level's first component. The secondary list contains only the selected level;
the index shows all groups. Existing `?node=component` URLs and both relationship
directions continue to work, including browser Back and Forward.

Every page has a contextual eyebrow, a focusable heading and a skip link targeting
that heading. At 1280px and 800px the shell keeps its 210px rail. Below 800px it
narrows to 155px; at 520px the rail is still beside the content, while at 375px
it becomes a wrapping row. Below 760px the secondary component list becomes a
labelled native select that patches to the chosen component. Example panels tile
in two columns and stack below 760px. The top bar contains the labelled native
Light/Dark/Auto select, whose selected option announces the current choice.

## Tokens

Tokens is the first navigation entry, before Atoms, at `/dev/ui?section=tokens`.
It is generated from `Armature.Tokens.all/0`, grouped by first appearance of
its groups in the contract and retaining token order within each group.
Tokens are foundations, not registry nodes. The page shows colour roles and
swatches, every required contrast pair, the sans type scale and tabular
numerals, spacing, radii, control and row density, cue width and focus rings.
Samples render with `var(--armature-…)`, so the theme control and the token
stylesheets loaded in your layout govern their appearance.

Examples that render in their own document, such as `app_shell` and
`record_header`, draw in Barlow like the rest of the catalogue. The
catalogue serves Armature's `armature-fonts.css` and its two Barlow files
under `armature-fonts/` below its own path, and each such preview links
that stylesheet, so the host serves nothing extra. A content security
policy needs `font-src 'self'`, as for the fonts in your layout.

The optional `:token_stylesheets` router option lists consumer CSS files in
load order, relative to the application's working directory (absolute paths
also work). Files are read at request time after Armature's shipped defaults;
there is no polling. Keep the catalogue in development routes. The option
reads files for server calculations; it does not load CSS into the browser.
Load those same files in your existing layout or asset bundle.

Every required colour pair reports its server-calculated WCAG ratio, minimum
and **Pass** or **Fail** in every context: Light and Dark in Auto, each
explicit theme under a matching system preference, and each explicit theme
under the opposite system preference.
Auto evaluates inherited `:root` tokens under each system preference.
Explicit modes evaluate the theme container's own declarations over those
inherited values. Thus a root-only override can change Auto while leaving an
explicit theme unchanged. Values for all six contexts are listed alongside
each token, independent of the currently selected visual theme.

See [the token guide](tokens.md#checking-consumer-overrides) for the supported
stylesheet syntax and the one-call consumer test.

The Tokens page opens with a short statement and ten themed panels: surfaces,
accents and focus, status, rail, typography, rhythm, shape, density, motion and
contrast. Panels use the catalogue's container grid: two columns when its own
width is at least 760px, one below that. Specimens use baseline components and
visible captions, including forced focus, hover and pressed states. Focus or
hover the motion sample to run its fast and base transitions; reduced motion
stops displacement.

A reference below the panels is generated from `Armature.Tokens.all/0` and
lists every token's group, role and values in all six contexts. The Contrast
panel collects all required pairs in one table with minimum, ratio and Pass or
Fail in words. Both tables are `data_table` compositions with compact density,
so they scroll inside their panels like any other data table. Both tables use the configured consumer stylesheets;
switching the visual theme does not hide other contexts.

## Supplying examples

Implement `Armature.Catalogue.Examples`. Each node id maps to a list of maps
with a title, a short state description and a function component capture:

```elixir
defmodule Example.UI.Examples do
  use Phoenix.Component
  @behaviour Armature.Catalogue.Examples

  @impl true
  def examples(:custom_action) do
    [%{title: "Available action", description: "Activation updates a local count.", render: &action/1}]
  end

  def examples(id), do: Armature.Catalogue.BaselineExamples.examples(id)

  @impl true
  def init do
    Armature.Catalogue.BaselineExamples.init() |> Map.put(:activations, 0)
  end

  @impl true
  def handle_event("custom:activate", _params, state) do
    %{state | activations: state.activations + 1}
  end

  def handle_event(event, params, state) do
    Armature.Catalogue.BaselineExamples.handle_event(event, params, state)
  end

  @impl true
  def streams(state), do: Armature.Catalogue.BaselineExamples.streams(state)

  attr :state, :map, required: true
  defp action(assigns) do
    ~H"""
    <Armature.Components.Atoms.button phx-click="custom:activate">Activate</Armature.Components.Atoms.button>
    <p role="status">Activated {@state.activations} times.</p>
    """
  end
end
```

Render callbacks receive `@state`. The optional `init/0` callback initializes
it once per mount (including disconnected rendering); without it, state is an
empty map. The optional `handle_event/3` callback receives event name, params
and current state, and returns the next state. Keep callbacks free of
persistence and external effects. All demonstrations share that state, including
when navigating between related nodes. Refresh resets it. Use distinct event
names; `catalogue:` is reserved. Return unchanged state for unknown events.

An example that needs a LiveView stream names it in the optional `streams/1`
callback, which returns a keyword list of stream names and their items for the
current state. The catalogue streams each one through its own socket after
`init/0` and after every event, again with `reset: true` whenever its items
change, and render callbacks receive them as `@streams`. The baseline's
`data_table` example streams `example_stream_records`; delegate `streams/1`
to `Armature.Catalogue.BaselineExamples` as for the other callbacks, or that
table takes its rows as a list.

Returning `[]` renders “No examples supplied for this component.” Demo
components can remain private and are not registered library components.
Examples with multiple entries must use unique DOM ids throughout.

For Armature alone, use `Armature.UI.Registry` and
`Armature.Catalogue.BaselineExamples`. The baseline demonstrates meaningful
control and feedback states, all layouts and 200 generated records with
complete-set search, sorting, 10/25/50-row pages and retained selection. Run
`OPEN=0 PORT=4021 elixir examples/preview.exs` to serve the same catalogue at `/`.

Examples that render main, header or footer landmarks are isolated in a titled
iframe. Its `srcdoc` includes the rendered example and Armature stylesheet, so
the catalogue keeps exactly one main landmark. Native preview controls offer
Wide, 800px, 520px and 375px widths and announce the current choice. The frame
inherits the selected example theme; Auto follows the browser's colour scheme.
Isolated examples are static previews; use inline demonstrations for LiveView
events. Shell, grouped navigation and panel grids reflow by their own size,
including inside the preview. Selectable table examples use a single row-label
button per row; additional actions belong in non-selectable tables or details.


## Browser verification

Use the pinned Elixir 1.18.5 and OTP 28.5.0.7 toolchain from CI, then run:

```sh
MIX_ENV=test mix deps.get
npm ci
npx playwright install --with-deps chromium
npm run test:browser
```

Playwright starts and stops `test/browser/server.exs` on 127.0.0.1:4022. Keep
that port free. The test-only Bandit endpoint hosts the existing catalogue at
`/ui` and controller fixtures at `/fixtures`; both use real Armature components
and packaged assets. Controller fixtures enforce an external-assets-only CSP.
The catalogue retains its inline preview styles, as in the normal preview.
Browser builds use `_build/browser` to avoid competing with ExUnit compilation.
`playwright.config.js` fixes the browser's locale to en-US, so date and time
results do not depend on the host.
No separately managed server or JavaScript bundle is required.

The three suites replace behavioral source assertions as follows:

| Former source assertions | Executable browser replacement |
| --- | --- |
| Theme selectors, handlers, restoration and CSP compatibility | `theme.spec.js`: change and submit choices, computed themes, reload, server precedence, invalid/unavailable storage, synchronized switches, announcements and real LiveView events |
| Shell 800/520, grouped navigation 760, grid 520 rules and container wiring | `responsive.spec.js`: independently resized containers, measured rail/panel bounds, native picker navigation and 320px overflow checks |
| Focus outlines, disabled/invalid styling, selection cues, sticky headings, control targets and media overrides | `accessibility.spec.js`: keyboard traversal, unobscured focus while scrolling, computed states in both themes, target measurements, forced colours and reduced motion |

ExUnit still verifies token names and documented values, token-only styling,
composition restrictions, packaging, rendered semantics and pure contrast
calculations. Browser assertions use conditions and browser events, without
fixed sleeps. CI requires all three suites and uploads traces/screenshots on
failure. Open a retained trace with `npx playwright show-trace <trace.zip>` or
view the report with `npx playwright show-report`. Screenshots and reports are
build artifacts and are ignored by git.

When changing these tests, demonstrate sensitivity by temporarily disabling
the theme change listener, the shell's 800px container rule, and the base focus
outline, one at a time. The corresponding theme-change, shell-width and
keyboard-focus tests must fail. Restore each mutation and rerun its test before
running the full suite. Never commit the mutations.

For a visual walkthrough, inspect the catalogue in Light and Dark, including a
320px viewport. Exercise component navigation, the theme picker, keyboard focus
and the table example after scrolling. Automated measurements complement this
walkthrough; they do not replace the screen-reader review required before 1.0.
