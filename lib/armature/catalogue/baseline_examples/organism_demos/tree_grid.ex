defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.TreeGrid do
  @moduledoc false
  # The project files as a tree grid, sorted by name or size.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Catalogue.BaselineExamples.FileTree
  alias Armature.Catalogue.BaselineExamples.SortOrder
  alias Armature.Components.Atoms
  alias Armature.Components.Layouts
  alias Armature.Components.Organisms

  @file_sizes %{
    "install" => 4_200,
    "usage" => 9_800,
    "readme" => 2_100,
    "armature" => 1_400,
    "atoms" => 18_600,
    "molecules" => 31_200,
    "2025" => 6_300,
    "2026" => 5_100,
    "mix" => 1_900
  }

  @impl true
  def examples do
    %{
      tree_grid: %{
        description:
          "Rows and cells both take focus. On a row, Down and Up move, Right expands and then enters the first cell, and Left collapses or goes to the parent row. In a cell, the arrows move cell by cell and Left from the first cell returns to the row. Enter or Space selects the row; selection never follows focus. Archive loads its children when you press Finish loading; Scratch is empty.",
        render: &tree_grid_demo/1
      }
    }
  end

  @impl true
  def init do
    %{
      grid_expanded: ["docs"],
      grid_selected: nil,
      grid_archive_loaded: false,
      grid_sort_by: "name",
      grid_sort_direction: "asc"
    }
  end

  @impl true
  def events, do: ~w(example:grid-expand example:grid-select example:grid-load example:grid-sort)

  @impl true
  def handle_event("example:grid-expand", %{"keys" => keys, "expanded" => expanded}, state),
    do: %{state | grid_expanded: FileTree.toggle_keys(state.grid_expanded, keys, expanded)}

  def handle_event("example:grid-select", %{"keys" => [key]}, state),
    do: %{state | grid_selected: key}

  def handle_event("example:grid-load", _params, state),
    do: %{state | grid_archive_loaded: true}

  def handle_event("example:grid-sort", %{"key" => key}, state) do
    direction =
      SortOrder.next_direction(state.grid_sort_by, state.grid_sort_direction, key)

    %{state | grid_sort_by: key, grid_sort_direction: direction}
  end

  def handle_event(_event, _params, state), do: state

  defp grid_nodes(state) do
    state.grid_archive_loaded
    |> FileTree.file_nodes()
    |> sort_nodes(state.grid_sort_by, state.grid_sort_direction)
  end

  # Sorts the rows within each parent; children stay under their parent.
  defp sort_nodes(nodes, by, direction) do
    nodes
    |> Enum.map(fn node ->
      case Map.get(node, :children) do
        children when is_list(children) -> %{node | children: sort_nodes(children, by, direction)}
        _ -> node
      end
    end)
    |> Enum.sort_by(&sort_value(&1, by), direction_sorter(direction))
  end

  defp sort_value(node, "size"), do: node_size(node)
  defp sort_value(node, _name), do: node.label

  defp direction_sorter("asc"), do: :asc
  defp direction_sorter("desc"), do: :desc

  # A folder's size is the size of what it holds that has loaded.
  defp node_size(%{children: children}) when is_list(children),
    do: children |> Enum.map(&node_size/1) |> Enum.sum()

  defp node_size(%{key: key}), do: Map.get(@file_sizes, key, 0)

  defp file_kind(%{children: _children}), do: "Folder"
  defp file_kind(_node), do: "File"

  defp tree_grid_demo(assigns) do
    nodes = grid_nodes(assigns.state)

    assigns =
      assign(assigns,
        nodes: nodes,
        file: FileTree.labels(nodes, List.wrap(assigns.state.grid_selected))
      )

    ~H"""
    <Layouts.stack>
      <Organisms.tree_grid
        id="example-grid"
        caption="Project files"
        nodes={@nodes}
        expanded={@state.grid_expanded}
        selected={@state.grid_selected}
        expand_event="example:grid-expand"
        select_event="example:grid-select"
        sort_event="example:grid-sort"
        sort_by={@state.grid_sort_by}
        sort_direction={@state.grid_sort_direction}
      >
        <:col :let={node} label="Name" sort_key="name">{node.label}</:col>
        <:col :let={node} label="Kind">{file_kind(node)}</:col>
        <:col :let={node} label="Size" numeric sort_key="size">
          {node_size(node)} B
        </:col>
      </Organisms.tree_grid>
      <Layouts.cluster>
        <Atoms.button
          id="example-grid-load"
          variant="secondary"
          phx-click="example:grid-load"
          disabled={@state.grid_archive_loaded}
        >
          Finish loading
        </Atoms.button>
      </Layouts.cluster>
      <p id="example-grid-chosen">
        {if @file == "", do: "No file selected.", else: "Selected: #{@file}."}
      </p>
    </Layouts.stack>
    """
  end
end
