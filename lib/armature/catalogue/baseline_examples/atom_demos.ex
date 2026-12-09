defmodule Armature.Catalogue.BaselineExamples.AtomDemos do
  @moduledoc false
  # Atom demonstrations, with the state and events they introduce.
  use Phoenix.Component
  alias Armature.Components.Atoms
  alias Armature.Components.Layouts

  @doc false
  def example(:eyebrow), do: %{render: &eyebrow_demo/1}

  def example(:button),
    do: %{
      description:
        "Primary, secondary and disabled actions; activation updates a local count. Export records is busy until Finish export; while busy it stays a Tab stop and does nothing.",
      render: &button_demo/1
    }

  def example(:link), do: %{render: &link_demo/1}

  def example(:icon),
    do: %{
      description:
        "Every vendored glyph by name, and a consumer's own inline SVG, beside a named button.",
      render: &icon_demo/1
    }

  def example(:input),
    do: %{
      description:
        "Text, disabled, number, date and time inputs. Seats, Departure and Early start begin outside their bounds, so they are invalid with no error border. Return and Finish begin empty, so they are muted until a part has a value.",
      render: &input_demo/1
    }

  def example(:select), do: %{render: &select_demo/1}

  def example(:textarea), do: %{render: &textarea_demo/1}

  def example(:label), do: %{render: &label_demo/1}

  def example(:menu_item), do: %{render: &menu_item_demo/1}

  def example(:calendar_day),
    do: %{
      description:
        "A plain day, today, the selected day, a disabled day and a day of the next month, in one week's row.",
      render: &calendar_day_demo/1
    }

  def example(:tab),
    do: %{
      description: "A selected and an unselected tab; only the selected tab is a Tab stop.",
      render: &tab_demo/1
    }

  def example(:progress),
    do: %{
      description:
        "Advance fills the import bar a quarter at a time; storage names its own value and the export does not know how far it has to go.",
      render: &progress_demo/1
    }

  def example(:meter),
    do: %{
      description:
        "Storage free is good above 30 GB, fair from 10 to 30 and poor below 10; Use and Free move it between them, and its words say the same as its colour. Profile complete has no thresholds, so it is neutral. Response time is best low.",
      render: &meter_demo/1
    }

  def example(:disclosure),
    do: %{
      description:
        "Enter or Space shows and hides the content it controls; focus stays on the button.",
      render: &disclosure_demo/1
    }

  def example(:spinner),
    do: %{
      description: "A spinner with its name hidden, and one that shows it.",
      render: &spinner_demo/1
    }

  def example(:status),
    do: %{
      description: "Neutral, success, warning and error tones each express state in words.",
      render: &status_demo/1
    }

  def example(:timestamp),
    do: %{
      description:
        "One moment in each form, with a label, in the application's own words, recorded words that are not a moment, and missing. The relative timestamps count from 14:10:30 UTC and keep current in the browser; Observe again moves the first one's moment.",
      render: &timestamp_demo/1
    }

  def example(_id), do: nil

  @doc false
  def init do
    %{
      count: 0,
      menu_status: "No menu action yet.",
      imported: 1,
      exporting: false,
      exports: 0,
      export_starts: 0,
      disclosed: false,
      storage_free: 40,
      observed_at: ~U[2026-09-26 14:05:09Z]
    }
  end

  @doc false
  def handle_event("example:action", _params, state), do: %{state | count: state.count + 1}

  def handle_event("example:menu", %{"action" => action}, state)
      when action in ~w(Renamed Duplicated Archived),
      do: %{state | menu_status: "#{action} the example record."}

  def handle_event("example:import", _params, state),
    do: %{state | imported: min(state.imported + 1, 4)}

  def handle_event("example:import-reset", _params, state), do: %{state | imported: 0}

  def handle_event("example:storage-use", _params, state),
    do: %{state | storage_free: max(state.storage_free - 8, 0)}

  def handle_event("example:storage-free", _params, state),
    do: %{state | storage_free: min(state.storage_free + 8, 64)}

  def handle_event("example:export", _params, state),
    do: %{state | exporting: true, export_starts: state.export_starts + 1}

  def handle_event("example:export-finish", _params, state),
    do: %{state | exporting: false, exports: state.exports + 1}

  def handle_event("example:disclosure", _params, state),
    do: %{state | disclosed: !state.disclosed}

  def handle_event("example:observe", _params, state),
    do: %{state | observed_at: ~U[2026-09-26 14:10:00Z]}

  def handle_event(_event, _params, state), do: state

  defp eyebrow_demo(assigns) do
    ~H"""
    <Atoms.eyebrow>Library / Examples</Atoms.eyebrow>
    """
  end

  attr(:state, :map, required: true)

  defp button_demo(assigns) do
    ~H"""
    <Layouts.cluster>
      <Atoms.button id="example-action" phx-click="example:action">Activate</Atoms.button>
      <Atoms.button variant="secondary" phx-click="example:action">Secondary action</Atoms.button>
      <Atoms.button disabled>Unavailable</Atoms.button>
      <Atoms.button variant="secondary" disabled>Unavailable secondary</Atoms.button>
    </Layouts.cluster>
    <p role="status">Activated {@state.count} times.</p>
    <Layouts.cluster>
      <Atoms.button id="example-export" phx-click="example:export" busy={@state.exporting}>
        Export records
      </Atoms.button>
      <Atoms.button
        id="example-export-secondary"
        variant="secondary"
        busy={@state.exporting}
      >
        Export as CSV
      </Atoms.button>
      <Atoms.button
        id="example-export-finish"
        variant="secondary"
        phx-click="example:export-finish"
        disabled={!@state.exporting}
      >
        Finish export
      </Atoms.button>
    </Layouts.cluster>
    <p id="example-export-status" role="status">
      {if @state.exporting,
        do: "Exporting… Exports started: #{@state.export_starts}.",
        else: "Exports finished: #{@state.exports}."}
    </p>
    """
  end

  defp link_demo(assigns) do
    ~H"""
    <Atoms.link href="#catalogue-usage">Read usage notes</Atoms.link>
    """
  end

  attr(:state, :map, required: true)

  defp icon_demo(assigns) do
    ~H"""
    <Layouts.cluster>
      <Atoms.button phx-click="example:action"><Atoms.icon name="plus" /> Add example</Atoms.button>
      <Atoms.button variant="secondary" phx-click="example:action">
        <Atoms.icon>
          <svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 3 21 12 12 21 3 12Z" /></svg>
        </Atoms.icon>
        Consumer glyph
      </Atoms.button>
    </Layouts.cluster>
    <p role="status">Added {@state.count} examples.</p>
    <h3>Vendored glyphs</h3>
    <ul id="example-icon-gallery" class={["armature-catalogue-icons"]}>
      <li :for={name <- Armature.Icons.names()}>
        <Atoms.icon name={name} /><code>{name}</code>
      </li>
    </ul>
    """
  end

  defp input_demo(assigns) do
    ~H"""
    <Layouts.grid>
      <div class={["armature-field"]}>
        <Atoms.label for="example-input">Example name</Atoms.label>
        <Atoms.input id="example-input" value="Sample" />
      </div>
      <div class={["armature-field"]}>
        <Atoms.label for="example-input-disabled">Disabled name</Atoms.label>
        <Atoms.input id="example-input-disabled" value="Sample" disabled />
      </div>
      <div class={["armature-field"]}>
        <Atoms.label for="example-input-guests">Guests, 1 to 10 in threes</Atoms.label>
        <Atoms.input id="example-input-guests" type="number" value="4" min="1" max="10" step="3" />
      </div>
      <div class={["armature-field"]}>
        <Atoms.label for="example-input-seats">Seats, 1 to 10 in threes</Atoms.label>
        <Atoms.input id="example-input-seats" type="number" value="12" min="1" max="10" step="3" />
      </div>
      <div class={["armature-field"]}>
        <Atoms.label for="example-input-arrival">Arrival, 2027 to 2029</Atoms.label>
        <Atoms.input
          id="example-input-arrival"
          type="date"
          value="2028-03-15"
          min="2027-01-01"
          max="2029-12-31"
        />
      </div>
      <div class={["armature-field"]}>
        <Atoms.label for="example-input-departure">Departure, 2027 to 2029</Atoms.label>
        <Atoms.input
          id="example-input-departure"
          type="date"
          value="2026-12-31"
          min="2027-01-01"
          max="2029-12-31"
        />
      </div>
      <div class={["armature-field"]}>
        <Atoms.label for="example-input-start">Start, 09:00 to 17:00</Atoms.label>
        <Atoms.input id="example-input-start" type="time" value="10:30" min="09:00" max="17:00" />
      </div>
      <div class={["armature-field"]}>
        <Atoms.label for="example-input-early">Early start, 09:00 to 17:00</Atoms.label>
        <Atoms.input id="example-input-early" type="time" value="08:30" min="09:00" max="17:00" />
      </div>
      <div class={["armature-field"]}>
        <Atoms.label for="example-input-return">Return, 2027 to 2029</Atoms.label>
        <Atoms.input id="example-input-return" type="date" min="2027-01-01" max="2029-12-31" />
      </div>
      <div class={["armature-field"]}>
        <Atoms.label for="example-input-finish">Finish, 09:00 to 17:00</Atoms.label>
        <Atoms.input id="example-input-finish" type="time" min="09:00" max="17:00" />
      </div>
      <div class={["armature-field"]}>
        <Atoms.label for="example-input-meeting">Meeting, 2027 to 2029</Atoms.label>
        <Atoms.input
          id="example-input-meeting"
          type="datetime-local"
          value="2028-03-15T10:30"
          min="2027-01-01T00:00"
          max="2029-12-31T23:59"
        />
      </div>
      <div class={["armature-field"]}>
        <Atoms.label for="example-input-follow-up">Follow-up, 2027 to 2029</Atoms.label>
        <Atoms.input
          id="example-input-follow-up"
          type="datetime-local"
          min="2027-01-01T00:00"
          max="2029-12-31T23:59"
        />
      </div>
    </Layouts.grid>
    """
  end

  defp select_demo(assigns) do
    ~H"""
    <Atoms.label for="example-select">Size</Atoms.label>
    <Atoms.select
      id="example-select"
      options={[{"Small", "s"}, {"Large", "l"}]}
      prompt="Choose a size"
    />
    """
  end

  defp textarea_demo(assigns) do
    ~H"""
    <Atoms.label for="example-textarea">Notes</Atoms.label>
    <Atoms.textarea id="example-textarea" value="Synthetic notes" />
    <Atoms.label for="example-textarea-empty">Further notes</Atoms.label>
    <Atoms.textarea id="example-textarea-empty" placeholder="Add a note" />
    """
  end

  defp label_demo(assigns) do
    ~H"""
    <Atoms.label for="example-labelled">Example name</Atoms.label>
    <Atoms.input id="example-labelled" value="Sample" />
    <Atoms.label for="example-labelled-hidden" visually_hidden>Search examples</Atoms.label>
    <Atoms.input id="example-labelled-hidden" type="search" placeholder="Label hidden visually" />
    """
  end

  attr(:state, :map, required: true)

  defp menu_item_demo(assigns) do
    ~H"""
    <div role="menu" aria-label="Example actions" class={["armature-menu-group"]}>
      <Atoms.menu_item id="example-menu-item" phx-click="example:menu" phx-value-action="Renamed">
        Rename
      </Atoms.menu_item>
      <Atoms.menu_item id="example-menu-item-disabled" disabled>Download</Atoms.menu_item>
      <Atoms.menu_item
        id="example-menu-item-error"
        tone="error"
        phx-click="example:menu"
        phx-value-action="Archived"
      >
        Archive
      </Atoms.menu_item>
    </div>
    <p role="status">{@state.menu_status}</p>
    """
  end

  defp calendar_day_demo(assigns) do
    ~H"""
    <table role="grid" aria-label="Example days" class={["armature-calendar-grid"]}>
      <tbody>
        <tr>
          <Atoms.calendar_day date={~D[2027-03-29]} tab_stop />
          <Atoms.calendar_day date={~D[2027-03-30]} today />
          <Atoms.calendar_day date={~D[2027-03-31]} selected />
          <Atoms.calendar_day date={~D[2027-04-01]} outside />
        </tr>
      </tbody>
    </table>
    <table role="grid" aria-label="Example disabled day" class={["armature-calendar-grid"]}>
      <tbody>
        <tr>
          <Atoms.calendar_day date={~D[2027-03-28]} disabled tab_stop />
        </tr>
      </tbody>
    </table>
    """
  end

  defp tab_demo(assigns) do
    ~H"""
    <div role="tablist" aria-label="Example tabs" class={["armature-tablist"]}>
      <Atoms.tab id="example-tab-first" selected controls="example-tab-first-panel">
        First
      </Atoms.tab>
      <Atoms.tab id="example-tab-second" controls="example-tab-second-panel">Second</Atoms.tab>
    </div>
    <div
      id="example-tab-first-panel"
      class={["armature-tabpanel"]}
      role="tabpanel"
      aria-labelledby="example-tab-first"
      tabindex="0"
    >
      <p>The first tab's panel.</p>
    </div>
    <div
      id="example-tab-second-panel"
      class={["armature-tabpanel"]}
      role="tabpanel"
      aria-labelledby="example-tab-second"
      tabindex="0"
      hidden
    >
    </div>
    """
  end

  attr(:state, :map, required: true)

  defp progress_demo(assigns) do
    ~H"""
    <Layouts.stack>
      <Atoms.progress id="example-import" label="Import" value={@state.imported} max={4} />
      <Layouts.cluster>
        <Atoms.button
          id="example-import-advance"
          phx-click="example:import"
          disabled={@state.imported == 4}
        >
          Advance
        </Atoms.button>
        <Atoms.button
          id="example-import-reset"
          variant="secondary"
          phx-click="example:import-reset"
        >
          Reset
        </Atoms.button>
      </Layouts.cluster>
      <Atoms.progress
        id="example-storage"
        label="Storage"
        value={3.2}
        max={8}
        value_label="3.2 of 8 GB"
      />
      <Atoms.progress id="example-export" label="Preparing export" />
    </Layouts.stack>
    """
  end

  attr(:state, :map, required: true)

  defp meter_demo(assigns) do
    ~H"""
    <Layouts.stack>
      <Atoms.meter
        id="example-storage-free"
        label="Storage free"
        value={@state.storage_free}
        max={64}
        low={10}
        high={30}
        optimum={64}
        value_label={storage_words(@state.storage_free)}
      />
      <Layouts.cluster>
        <Atoms.button id="example-storage-use" variant="secondary" phx-click="example:storage-use">
          Use 8 GB
        </Atoms.button>
        <Atoms.button
          id="example-storage-free-up"
          variant="secondary"
          phx-click="example:storage-free"
        >
          Free 8 GB
        </Atoms.button>
      </Layouts.cluster>
      <Atoms.meter id="example-profile" label="Profile complete" value={72} />
      <Atoms.meter
        id="example-response"
        label="Response time"
        value={180}
        max={1000}
        low={200}
        high={500}
        optimum={0}
        value_label="180 ms, fast"
      />
    </Layouts.stack>
    """
  end

  defp storage_words(free) when free < 10, do: "#{free} GB free, low"
  defp storage_words(free) when free <= 30, do: "#{free} GB free, getting low"
  defp storage_words(free), do: "#{free} GB free, plenty"

  attr(:state, :map, required: true)

  defp disclosure_demo(assigns) do
    ~H"""
    <Atoms.disclosure
      id="example-disclosure"
      expanded={@state.disclosed}
      controls="example-disclosure-content"
      phx-click="example:disclosure"
    >
      More options
    </Atoms.disclosure>
    <p :if={@state.disclosed} id="example-disclosure-content">
      Options appear here while the button is expanded.
    </p>
    """
  end

  defp spinner_demo(assigns) do
    ~H"""
    <Layouts.stack>
      <Atoms.spinner id="example-spinner" />
      <Atoms.spinner id="example-spinner-shown" label="Loading records" show_label />
    </Layouts.stack>
    """
  end

  defp status_demo(assigns) do
    ~H"""
    <Layouts.cluster>
      <Atoms.status
        :for={tone <- ~w(neutral success warning error)}
        tone={tone}
        label={String.capitalize(tone)}
      />
    </Layouts.cluster>
    """
  end

  # The catalogue never reads the clock: the relative timestamps count from
  # a fixed now, and the browser tests set the page's clock to match it.
  @timestamp_now ~U[2026-09-26 14:10:30Z]

  defp timestamp_demo(assigns) do
    assigns = assign(assigns, :now, @timestamp_now)

    ~H"""
    <Layouts.stack>
      <div>
        Date:
        <Atoms.timestamp id="example-timestamp-date" at={~U[2026-09-26 14:05:09Z]} format="date" />
      </div>
      <div>
        Date and time:
        <Atoms.timestamp id="example-timestamp-datetime" at={~U[2026-09-26 14:05:09Z]} />
      </div>
      <div>
        Precise:
        <Atoms.timestamp
          id="example-timestamp-precise"
          at={~U[2026-09-26 14:05:09Z]}
          format="precise"
        />
      </div>
      <div>
        <Atoms.timestamp
          id="example-timestamp-observed"
          at="2026-09-26T10:05:09-04:00"
          label="Observed"
        />
      </div>
      <div>
        Own words:
        <Atoms.timestamp id="example-timestamp-own" at={~U[2026-09-26 14:05:09Z]}>
          Sep 26, 14:05 UTC
        </Atoms.timestamp>
      </div>
      <div>
        Recorded: <Atoms.timestamp at="at boot, before the clock was set" label="Observed" />
      </div>
      <div>
        Published: <Atoms.timestamp at={nil} missing_text="Never published" />
      </div>
      <div>
        Last seen:
        <Atoms.timestamp id="example-timestamp-relative" at={@state.observed_at} relative now={@now} />
      </div>
      <div>
        Next check:
        <Atoms.timestamp
          id="example-timestamp-future"
          at={~U[2026-09-26 16:40:30Z]}
          relative
          now={@now}
          format="date"
        />
      </div>
      <div>
        Saved:
        <Atoms.timestamp id="example-timestamp-now" at={~U[2026-09-26 14:10:00Z]} relative now={@now} />
      </div>
      <Layouts.cluster>
        <Atoms.button id="example-timestamp-observe" variant="secondary" phx-click="example:observe">
          Observe again
        </Atoms.button>
      </Layouts.cluster>
    </Layouts.stack>
    """
  end
end
