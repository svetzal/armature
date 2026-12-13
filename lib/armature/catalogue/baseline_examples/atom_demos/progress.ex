defmodule Armature.Catalogue.BaselineExamples.AtomDemos.Progress do
  @moduledoc false
  # Progress bars, with an import that advances a quarter at a time.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.Layouts

  @impl true
  def examples do
    %{
      progress: %{
        description:
          "Advance fills the import bar a quarter at a time; storage names its own value and the export does not know how far it has to go.",
        render: &progress_demo/1
      }
    }
  end

  @impl true
  def init, do: %{imported: 1}

  @impl true
  def events, do: ~w(example:import example:import-reset)

  @impl true
  def handle_event("example:import", _params, state),
    do: %{state | imported: min(state.imported + 1, 4)}

  def handle_event("example:import-reset", _params, state), do: %{state | imported: 0}

  def handle_event(_event, _params, state), do: state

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
end
