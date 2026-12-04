# Armature agent guidance

Why this project exists and what it will and won't do: @CHARTER.md

**Agent**: elixir-phoenix-craftsperson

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

## Parity with armature-egui

[armature-egui](https://github.com/svetzal/armature-egui) is the sibling
library for egui. The two are idiomatic in each language and in parity in
what a person sees and does. Armature's API stays natural Phoenix (attrs,
slots, LiveView events). What must match is the visible and behavioural
contract: token values, spacing, type scale, radii, borders, focus rings,
selected states, default words, keyboard behaviour and focus movement. When
you change any of these, say so in the changelog entry so the egui side can
follow. Do not edit the egui repository from here.

## Full keyboard behaviour

Full keyboard behaviour is the norm, not the exception. Every interactive
component implements the keyboard model of its
[WAI-ARIA APG](https://www.w3.org/WAI/ARIA/apg/patterns/) pattern, not only
Tab and Enter. A composite widget (toolbar, listbox, grid) is one Tab stop
with arrow-key movement inside it. When a component needs a hook for this,
ship the hook in `priv/static/` with the component.

- Each interactive component documents its keys in `guides/components.md`,
  in the keyboard table and in its own section.
- Playwright tests every documented key in a real browser. LiveViewTest
  cannot press keys, so it does not count as evidence here.
- Where Armature departs from the APG pattern, the guide says so and why.
- The keyboard contract is part of parity: armature-egui builds to the same
  keys, so record any change to it in the changelog.

## Rules for the code

- Components are Phoenix function components with `attr` and `slot`
  declarations. No macros that generate components; a reader must be able to
  jump from a call to its definition.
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
- A test verifies one behaviour and is named for it. If the name needs "and"
  or a comma, split the test; share rendered documents through `setup`.

## Versioning and releases

Semantic versioning, starting at 0.1.0. Version 1.0.0 is the signal that the
public surface is stable enough for external consumers. Before 1.0.0, a minor
version can break the public surface, and its changelog entry says
how to migrate. Record every change under `## [Unreleased]` in
`CHANGELOG.md`. Publishing to Hex needs Stacey's approval.

## Quality gates

Run all of these before you commit. All must pass.

```bash
mix format --check-formatted
mix compile --warnings-as-errors
mix credo --strict
mix test --cover
mix deps.audit
mix dialyzer
```

## Git

Trunk-based. Commit to `main` and push. No branches, no pull requests.
