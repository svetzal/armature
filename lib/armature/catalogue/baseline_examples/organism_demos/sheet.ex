defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.Sheet do
  @moduledoc false
  # A non-modal sheet for each tree and a modal sheet of filters.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.Molecules
  alias Armature.Components.Organisms
  alias Phoenix.LiveView.JS

  @impl true
  def examples do
    %{
      sheet: %{
        description:
          "Each tree opens a non-modal sheet beside the list, which stays usable; Filters opens a modal sheet.",
        render: &sheet_demo/1
      }
    }
  end

  @impl true
  def init do
    %{
      sheet_tree: nil,
      filters_open: false
    }
  end

  @impl true
  def events, do: ~w(example:sheet-open example:sheet-close example:filters)

  @impl true
  def handle_event("example:sheet-open", %{"tree" => tree}, state),
    do: if(tree in ~w(Alder Birch Cedar), do: %{state | sheet_tree: tree}, else: state)

  def handle_event("example:sheet-close", _params, state), do: %{state | sheet_tree: nil}

  def handle_event("example:filters", %{"open" => open}, state),
    do: %{state | filters_open: open == "true"}

  def handle_event(_event, _params, state), do: state

  attr(:state, :map, required: true)

  defp sheet_demo(assigns) do
    ~H"""
    <ul id="example-sheet-trees">
      <li :for={tree <- ~w(Alder Birch Cedar)}>
        <Atoms.button
          id={"example-sheet-#{String.downcase(tree)}"}
          variant="secondary"
          phx-click="example:sheet-open"
          phx-value-tree={tree}
        >
          {tree}
        </Atoms.button>
      </li>
    </ul>
    <Atoms.button id="example-sheet-filters" phx-click="example:filters" phx-value-open="true">
      Filters
    </Atoms.button>
    <Organisms.sheet
      id="example-tree-sheet"
      modal={false}
      open={@state.sheet_tree != nil}
      title={@state.sheet_tree || "Tree"}
      on_close="example:sheet-close"
    >
      <p>{@state.sheet_tree} is one of three example trees.</p>
      <p><Atoms.link href="#catalogue-usage">Read about {@state.sheet_tree}</Atoms.link></p>
    </Organisms.sheet>
    <Organisms.sheet
      id="example-filters"
      open={@state.filters_open}
      title="Filters"
      on_close={JS.push("example:filters", value: %{open: "false"})}
    >
      <Molecules.field id="example-filters-evergreen" type="checkbox" label="Evergreen only" />
      <:actions>
        <Atoms.button phx-click="example:filters" phx-value-open="false">Apply</Atoms.button>
      </:actions>
    </Organisms.sheet>
    """
  end
end
