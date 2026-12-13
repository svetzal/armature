---
name: armature-design
description: >-
  Compose screens that look good with Armature components in a Phoenix
  application. Use when you build, redesign, restyle or review a LiveView, HEEx
  template or page that uses Armature: choosing between a table, a queue, a
  record page, settings rows or an inspector, arranging panels, setting
  hierarchy and density, choosing brand tokens, or fixing a screen that feels
  cluttered, flat, boxy or amateur. Use it for any visible change, even when
  the request does not mention design.
---

# Design a screen with Armature

The usage rules say how to call each component. This skill says how to make a
good screen from them. A screen can obey every rule and still be ugly: correct
components, stacked in the order the data arrived, all equally loud.

## Work in this order

1. **Say what the person came to do**, in one sentence. "See who is waiting and
   deal with them" is a task. "Show requests" is a table name.
2. **Rank what is on the screen**: the one thing they need first, what they need
   to act on it, and everything else. Remove what serves no one, or move it one
   click away.
3. **Choose one composition** from the table below. Read its example in
   [compositions](references/compositions.md) before you write markup.
4. **Build it with realistic content**: long names, a missing value, one record,
   many records, none.
5. **Render it, look at it, and revise it.** See "Look at it". Expect to change
   something. A first draft is never the finished screen.

Change the arrangement before you change the styling. Most bad screens have a
ranking problem, and no amount of padding fixes that.

## Choose the composition

| The person wants to | Compose |
| --- | --- |
| Deal with what is waiting, and look back at the rest | Work queue: a narrow column of what needs them beside a wide history |
| Find one thing among many and open it | Directory: search and a table directly on the page |
| Compare records while reading one of them | Directory with an inspector: `table_inspector`, or `list_inspector` when columns add nothing |
| Understand one thing and act on it | Record page: a narrow summary beside the wide evidence |
| Check or change a few settings | Settings rows: label, value and action on one line |
| Fill in a long form | One column of `field`s in named groups, with the save action in reach |

Show each thing once. If a record leads the page because it needs attention, leave
it out of the list below, or the reader has to work out that they are the same.

One page, one composition. If you need two, you probably have two pages, or
`tabs`.

## Set the hierarchy

- **Use three levels of text and stop.** A large page heading, section headings,
  then body. Facts pair a small muted label with an emphasised value. If you want
  a fourth size, you have too many sections.
- **Allow one primary button in view.** Use `variant="secondary"` for the rest, a
  `link` for going somewhere, and `action_menu` for rare or per-row actions. A row
  of primary buttons tells the reader nothing. Never repeat a primary button per
  row.
- **Keep the accent scarce.** It belongs to the current place, the primary action
  and the selection. An accent on a heading or an icon for decoration spends it.
- **Give tone only to exceptions.** Mark what is late, failed or waiting. When
  every row has a coloured `status`, the failed one disappears. Show ordinary
  values and "None" as plain or muted text.
- **Put urgent things first in the reading order**, not only in red. On a narrow
  screen the first region is the only one the person sees.

## Arrange the space

- **Use unequal columns for unequal things.** A third beside two thirds reads as
  "summary and substance". Equal columns say both sides matter equally, and
  usually they do not. `split` and `grid` make equal columns, so write the
  uneven grid in the example as an application layout.
- **Align everything to the page heading's left edge.** The heading, search, table
  and panels share it.
- **Limit the measure.** Hold prose near 68 characters and settings near 46rem.
  Wide tables may use the full width. Empty space at the right is fine; a label
  at one edge with its value at the other is not.
- **Group by distance.** Keep space inside a group clearly smaller than the space
  between groups. Use `--armature-space-1` to `-2` within a fact, `-3` to `-4`
  between siblings, `-6` to `-8` between groups.
- **Do not stretch a small panel to match a tall neighbour.** Use
  `align-items: start`. A panel that is mostly empty looks broken.

## Earn every border

A `panel` says "this is one thing, separate from its neighbours". Use it when two
or more regions sit side by side and the reader must tell them apart.

- A page with a single region needs no panel. Put the table or the rows on the
  page itself.
- Never put a panel in a panel. Inside one, separate with space first, then a
  hairline in `--armature-line`.
- A grid of small boxes that each hold one number is a `facts` list. Write it as
  one.
- A repeated item earns its own border only when it carries several lines and
  its own action, as in a queue. Otherwise use rows.

## Choose the density

Use `density="compact"` when people scan many rows and compare values. Keep the
default when they read each row or touch the screen. Pick one density per
screen. Right-align numbers with `numeric`, and keep cells to one line plus, at
most, one `small` line.

A table keeps each cell on one line and scrolls inside itself when it is too
tall or too wide. So:

- Count the rows you see against the rows you passed. A cut-off table looks
  finished. For a short list, show every row (`data-rows="all"` in the example).
- Put the columns that decide first. On a phone the rest are off screen.
- If people will work from a phone and need every column, use rows, not a table.

## Write less

- Cut the paragraph under the heading unless it tells the reader something they
  cannot see. Never describe the page they are looking at.
- Name a section for its content in the reader's words: "Needs a reply", not
  "Pending items panel".
- Say nothing is there in one line, in the place it would be. A quiet region
  should take little room. Offer an action only when there is one to take.
- Let a button say what it does: "Mark returned", not "Submit" or "Update status".

## Give it a character

Armature's default look is a neutral start. A product with its own character
changes a few tokens, not the components:

- A warm or cool `canvas` with a slightly lighter `paper`, so panels lift without
  shadows.
- One deep `ink`, used for text and tinted into `muted` and `line`. Avoid pure
  black and neutral grey beside a coloured canvas.
- One accent that contrasts with the ink. Add a second hue only for status.
- A display face for the brand and the page heading only. Everything else stays in
  one sans face.

Design the dark theme as its own palette. Keep the order of surfaces: the paper is
lighter than the canvas in both.

## Look at it

Tests do not see a screen. Open the page in a browser and take screenshots:

- at 1440 pixels and at 390 pixels wide, in light and in dark
- with realistic data, with one record, with none, and with an error

Then answer these from the picture, not from the code:

1. Squint, or shrink it to a thumbnail. What stands out first? Is it what the
   person came for?
2. Cover the headings. Can you still tell which things belong together?
3. Count the primary buttons, the coloured badges and the boxes. Which can go?
4. Where is the largest empty area? Is it calm, or a hole inside a box?
5. Do the left edges line up? Does anything wrap badly, truncate a name or scroll
   sideways?
6. Does anything that floats cover content?
7. Put it beside the [component catalogue](https://vetzal.ca/armature/) and the
   best page in this application. Which looks unfinished, and why?

Fix the worst answer, render again, and repeat until the answers are dull. Report
what you looked at. If you could not render the screen, say so, and say that its
appearance is unchecked.

## When you review an existing screen

Give the ranking first: what it should lead with, and what it leads with now. Then
name at most five changes, largest effect first. Prefer removing and rearranging to
adding. [Compositions](references/compositions.md) ends with a weak screen and its
repair.
