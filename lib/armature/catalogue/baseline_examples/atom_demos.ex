defmodule Armature.Catalogue.BaselineExamples.AtomDemos do
  @moduledoc false
  # Atom demonstrations that introduce no state of their own.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.Layouts

  @impl true
  def examples do
    %{
      eyebrow: %{render: &eyebrow_demo/1},
      link: %{render: &link_demo/1},
      icon: %{
        description:
          "Every vendored glyph by name, and a consumer's own inline SVG, beside a named button.",
        render: &icon_demo/1
      },
      input: %{
        description:
          "Text, disabled, number, date and time inputs. Seats, Departure and Early start begin outside their bounds, so they are invalid with no error border. Return and Finish begin empty, so they are muted until a part has a value.",
        render: &input_demo/1
      },
      select: %{render: &select_demo/1},
      textarea: %{render: &textarea_demo/1},
      label: %{render: &label_demo/1},
      menu_item: %{render: &menu_item_demo/1},
      calendar_day: %{
        description:
          "A plain day, today, the selected day, a disabled day and a day of the next month, in one week's row.",
        render: &calendar_day_demo/1
      },
      tab: %{
        description: "A selected and an unselected tab; only the selected tab is a Tab stop.",
        render: &tab_demo/1
      },
      spinner: %{
        description: "A spinner with its name hidden, and one that shows it.",
        render: &spinner_demo/1
      },
      status: %{
        description: "Neutral, success, warning and error tones each express state in words.",
        render: &status_demo/1
      }
    }
  end

  defp eyebrow_demo(assigns) do
    ~H"""
    <Atoms.eyebrow>Library / Examples</Atoms.eyebrow>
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
end
