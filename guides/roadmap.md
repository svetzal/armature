# Component roadmap

This guide compares Armature with the component list of
[shadcn/ui](https://ui.shadcn.com/docs/components), read on 2026-12-04, and
orders the missing components that fit the charter by their value to Bedrock,
Roost and the Bedrock system template. It is one living document: update it
when a component ships or a judgement changes. Nothing here is built yet, and
nothing here is a commitment.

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
2. **Toast (flash).** All three consumers hand-build flash messages. A
   molecule that shows Phoenix flash as a `notice` in a polite or assertive
   live region, with a dismiss button that keeps focus somewhere sensible.
   APG: Alert. It must not take focus or time out before a person can read
   it (WCAG 2.2.1). Medium cost.
3. **Dialog.** A modal for a short form or a decision that needs input,
   beyond a yes or no. It reuses the `ArmatureDialog` hook and focus model of
   `confirm_dialog`: focus goes to the first field, Escape cancels, focus
   returns to the opener. APG: Dialog (Modal). Medium cost, much of it
   already paid.
4. **Sheet.** Bedrock's `side_sheet` shows the need: a panel that slides in
   from the inline end for a record's detail or edit form. The same native
   modal dialog and hook as Dialog, placed at the edge. APG: Dialog (Modal).
   Low cost once Dialog exists.
5. **Tabs.** Roost's runtime graph groups are hand-built tabs. An organism
   with a tablist, tabs and panels, the selected tab owned by the server.
   APG: Tabs, with manual activation so a re-render does not fight the arrow
   keys; one Tab stop for the tablist, Left and Right move, Home and End.
   Do not confuse it with section navigation, which links pages with
   `aria-current` and stays a navigation component. Medium cost.
6. **Switch.** An on or off setting that acts at once, such as a feature
   toggle on a settings page. A native checkbox with `role="switch"`, as an
   atom with a `field` type. APG: Switch. Low cost after Checkbox.
7. **Radio group.** A choice of a few options in a form. A molecule of
   native radios in a fieldset with a legend, with errors bound like
   `field`. `theme_switch` already proves the visual language. APG: Radio
   Group (native). Low cost.
8. **Progress.** Bedrock's `progress_bar` shows the need: uploads, builds
   and provisioning. A native `<progress>` atom with a visible label and an
   indeterminate state. APG: Meter is the wrong pattern; native progress is
   the right one. Low cost.
9. **Spinner and button busy state.** Bedrock uses `phx-disable-with` 38
   times and the template 11 times. A busy state for `button` (an
   `aria-busy` state, a spinner icon that respects reduced motion, words
   that say what is happening) and a spinner atom for regions. Skeleton
   follows only if a consumer shows a measured need. Low cost.
10. **Collapsible (disclosure).** The template's `<details>` blocks. A
    disclosure button with `aria-expanded` and `aria-controls` whose open
    state lives in the LiveView, so a re-render never folds it shut. An
    accordion is a stack of these. APG: Disclosure, Accordion. Low cost.

Next after the ten: a `date` and `datetime-local` type for `field` (native
inputs, low cost, the template already uses them), Breadcrumb, and Combobox,
which the charter's domain-informed forms will need for choosing a related
record.

## Inventory

| shadcn/ui | Armature | Status | Notes |
| --- | --- | --- | --- |
| Accordion | — | Missing | Fits. A stack of disclosures (see Collapsible). Organism. APG: Accordion. |
| Alert | `notice` | Has | Static guidance, or a reported result in a status or alert region. |
| Alert Dialog | `confirm_dialog` | Has | APG Alert Dialog. |
| Aspect Ratio | — | Equivalent | CSS `aspect-ratio` on the consumer's media. No component needed. |
| Attachment | — | Missing | Part of shadcn's conversation set; not judged yet. Read its docs before judging. |
| Avatar | — | Missing | Weak fit. An image with initials as fallback, an atom. No consumer shows a need. |
| Badge | `status` | Has | armature-egui calls it `badge`. Whether to rename `status` is an open decision. |
| Breadcrumb | — | Missing | Fits. A navigation landmark with an ordered list of `link` atoms and `aria-current` on the last. Molecule. APG: Breadcrumb. |
| Bubble | — | Missing | Conversation set; not judged yet. |
| Button | `button` | Has | Primary and secondary, `tone="error"`. |
| Button Group | `toolbar` group, `cluster` | Equivalent | A toolbar group when the buttons are one widget; a cluster when they are separate. |
| Calendar | — | Missing | Poor fit. A grid date picker is a large widget that native date inputs already cover. |
| Card | `panel` | Has | Panel is the considered surface. |
| Carousel | — | Missing | No fit. Hides content and moves on its own; no operator task needs it. |
| Chart | — | Missing | No fit now. A chart is a business composition or a separate library; Armature's job is the frame around it. |
| Checkbox | `field` with `type="checkbox"` | Has | Native checkbox with label, hint and errors. |
| Code Block | — | Missing | Conversation set; not judged yet. |
| Collapsible | — | Missing | Fits. Top ten #10. |
| Combobox | — | Missing | Fits later. An input with a listbox popup for choosing from many options or related records. Molecule with a hook. APG: Combobox. High cost. |
| Command | — | Missing | Weak fit. A command palette is an application feature; it could compose Combobox later. |
| Context Menu | `action_menu` | Equivalent | A right-click menu hides actions from keyboard and touch users; the menu button shows them. |
| Data Table | `data_table`, `table_inspector` | Has | Sorting, selection, paging and the keyboard grid. |
| Date Picker | — | Equivalent | A native `date` input in `field` is the planned route (see "Next after the ten"). |
| Dialog | — | Missing | Fits. Top ten #3. |
| Direction | — | Equivalent | The stylesheet uses logical properties, so right-to-left follows the document's `dir`. |
| Drawer | — | Missing | Covered by Sheet (top ten #4); a bottom drawer is a mobile variant of the same modal. |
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
| Marker | — | Missing | Conversation set; not judged yet. |
| Menubar | — | Missing | No fit. A desktop-application menu bar; web operators use navigation and menu buttons. |
| Message | — | Missing | Conversation set; not judged yet. |
| Message Scroller | — | Missing | Conversation set; not judged yet. |
| Native Select | `select` | Has | |
| Navigation Menu | `side_nav`, `grouped_nav`, `top_bar` | Equivalent | Armature's navigation is a rail and a grouped picker, not a fly-out mega menu. |
| Pagination | `pagination` | Has | |
| Popover | — | Equivalent | The native popover API, which `action_menu` uses. A general popover waits for a need that is not a menu or a dialog. |
| Progress | — | Missing | Fits. Top ten #8. |
| Questionnaire | — | Missing | Conversation set; not judged yet. |
| Radio Group | `theme_switch` only | Missing | Fits. Top ten #7. `theme_switch` is one fixed radio group. |
| Resizable | `split` | Equivalent | `split` arranges panes without a drag handle. A resizer is a Window Splitter (APG) and waits for a need. |
| Scroll Area | — | Equivalent | Native scrolling with focusable scroll regions, as `data_table` does. Custom scrollbars hurt more than they help. |
| Select | `select` | Equivalent | The native select. A custom listbox select costs much and adds little. |
| Separator | toolbar and menu separators | Equivalent | Inside composites. A standalone divider is CSS on the consumer's layout. |
| Sheet | — | Missing | Fits. Top ten #4. |
| Sidebar | `app_shell`, `side_nav` | Has | |
| Skeleton | — | Missing | Weak fit for now. See top ten #9. |
| Slider | — | Missing | Weak fit. A native range input in `field` if a consumer needs one. APG: Slider. |
| Spinner | — | Missing | Fits. Top ten #9. |
| Switch | — | Missing | Fits. Top ten #6. |
| Table | `data_table` | Has | A table that only shows data is a plain table with a scroll region. |
| Tabs | — | Missing | Fits. Top ten #5. |
| Textarea | `textarea` | Has | |
| Toast | `notice` | Missing | Fits. Top ten #2. `notice` is the surface; the flash behaviour is missing. |
| Toggle | `icon_button` with `pressed` | Has | |
| Toggle Group | `toolbar`, `theme_switch` | Equivalent | Pressed buttons in a toolbar for many-of; a radio group for one-of. |
| Tooltip | — | Missing | Deliberately left out: the native `title` only, as the component guide explains. Revisit only with a WCAG 1.4.13 design. |
| Trace | — | Missing | Conversation set; not judged yet. |
| Typography | tokens, `eyebrow`, `page_heading` | Equivalent | The type scale is in the tokens; the base stylesheet styles prose. |
