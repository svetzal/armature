defmodule Armature.Catalogue.BaselineExamples.AtomDemos.Meter do
  @moduledoc false
  # Meters, with storage that is used and freed 8 GB at a time.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.Layouts

  @impl true
  def examples do
    %{
      meter: %{
        description:
          "Storage free is good above 30 GB, fair from 10 to 30 and poor below 10; Use and Free move it between them, and its words say the same as its colour. Profile complete has no thresholds, so it is neutral. Response time is best low.",
        render: &meter_demo/1
      }
    }
  end

  @impl true
  def init, do: %{storage_free: 40}

  @impl true
  def events, do: ~w(example:storage-use example:storage-free)

  @impl true
  def handle_event("example:storage-use", _params, state),
    do: %{state | storage_free: max(state.storage_free - 8, 0)}

  def handle_event("example:storage-free", _params, state),
    do: %{state | storage_free: min(state.storage_free + 8, 64)}

  def handle_event(_event, _params, state), do: state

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
end
