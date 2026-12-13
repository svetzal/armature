# Compositions

Each example is a whole page body for an equipment library. Take the
arrangement, not the words. `{@shell}` stands for your application's own
`app_shell` attributes: `id`, `title`, `items` and `context`.

The `app-` classes are application layouts, written with Armature tokens. Put
them in your stylesheet once and reuse them; register them if you make them
components.

```css
/* A third beside two thirds. The narrow side can be first or last. Three real
   columns, so a row of thirds below lines up with it. */
.app-workspace {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  align-items: start;
  gap: var(--armature-space-6);
}

.app-workspace > :last-child,
.app-workspace[data-aside="end"] > :first-child {
  grid-column: span 2;
}

.app-workspace[data-aside="end"] > :last-child {
  grid-column: auto;
}

@container armature-shell (width < 1000px) {
  .app-workspace {
    grid-template-columns: minmax(0, 1fr);
  }

  .app-workspace > :is(:first-child, :last-child),
  .app-workspace[data-aside="end"] > :is(:first-child, :last-child) {
    grid-column: auto;
  }
}

/* A table draws its rules a little inside its own box, to leave room for focus.
   Directly on a page, this brings the rules out to the heading's left edge. */
.app-table {
  margin-inline: calc(-1 * (var(--armature-focus-width) + var(--armature-focus-offset)));
}

/* A table stops growing at about a dozen controls high, then scrolls inside
   itself. When the page shows a short, known number of rows, show them all. */
.app-table[data-rows="all"] > .armature-table-scroll {
  max-height: none;
}

/* Inside a panel, this brings the cell text to the panel heading's edge. */
.armature-panel > .app-table {
  margin-inline: calc(-1 * var(--armature-space-panel-content));
}

/* Items separated by space and a hairline, not by boxes. */
.app-rows {
  margin: var(--armature-space-zero);
  padding: var(--armature-space-zero);
  list-style: none;
}

.app-rows > li {
  display: grid;
  gap: var(--armature-space-1);
  padding-block: var(--armature-space-4);
  border-top: var(--armature-border-width) solid var(--armature-line);
}

.app-rows > li:first-child {
  padding-top: var(--armature-space-zero);
  border-top: none;
}

.app-rows > li:last-child {
  padding-bottom: var(--armature-space-zero);
}

.app-rows p,
.app-prose {
  max-width: 68ch;
  margin: var(--armature-space-zero);
}

.app-rows .armature-cluster {
  margin-top: var(--armature-space-2);
}

.app-meta {
  color: var(--armature-muted);
  font-size: var(--armature-text-small);
}

/* Label, value and action on one line, at a width the eye can cross. */
.app-settings {
  max-width: 46rem;
  margin: var(--armature-space-zero) var(--armature-space-zero) var(--armature-space-8);
}

.app-settings > h2 {
  margin: var(--armature-space-zero);
  padding-bottom: var(--armature-space-2);
  border-bottom: var(--armature-border-width) solid var(--armature-control-border);
  font-size: var(--armature-text-heading);
  font-weight: var(--armature-weight-emphasis);
}

.app-settings dl {
  margin: var(--armature-space-zero);
}

.app-settings dl > div {
  display: grid;
  grid-template-columns: 10rem minmax(0, 1fr) auto;
  align-items: baseline;
  gap: var(--armature-space-4);
  padding-block: var(--armature-space-3);
  border-bottom: var(--armature-border-width) solid var(--armature-line);
}

.app-settings dt {
  color: var(--armature-muted);
}

.app-settings dd {
  margin: var(--armature-space-zero);
  overflow-wrap: anywhere;
}

@container armature-shell (width < 520px) {
  .app-settings dl > div {
    grid-template-columns: minmax(0, 1fr) auto;
    gap: var(--armature-space-1) var(--armature-space-4);
  }

  .app-settings dt {
    grid-column: 1 / -1;
  }
}
```

## Work queue

The person came to deal with what is waiting. That column is narrow, first, and
empties as they work. The history is wide and quiet. Only the waiting items
carry a tone and an action, so they stand out without being large.

```heex
<.app_shell {@shell} heading="Requests" heading_id="requests-heading">
  <div class="app-workspace">
    <.panel id="waiting" heading="Needs a reply">
      <:actions><.status label="2 waiting" tone="warning" /></:actions>
      <ul class="app-rows">
        <li>
          <strong>Dana Kowalski</strong>
          <p>The projector shut down during a class this morning.</p>
          <span class="app-meta">Overdue by 1 day · Projector 4</span>
          <.cluster>
            <.button variant="secondary" phx-click="reply" phx-value-id="7">Reply</.button>
            <.link navigate="/requests/7">View request</.link>
          </.cluster>
        </li>
        <li>
          <strong>Alex Chen</strong>
          <p>Can I keep the field recorder until Friday?</p>
          <span class="app-meta">Waiting 3 hours · Field recorder</span>
          <.cluster>
            <.button variant="secondary" phx-click="reply" phx-value-id="9">Reply</.button>
            <.link navigate="/requests/9">View request</.link>
          </.cluster>
        </li>
      </ul>
    </.panel>

    <.panel id="earlier" heading="Earlier requests">
      <div class="app-table" data-rows="all">
        <.data_table
          id="history"
          caption="Earlier requests"
          caption_hidden
          rows={@requests}
          striped={false}
        >
          <:col :let={request} label="From">
            <.link navigate={"/requests/#{request.id}"}>{request.from}</.link>
            <small>{request.item}</small>
          </:col>
          <:col :let={request} label="Asked for">{request.summary}</:col>
          <:col :let={request} label="Outcome">{request.outcome}</:col>
          <:col :let={request} label="Closed">{request.closed}</:col>
        </.data_table>
      </div>
    </.panel>
  </div>
</.app_shell>
```

When nothing waits, the column keeps its heading and shows one muted line. Do not
fill it with an illustration.

## Directory

One region, so no panel. The page's one primary action sits level with the
heading. Search and the count come directly above the rows. The name is the link;
rare actions go in a menu, so the rows stay calm.

Order the columns by what people decide on. A phone shows the first two or three
before the table scrolls, so the late loan must not be the fifth.

```heex
<.app_shell {@shell} heading="Equipment" heading_id="equipment-heading">
  <:heading_actions>
    <.button phx-click="new">Add equipment</.button>
  </:heading_actions>

  <.table_toolbar
    id="equipment-toolbar"
    search_label="Search equipment"
    search_placeholder="Search by name or shelf"
    search_event="search"
    query=""
    total={length(@equipment)}
    count_label={&"#{&1} items"}
  />
  <div class="app-table">
    <.data_table
      id="equipment"
      caption="Equipment"
      caption_hidden
      rows={@equipment}
      striped={false}
      sort_event="sort"
      sort_by="name"
      sort_direction="asc"
    >
      <:col :let={item} label="Name" sort_key="name">
        <.link navigate={"/equipment/#{item.id}"}>{item.name}</.link>
      </:col>
      <:col :let={item} label="Due">
        <%= if item.late do %>
          <.status label={"Late, #{item.due}"} tone="error" />
        <% else %>
          {item.due}
        <% end %>
      </:col>
      <:col :let={item} label="With">
        <%= if item.with do %>
          {item.with}
        <% else %>
          <span class="app-meta">On the shelf</span>
        <% end %>
      </:col>
      <:col :let={item} label="Shelf" sort_key="shelf">{item.shelf}</:col>
      <:col :let={item} label="Loans" sort_key="loans" numeric>{item.loans}</:col>
      <:col :let={item} label="Actions">
        <.action_menu id={"equipment-#{item.id}-actions"} label={"Actions for #{item.name}"}>
          <:item event="print_label" value={%{id: item.id}}>Print label</:item>
          <:item event="retire" value={%{id: item.id}} tone="error">Retire</:item>
        </.action_menu>
      </:col>
    </.data_table>
  </div>
</.app_shell>
```

To read one record while comparing others, use `table_inspector` in place of the
toolbar and table. Give its inspector `facts` and one action, separated by
hairlines, never panels.

## Record page

The eyebrow says what kind of thing this is and the heading names it. The narrow
side answers "what is it and how does it stand". The wide side holds what the
person reads or works through. One primary action, in the heading.

```heex
<.app_shell
  {@shell}
  eyebrow="Projector"
  heading="Projector 4"
  heading_id="record-heading"
>
  <:heading_actions>
    <.cluster>
      <.link navigate="/equipment">All equipment</.link>
      <.button phx-click="mark_returned">Mark returned</.button>
    </.cluster>
  </:heading_actions>

  <div class="app-workspace">
    <.panel id="loan" heading="On loan">
      <:actions><.status label="1 day late" tone="error" /></:actions>
      <.facts>
        <:fact label="With">Dana Kowalski</:fact>
        <:fact label="Due">Thursday, December 10</:fact>
        <:fact label="Shelf">B2</:fact>
        <:fact label="Condition">Lamp replaced in October</:fact>
      </.facts>
    </.panel>

    <.panel id="history" heading="History">
      <ul class="app-rows">
        <li>
          <strong>Shut down during a class</strong>
          <p>Dana reported that it turned off after twenty minutes and felt hot.</p>
          <span class="app-meta">Today, 09:40</span>
        </li>
        <li>
          <strong>Lent to Dana Kowalski</strong>
          <p>For the evening course, with the long cable.</p>
          <span class="app-meta">December 3, 16:05</span>
        </li>
        <li>
          <strong>Lamp replaced</strong>
          <span class="app-meta">October 21, 11:30</span>
        </li>
      </ul>
    </.panel>
  </div>
</.app_shell>
```

## Settings rows

Settings are read far more than they are changed, so show values, not a wall of
open inputs. Each action names what it changes and opens the edit in place or in a
`dialog`. The hairlines carry the eye from label to action.

```heex
<.app_shell {@shell} heading="Library settings" heading_id="settings-heading">
  <section class="app-settings" aria-labelledby="loans-heading">
    <h2 id="loans-heading">Loans</h2>
    <dl>
      <div>
        <dt>Loan period</dt>
        <dd><strong>7 days</strong></dd>
        <dd><.link patch="/settings/period">Change period</.link></dd>
      </div>
      <div>
        <dt>Reminder</dt>
        <dd><strong>The day before</strong></dd>
        <dd><.link patch="/settings/reminder">Change reminder</.link></dd>
      </div>
    </dl>
  </section>
  <section class="app-settings" aria-labelledby="contact-heading">
    <h2 id="contact-heading">Contact</h2>
    <dl>
      <div>
        <dt>Replies go to</dt>
        <dd><strong>desk@example.com</strong></dd>
        <dd><.link patch="/settings/email">Change address</.link></dd>
      </div>
      <div>
        <dt>Phone</dt>
        <dd><span class="app-meta">Not set</span></dd>
        <dd><.link patch="/settings/phone">Add phone</.link></dd>
      </div>
    </dl>
  </section>
</.app_shell>
```

## A weak screen and its repair

This is the record page again, as it often arrives. Every component is used
correctly.

```heex
<.app_shell {@shell} heading="Equipment details" heading_id="weak-heading">
  <.stack>
    <p>This page shows the details of the selected piece of equipment.</p>
    <.grid>
      <.panel id="weak-name" heading="Name"><p>Projector 4</p></.panel>
      <.panel id="weak-state" heading="State">
        <.status label="On loan" tone="success" />
      </.panel>
      <.panel id="weak-due" heading="Due">
        <.status label="December 10" tone="warning" />
      </.panel>
      <.panel id="weak-shelf" heading="Shelf"><.status label="B2" /></.panel>
    </.grid>
    <.panel id="weak-loan" heading="Loan information">
      <.panel id="weak-borrower" heading="Borrower">
        <.facts><:fact label="Name">Dana Kowalski</:fact></.facts>
      </.panel>
    </.panel>
    <.panel id="weak-actions" heading="Actions">
      <.cluster>
        <.button>Mark returned</.button>
        <.button>Edit</.button>
        <.button>Print label</.button>
        <.button tone="error">Retire</.button>
      </.cluster>
    </.panel>
  </.stack>
</.app_shell>
```

What went wrong, and what the record page above does instead:

| Symptom | Cause | Repair |
| --- | --- | --- |
| Nothing stands out | Seven boxes of equal weight | One summary panel beside one history panel |
| The loan is late, and nothing says so | Tone spent on ordinary values | Plain facts, and one error status for the late loan |
| The heading could belong to any record | It names the page's type | The eyebrow carries the type and the heading the name |
| Four buttons compete | All primary, in a box of their own | One primary in the heading; rare ones in an `action_menu` |
| Lines inside lines | A panel in a panel | `facts` in one panel |
| A sentence that says nothing | Filler under the heading | Removed |
