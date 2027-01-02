# Armature

The frame under a Phoenix design system.

A sculptor builds an armature before the clay goes on. Armature does the same
for Phoenix component libraries. It gives you the levels, the composition
rules, the token contract and a set of accessible baseline components. Your
application supplies the look and the components that are its own.

[Browse the component catalogue](https://vetzal.ca/armature/)

> **Status:** 0.10.0, early. The public surface can change between minor
> versions until 1.0.0. See [CHARTER.md](CHARTER.md) for scope.

[armature-egui](https://github.com/svetzal/armature-egui) is the sibling
library for Rust applications built with egui. It shares Armature's token
roles, component names, default words and observable behaviour, not its
code. Each library keeps the idioms of its own language.

## The level model

| Level | What it is | May use |
| --- | --- | --- |
| Tokens | Named colour, type, space and shape roles (CSS custom properties) | — |
| Atoms | One native element with one meaning | Tokens |
| Layouts | Arrangement only: stack, cluster, grid, split | Tokens, atoms |
| Molecules | A small group of atoms with one job | Levels below |
| Organisms | A self-contained section of an interface | Levels below, distinct peer organisms |
| Templates | A whole page structure | Levels below |

Armature checks these rules in your test suite, not only in documentation.

## How a consumer uses it

1. Add the dependency to `mix.exs`:

   ```elixir
   {:armature, "~> 0.10"}
   ```

2. Set the token values in your own stylesheet. Each application looks like
   itself.
3. Declare your own components in your registry, next to the baseline ones.
4. Run the registry checks in your tests.

## Guidance for coding agents

Armature ships `usage-rules.md`: short, imperative rules for building with it.
Agents working in your application follow it when it is in your `AGENTS.md`.
Pull it in with [usage_rules](https://hex.pm/packages/usage_rules):

```elixir
# mix.exs
def project do
  [
    # ...
    usage_rules: [file: "AGENTS.md", usage_rules: [:armature]]
  ]
end

defp deps do
  [
    # ...
    {:usage_rules, "~> 1.2", only: :dev}
  ]
end
```

```bash
mix usage_rules.sync
```

The sync keeps only the packages you list, so list every package whose rules
your `AGENTS.md` already carries (for example `"phoenix:html"`). Where an
older rule tells agents to use Phoenix's generated core components, say in
your own `AGENTS.md` that Armature's rules take precedence.

### The design skill

The rules say how to call each component. The `armature-design` skill says how
to make a good screen from them: which composition suits the task, what to lead
with, where a border is worth having, and how to judge the rendered result. Its
reference holds complete example screens to copy from. Agents load it when they
work on a screen, so it adds little to every other session. Add it with the
`skills` option:

```elixir
usage_rules: [
  file: "AGENTS.md",
  usage_rules: [:armature],
  skills: [package_skills: [:armature]]
]
```

`mix usage_rules.sync` then writes it to `.claude/skills/armature-design/`. Set
`location` in `skills` if your agent reads skills from another folder.

## Styles and optional Barlow fonts

The sans token selects Barlow with a system fallback. Barlow 400 and 600 ship
under the SIL Open Font License in `priv/static/fonts/OFL.txt`; the library
code remains MIT licensed. Loading the font stylesheet is optional. Every
weight Armature uses is one of these two faces, so the browser never
synthesizes a bold.

The base icon set is vendored from [Lucide](https://lucide.dev)
(`lucide-static` 1.58.0) under the ISC licence, which ships in
`priv/icons/LICENSE.txt`. The glyphs are data in `Armature.Icons`; there is
nothing to serve.

Serve Armature's static files from your endpoint, before its router:

```elixir
plug Plug.Static,
  at: "/armature",
  from: {:armature, "priv/static"},
  only: ~w(armature.css armature-fonts.css armature-theme.js fonts)
```

Then add these stylesheet links in your root layout:

```heex
<link rel="stylesheet" href="/armature/armature.css" />
<link rel="stylesheet" href="/armature/armature-fonts.css" />
```

The font stylesheet uses relative font URLs and `font-display: swap`. If your
application sends a content security policy, it needs `font-src 'self'` to
load the bundled fonts; a policy such as `default-src 'none'` without it makes
the browser refuse them. Alternatively, leave out `armature-fonts.css`: the
sans token then falls back to the system font. All
static assets, including both fonts and their licence, are included in the
Hex package through its `priv` file entry. Consumer token overrides belong
after the library stylesheet. See the [token guide](guides/tokens.md) and
[component guide](guides/components.md) for compact table density and facts.

## Pages without LiveView

Armature's components render on controller pages too. Interaction that sends
events (sorting, paging, selectable rows, the table toolbar's search and the
grouped navigation picker) needs a LiveView today; on a controller page use
ordinary links and `GET` forms instead.

`theme_switch` works on a controller page through `armature-theme.js`, a small
script that ships in `priv/static`. Serve it with the `Plug.Static` entry
above and load it in the root layout's `head`, so a remembered theme applies
before the page paints:

```heex
<script src="/armature/armature-theme.js"></script>
```

Omit the switch's `event` on these pages. The switch is three native radios
named `theme`. The script finds every theme switch
outside a LiveView, sets or removes `data-armature-theme` on the `html`
element, remembers the choice in `localStorage` (and carries on without it
when storage is blocked) and announces the change politely. It uses no inline
script, `eval` or inline styles, so it runs under `script-src 'self'`. A theme
your server renders on the `html` element wins over a remembered one.

LiveView applications do not need the script: the switch sends its `event`,
and the LiveView applies the theme. The script ignores any switch inside a
LiveView, so an application with both kinds of page can load it everywhere.

## Vendoring

Armature is MIT licensed. To own a frozen copy, put the source in your
repository and point the dependency at it:

```elixir
{:armature, path: "vendor/armature"}
```

Module names do not change, so your code does not change. Extend Armature
through your own modules, not by editing its source, and vendoring stays a
one-line change.

## Development

```bash
mix deps.get
mix test
mix format --check-formatted
mix credo --strict
```

To see the components in a browser, run the one-file preview. It loads
Armature from this checkout and opens <http://localhost:4020>:

```bash
elixir examples/preview.exs
```

It shows every baseline component in its states, with a light, dark and
automatic theme switch. Set `PORT` to use another port and `OPEN=0` to skip
opening the browser. The preview is a development aid and is not part of the
Hex package.

## Component catalogue

Import `Armature.Catalogue.Router` in your router and mount the development page
inside your browser scope, guarded by your application's `:dev_routes` flag:

```elixir
if Application.compile_env(:example, :dev_routes) do
  scope "/" do
    pipe_through :browser
    armature_catalogue "/dev/ui", registry: Example.UI.Registry, examples: Example.UI.Examples
  end
end
```

The catalogue uses your registry, pipeline, root layout and stylesheet. It groups
components by level after a contract-generated Tokens entry with server-calculated
contrast results. Pass `token_stylesheets: ["assets/css/tokens.css"]` to include
your overrides in those results. It shows live examples and component documentation, and links
both directions through the composition graph. Use
`Armature.Catalogue.BaselineExamples` for the baseline registry, or delegate
baseline node ids to it from your examples module. Example state is local to the
LiveView and resets on refresh. See [the catalogue guide](guides/catalogue.md)
for the examples behaviour and interactive demonstrations.

## Design library

`design/Armature.fig` holds the same tokens and components as an
[OpenPencil](https://openpencil.dev) library. Use it to design an application's
screens, and to work out a component before anyone builds it. The
[design library guide](guides/design-library.md) explains how to connect an
application's own document to it.

## Licence

MIT. See [LICENSE.md](LICENSE.md).

## Declaring and checking a registry

Armature provides registry governance, a token stylesheet and baseline components.
Add your own components alongside the baseline nodes from `Armature.UI.Registry`.
Implement the behaviour with plain data:

```elixir
defmodule Example.UI.Registry do
  @behaviour Armature.Registry
  alias Armature.Registry.Node

  @impl true
  def modules, do: [Example.UI.Elements, Example.UI.Compositions]

  @impl true
  def nodes do
    [
      %Node{
        id: :text,
        level: :atom,
        module: Example.UI.Elements,
        function: :text,
        purpose: "Displays a short text label."
      },
      %Node{
        id: :row,
        level: :layout,
        module: Example.UI.Compositions,
        function: :row,
        purpose: "Arranges labels in a row.",
        uses: [:text]
      }
    ]
  end
end
```

Every public Phoenix function component in `modules/0` must be declared. Ordinary exported functions and private components are not nodes.
Declare attributes or slots so Phoenix includes components in `__components__/0`.
Ids are unique atoms; uses are node ids. Levels are `:atom`, `:layout`,
`:molecule`, `:organism`, and `:template`. Tokens are not nodes. Composition
must go strictly downward; organisms may also use distinct peer organisms.
Layouts may use atoms only.

Add a test file containing:

```elixir
defmodule Example.UI.RegistryTest do
  use Armature.RegistryCase, registry: Example.UI.Registry
end
```

This generates a separate test for each structural check. Declared uses are
compared with compiler-resolved function captures in each component's BEAM
debug info. Local private components and Phoenix's generated default-attribute
wrappers are followed within the same module. Elixir resolves aliases, imports,
`require`, nested self aliases and `__MODULE__`; Armature does not parse source
or reproduce those resolution rules. Calls match exact module/function pairs,
so another module's same-named component cannot satisfy a declaration.
Unregistered calls produce violations. Phoenix.Component calls are ignored;
imported library components with builtin names still count. Dynamic dispatch
is not inferred.

Component modules **require debug info**, enabled by default in dev and test.
Missing debug info raises a diagnostic asking you to enable it and recompile.
Component source files need not be present.

Optional checks and additional builtin names can be configured:

```elixir
use Armature.RegistryCase,
  registry: Example.UI.Registry,
  extra_builtins: ["external_widget"],
  docs_path: "guides/components.md",
  test_source_glob: "test/ui/**/*_test.exs"
```

The docs check reads tables beneath `## Atoms`, `## Layouts`, `## Molecules`,
`## Organisms`, and `## Templates`. First-column backticks name node ids.
A second column can list backticked use ids separated by commas, or `—` for
no dependencies. A prose second column, or a third column, is a purpose
column. Its text must match the node's `purpose`, so the guide and the
registry cannot drift apart. For example:

```markdown
## Atoms
| Component | Uses |
| --- | --- |
| `text` | — |

## Layouts
| Component | Uses |
| --- | --- |
| `row` | `text` |
```

For the optional test inventory, add this line to `test/test_helper.exs`,
before test files compile:

```elixir
Armature.Registry.TestTracer.install()
```

The tracer records compiler-resolved remote and imported function/1 calls and
captures (including HEEx calls) inside modules in matching files. Test modules
may compile in memory and do not need debug info. Missing tracer installation
raises a diagnostic naming the line to add. This inventory flags absent
identities; it does not prove that tests execute or assert the calls.

Inventory registry tests must be **synchronous**. `mix test` compiles all
selected test files before running synchronous tests, while asynchronous tests
can start during compilation. `Armature.RegistryCase` rejects `async: true`
when `:test_source_glob` is enabled. Direct calls to `snapshot/2` with that
option must also run in synchronous tests. Only files compiled in the current
run count; run the full matching suite when checking the inventory, rather than
a filtered or partitioned subset.

Both optional checks are off unless configured. Paths are relative to the
working directory; an empty test glob reports all nodes as untested.

Checks can also run without ExUnit assertions:

```elixir
snapshot = Armature.Registry.snapshot(Example.UI.Registry)
Armature.Registry.Checks.composition(snapshot) # [] when clean
Armature.Registry.Checks.markup_uses(snapshot)
```

The snapshot is an `Armature.Registry.Snapshot` struct. It reads optional
Markdown documentation and inspects compiled modules
and the recorded test inventory once. Each check is a
pure function of that captured data and returns tagged violation tuples.
`Armature.Registry.levels/0` lists levels in order, and
`Armature.Registry.at_level/2` selects a registry's nodes at a given level.

## Token stylesheet

Import the stylesheet into your Phoenix `assets/css/app.css`; the bundler
inlines it, so no separate static route or JavaScript is needed:

```css
@import "../../deps/armature/priv/static/armature.css";
```

For a path dependency, adjust the path to its `priv/static/armature.css`.
With Tailwind v4, keep CSS imports before other rules and retain the generated
`source(none)` and `@source` directives. Import Armature first so its layers
also precede Tailwind's layers:

```css
@import "../../deps/armature/priv/static/armature.css";
@import "tailwindcss" source(none);

@source "../css";
@source "../js";
@source "../../lib/example_web";
```

Armature uses `armature.tokens`, `armature.base` and `armature.components` cascade layers. Set your
own values in unlayered CSS after the imports. This neutral example changes
spacing, typography and surface contrast:

```css
:root {
  --armature-font-sans: ui-sans-serif, system-ui, sans-serif;
  --armature-space-4: 1.125rem;
}

:root, [data-armature-theme="light"] {
  --armature-ink: #181818;
  --armature-paper: #ffffff;
}

@media (prefers-color-scheme: dark) {
  :root:not([data-armature-theme="light"]) {
    --armature-ink: #fafafa;
    --armature-paper: #181818;
  }
}

[data-armature-theme="dark"] {
  --armature-ink: #fafafa;
  --armature-paper: #181818;
}
```

Set `data-armature-theme="light"` or `data-armature-theme="dark"` on the
`html` element to choose a theme; omit the attribute to follow the system preference.
There is no `"auto"` value: an element without the attribute inherits the
page's tokens, including your overrides. The attribute also supports themed
subtrees. An element that carries it declares only that theme's colour tokens
on itself and inherits every other token, so a `:root` override of spacing or
typography reaches it. Your colour overrides reach it only through the
matching theme selectors above; put each light colour before its dark
counterparts, as shown, so an explicit dark theme wins.

The base layer provides focus rings, `.armature-sr-only`, reduced motion and
forced-colour state cues. It does not reset elements or style components.
Components use `var(--armature-...)` for their visual properties. Use both
`--armature-control-height` and `--armature-target-size` as minimum dimensions;
they rise to 44px for coarse pointers and viewports at most 40rem wide.
Preserve that minimum in consumer overrides.

[The token guide](guides/tokens.md) lists every role and required contrast pair,
generated from `Armature.Tokens`. Check those pairs in both themes whenever
you change colour values. Feedback must include text or a symbol; selected
items need a non-colour cue such as an outline, marker or label.

## Using baseline components

The baseline components live in one module per level:
`Armature.Components.Atoms`, `Layouts`, `Molecules`, `Organisms` and
`Templates`. `use Armature.Components` imports all five. In your consumer's
HTML helpers, use Armature, then exclude Phoenix's own link:

```elixir
use Armature.Components
import Phoenix.Component, except: [link: 1]
```

Then use:

```heex
<.form for={@form} id="example-form">
  <.stack>
    <.field field={@form[:name]} label="Name" hint="Use a short name." />
    <.cluster>
      <.button type="submit">Save</.button>
      <.link href="/">Return</.link>
    </.cluster>
  </.stack>
</.form>
```

Create `@form` with `Phoenix.Component.to_form/2`. Import the stylesheet as
shown in [the token guide](guides/tokens.md). See [the component guide](guides/components.md)
for plain controls, translation, notices, layouts and accessibility responsibilities.
A control outside `field` takes the `label` atom, which binds to it by `for`.

Data components include `data_table`, `table_toolbar`, `pagination`, `inspector`
and `record_header`. The `table_inspector` template composes the browsing workflow
with named selection buttons, a skip link, polite selection announcements and
an `empty_state` with a Clear search action when a search finds nothing.
The `list_inspector` template is the same workflow for a searchable list of
records that needs no columns, sorting or paging, built from `list_row`
molecules in a listbox where the arrow keys move and select.
Consumers own searching, sorting, paging and selection. Run `elixir examples/preview.exs`
to explore 200 synthetic records in both themes; see the component guide for event
payloads and composition examples.

Application components include `app_shell`, `side_nav`, `top_bar`, `page_heading`,
`grouped_nav`, `theme_switch` and `panel`, with the `eyebrow` atom for contextual
labels. They provide named landmarks, skip navigation, responsive component
navigation and a native Light/Dark/Auto choice. Consumers own URLs, selection
and theme state; see [the component guide](guides/components.md#application-shell).
