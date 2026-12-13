defmodule Armature.Catalogue.BaselineExamples.AtomDemos.Timestamp do
  @moduledoc false
  # Timestamps in each form, with one observed again.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.Layouts

  # The catalogue never reads the clock: the relative timestamps count from
  # a fixed now, and the browser tests set the page's clock to match it.
  @timestamp_now ~U[2026-09-26 14:10:30Z]

  @impl true
  def examples do
    %{
      timestamp: %{
        description:
          "One moment in each form, with a label, in the application's own words, recorded words that are not a moment, and missing. The relative timestamps count from 14:10:30 UTC and keep current in the browser; Observe again moves the first one's moment.",
        render: &timestamp_demo/1
      }
    }
  end

  @impl true
  def init, do: %{observed_at: ~U[2026-09-26 14:05:09Z]}

  @impl true
  def events, do: ~w(example:observe)

  @impl true
  def handle_event("example:observe", _params, state),
    do: %{state | observed_at: ~U[2026-09-26 14:10:00Z]}

  def handle_event(_event, _params, state), do: state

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
