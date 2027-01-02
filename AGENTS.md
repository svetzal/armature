# Armature agent guidance

Why this project exists and what it will and won't do: @CHARTER.md

**Agent**: elixir-phoenix-craftsperson

<!-- armature-shared:begin (identical in armature and armature-egui; edit both) -->
## Armature: one design system, two libraries

`armature` (Phoenix, Hex) and `armature-egui` (egui, crates.io) implement one
design system. Stacey's intent (2026-12-03 and 2026-12-04):

- **Idiomatic code, identical experience.** Each library's API is natural to
  its platform. What a person sees and does is the same in both: appearance,
  keyboard behaviour, interaction behaviour, semantics and default words.
- **Full keyboard behaviour is the norm, not the exception.** Every
  interactive component implements the keyboard model of its WAI-ARIA APG
  pattern. Each library tests every key: Playwright for Armature and
  egui_kittest for armature-egui.
- **The same components in both.** A component that exists in only one
  library is a parity gap until the other has it, or until `UX-CONTRACT.md`
  says why it is platform-only.
- **Borrow from shadcn/ui.** Its catalogue is the inspiration for which
  components to add, composed through Armature's levels. Its code and styling
  are not.
- **Releases happen when Stacey calls them.** Neither library publishes or
  bumps its version for release on an agent's initiative. Each library's
  AGENTS.md describes its release steps.

`UX-CONTRACT.md` holds the shared contract: what must match, what may differ,
where the truth lives, how to change the UX, and the contract for each
component. It is replicated byte for byte in both repositories, like this
block. To change the UX:

1. Edit `UX-CONTRACT.md` (and this block) in this repository.
2. Copy both, unchanged, to the sibling repository in the same session.
3. Implement the change in both libraries, or record it as pending in
   armature-egui's `PARITY.md`.
4. Compare both libraries side by side, in light and dark.

The `ux-contract` gate (`scripts/check-ux-contract`) fails when this block or
`UX-CONTRACT.md` differs from the sibling repository's `main`. These two shared
texts are the only things you copy into the sibling repository. Do not change
the sibling's code from this repository. When the gate fails because the
sibling changed the contract, copy its version here, or report the conflict
when the two copies disagree in substance.
<!-- armature-shared:end -->

## What this library is

Armature governs the structure of a Phoenix component library. Consumers
supply the look (token values) and their own components (registered
extensions). Read the charter's non-goals before you add anything. The test
for a new public function or component is: would an unrelated Phoenix
application want it? If not, it belongs in a consumer.

## The level model

The levels are tokens, atoms, layouts, molecules, organisms and templates, in
that order. Each level composes only the levels beneath it, except organisms
may use distinct peer organisms. Layouts arrange and carry no meaning of their
own. Do not add a level, rename one, or relax a
composition rule without a changelog entry that says why.

## Parity and keyboard: Armature's side

The shared block above and `UX-CONTRACT.md` state the intent and the
contract. In this repository:

- When a component needs a hook for its keyboard model, ship the hook in
  `priv/static/` with the component, and register it in
  `test/browser/connect.js`. `examples/preview.exs` picks it up from
  `priv/static/`, and `integration_test/hooks_files_test.exs` fails if
  `connect.js` misses it.
- Playwright is the evidence for keys: it presses every documented key in a
  real browser. LiveViewTest cannot press keys, so it does not count here.
- Each interactive component documents its keys in `guides/components.md`,
  in the keyboard table and in its own section. Where Armature departs from
  the APG pattern, the guide says so and why.
- Record every change to appearance, keys, behaviour, semantics or words in
  the changelog entry, and in `UX-CONTRACT.md` in the same commit.

## The design library

`design/Armature.fig` is Armature as an OpenPencil library. OpenPencil holds
design intent, Armature makes it real, and applications use it. Read
`guides/design-library.md` before you open or change the file.

- New components start on the Proposals page. Build a section that has the
  status Ready for dev. Do not build one without a status.
- Once a component is in Armature, the code is the reference. When you change
  how a component looks, or add one, update the library in the same piece of
  work, publish it, and set the section to Completed.
- After you change a token in `priv/static/armature.css`, import the tokens
  into the library.
- Edit components in place. Deleting and redrawing one breaks every
  application document that uses it.
- Save and close the file in OpenPencil before a command writes to it.

## Rules for the code

- Components are Phoenix function components with `attr` and `slot`
  declarations. No macros that generate components; a reader must be able to
  jump from a call to its definition.
- A molecule's or organism's contract (`@doc`, `attr`, `slot`, public `def`)
  lives in its level module; its body lives in the nested family module
  (`organisms/tabs.ex`).
- Components style themselves only through the token contract (CSS custom
  properties). No hard-coded colours, sizes or fonts. No Tailwind classes in
  library markup; consumers may or may not use Tailwind.
- Read the design goals in CHARTER.md before you build or change a component.
  They are requirements, not aspirations.
- Native elements first. Every control has an accessible name. State is never
  shown by colour alone. WCAG 2.2 AA is the floor; meet AAA criteria where the
  charter says to.
- Design every state of a component (hover, focus, active, selected, disabled,
  invalid, empty, loading, error), not only the default one.
- Check visual work in a browser through the catalogue (`elixir
  examples/preview.exs`), in light and dark and at a narrow width, before you
  call it done. Tests alone have missed visual defects here before.
- Build compositions from lower-level components. Keep application state
  (data, sort order, selection, pages) out of components.
- No consumer names, brands or business terms in this repository. Examples use
  neutral synthetic content.
- Keep the public surface small. Anything public is a semver commitment.
- The suite that runs on every build (`mix test`, under `test/`) does no
  I/O: no file reads, globs, writes or compiles, no environment variables, no
  real clock. It starts no endpoint or LiveView process. Put each decision in
  a function that takes plain data (file contents, listings, times) and test
  it there. Test a catalogue page with `Armature.CataloguePageCase`, which runs
  the page's own callbacks on a plain socket. A check that a real file, a
  compile or a running LiveView must pass goes in `integration_test/`.
- The integration suite is not a gate on every build.
  `.github/workflows/integration.yml` runs it every night and before
  `publish-hex`. Run it yourself with `mix test test integration_test`. Name
  both directories, because the registry check needs the component tests
  loaded in the same run. When a nightly run fails, fix it before other work.
- A test verifies one behaviour and is named for it. If the name needs "and"
  or a comma, split the test; share rendered documents through `setup`.
- A component's catalogue demonstration lives in
  `lib/armature/catalogue/baseline_examples/`, with its description. One that
  owns state or events gets its own module in its level's directory
  (`organism_demos/dialog.ex`), listed in `baseline_examples.ex`, with a test
  in the same place under `test/baseline_examples/`. One that only renders
  stays in the level's module. The Playwright specs drive its `#example-*` ids.
- `usage-rules/skills/armature-design/` is the design skill that consumers
  install. Its example screens are compiled and rendered by the integration
  suite. When you change one, run `npx playwright test compositions` and look
  at the screenshots in `test-results/`. Add an example only for a composition
  the skill names.

## Versioning and releases

Semantic versioning, starting at 0.1.0. Version 1.0.0 is the signal that the
public surface is stable enough for external consumers. Before 1.0.0, a minor
version can break the public surface, and its changelog entry says
how to migrate. Record every change under `## [Unreleased]` in
`CHANGELOG.md`. Publishing to Hex needs Stacey's approval.

### Releasing

A release happens only when Stacey calls it. When she has, follow these
steps in order:

1. Sync `main` (`git pull --rebase`) and confirm the working tree is clean.
2. Choose the version. Before 1.0.0, a release that changes the public
   surface is a minor version; one that only fixes is a patch.
3. In `CHANGELOG.md`, move everything under `## [Unreleased]` into
   `## [X.Y.Z] - YYYY-MM-DD` and leave `## [Unreleased]` empty. When the
   public surface changed, start the section with an "Upgrading from" part
   that names each changed selector and attribute, every hook a consumer
   must register (with its import line), and every other break. Compare
   `git log vPREVIOUS..main` with the section and add what is missing.
   Update the compare links at the end of the file.
4. Set `@version` in `mix.exs` to `X.Y.Z`, and the version in the README's
   status line and install snippet.
5. Run every gate in `.hone-gates.json`, then the integration suite
   (`mix test test integration_test`), then `mix hex.build`, and check
   that the package lists the hooks in `priv/static`.
6. Commit the changelog, version and README together as
   `Release X.Y.Z`, and push `main`. Wait for that push's run of
   `.github/workflows/build.yml` to pass. A release builds from the tag,
   so a failing run on `main` stops the publish.
7. Tag the commit `vX.Y.Z` and push the tag.
8. Create the GitHub release with that changelog section as its notes:
   `gh release create vX.Y.Z --title vX.Y.Z --notes-file <section file>`.
   Publishing the release starts `.github/workflows/build.yml`. Its
   `publish-hex` job starts only after the `validate` and `integration` jobs
   pass. It checks that the tag matches `@version` and publishes with the
   `HEX_API_KEY` repository secret.
9. Check that run's result once (`gh run list --workflow build.yml
   --event release`, then `gh run watch <id>`), and confirm with
   `mix hex.info armature` that the version is on Hex. If the job fails,
   stop and report it; do not publish again by hand.

## Quality gates

Run all of these before you commit. All must pass.

```bash
mix format --check-formatted
mix compile --warnings-as-errors
mix credo --strict
mix test --cover
mix deps.audit
mix dialyzer
npm run test:browser
```

The browser suite needs `npm ci` and `npx playwright install chromium` once,
as in `guides/catalogue.md`.

## Git

Trunk-based. Commit to `main` and push. No branches, no pull requests.
