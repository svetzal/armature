defmodule Armature.Catalogue.BaselineExamples.AtomDemos.Button do
  @moduledoc false
  # Buttons, with an export that is busy until it is finished.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.Layouts

  @impl true
  def examples do
    %{
      button: %{
        description:
          "Primary, secondary and disabled actions; activation updates a local count. Export records is busy until Finish export; while busy it stays a Tab stop and does nothing.",
        render: &button_demo/1
      }
    }
  end

  @impl true
  def init do
    %{
      exporting: false,
      exports: 0,
      export_starts: 0
    }
  end

  @impl true
  def events, do: ~w(example:export example:export-finish)

  @impl true
  def handle_event("example:export", _params, state),
    do: %{state | exporting: true, export_starts: state.export_starts + 1}

  def handle_event("example:export-finish", _params, state),
    do: %{state | exporting: false, exports: state.exports + 1}

  def handle_event(_event, _params, state), do: state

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
end
