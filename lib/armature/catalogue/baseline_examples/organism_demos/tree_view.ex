defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.TreeView do
  @moduledoc false
  # A single-select tree of files and a multi-select tree of regions.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Catalogue.BaselineExamples.FileTree
  alias Armature.Components.Atoms
  alias Armature.Components.Layouts
  alias Armature.Components.Organisms

  @impl true
  def examples do
    %{
      tree_view: %{
        description:
          "Files is single-select: Enter, Space or a click selects. Regions is multi-select: Space toggles, Shift with an arrow or Space selects more, and Ctrl+A selects every visible region. Down and Up move, Right and Left expand, collapse and move between parent and child, Home and End go to the ends, * expands the siblings and a letter jumps. Archive loads its children when you press Finish loading; Scratch is empty.",
        render: &tree_view_demo/1
      }
    }
  end

  @impl true
  def init do
    %{
      files_expanded: ["docs"],
      files_selected: [],
      archive_loaded: false,
      regions_expanded: ["north-america"],
      regions_selected: []
    }
  end

  @impl true
  def events,
    do:
      ~w(example:files-expand example:files-select example:files-load example:regions-expand example:regions-select)

  @impl true
  def handle_event("example:files-expand", %{"keys" => keys, "expanded" => expanded}, state),
    do: %{state | files_expanded: FileTree.toggle_keys(state.files_expanded, keys, expanded)}

  def handle_event("example:files-select", %{"keys" => keys}, state),
    do: %{state | files_selected: keys}

  def handle_event("example:files-load", _params, state), do: %{state | archive_loaded: true}

  def handle_event("example:regions-expand", %{"keys" => keys, "expanded" => expanded}, state),
    do: %{state | regions_expanded: FileTree.toggle_keys(state.regions_expanded, keys, expanded)}

  def handle_event("example:regions-select", %{"keys" => keys, "selected" => selected}, state),
    do: %{state | regions_selected: FileTree.toggle_keys(state.regions_selected, keys, selected)}

  def handle_event(_event, _params, state), do: state

  defp tree_view_demo(assigns) do
    files = FileTree.file_nodes(assigns.state.archive_loaded)
    regions = FileTree.regions()

    assigns =
      assign(assigns,
        files: files,
        regions: regions,
        file: FileTree.labels(files, assigns.state.files_selected),
        chosen_regions: FileTree.labels(regions, assigns.state.regions_selected)
      )

    ~H"""
    <Layouts.stack>
      <Organisms.tree_view
        id="example-files"
        label="Files"
        nodes={@files}
        expanded={@state.files_expanded}
        selected={@state.files_selected}
        expand_event="example:files-expand"
        select_event="example:files-select"
      />
      <Layouts.cluster>
        <Atoms.button
          id="example-files-load"
          variant="secondary"
          phx-click="example:files-load"
          disabled={@state.archive_loaded}
        >
          Finish loading
        </Atoms.button>
      </Layouts.cluster>
      <p id="example-files-chosen">
        {if @file == "", do: "No file selected.", else: "Selected: #{@file}."}
      </p>
      <Organisms.tree_view
        id="example-regions"
        label="Regions"
        nodes={@regions}
        multiple
        expanded={@state.regions_expanded}
        selected={@state.regions_selected}
        expand_event="example:regions-expand"
        select_event="example:regions-select"
      />
      <p id="example-regions-chosen">
        {if @chosen_regions == "",
          do: "No regions selected.",
          else: "Selected: #{@chosen_regions}."}
      </p>
    </Layouts.stack>
    """
  end
end
