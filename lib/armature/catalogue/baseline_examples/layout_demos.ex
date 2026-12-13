defmodule Armature.Catalogue.BaselineExamples.LayoutDemos do
  @moduledoc false
  # Layout demonstrations. Only the split's separator keeps state: the
  # position the application renders back, and how often it was reported.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.Layouts

  @arrangement "Resize the page to explore wrapping and arrangement."

  @impl true
  def examples do
    %{
      stack: %{description: @arrangement, render: &stack_demo/1},
      cluster: %{description: @arrangement, render: &cluster_demo/1},
      grid: %{description: @arrangement, render: &grid_demo/1},
      split: %{
        description:
          "#{@arrangement} The second split has a separator: Tab to it, then Left and Right move it by 5%, Home and End to 20% and 80%; or drag it.",
        render: &split_demo/1
      }
    }
  end

  @impl true
  def init, do: %{split_value: 40, split_reports: 0}

  @impl true
  def events, do: ~w(example:resize)

  @impl true
  def handle_event("example:resize", %{"value" => value}, state) when is_integer(value),
    do: %{state | split_value: value, split_reports: state.split_reports + 1}

  def handle_event(_event, _params, state), do: state

  defp stack_demo(assigns) do
    ~H"""
    <Layouts.stack>
      <p>First item</p><p>Second item</p><p>Third item</p>
    </Layouts.stack>
    """
  end

  defp cluster_demo(assigns) do
    ~H"""
    <Layouts.cluster>
      <Atoms.status :for={number <- 1..8} label={"Item #{number}"} />
    </Layouts.cluster>
    """
  end

  defp grid_demo(assigns) do
    ~H"""
    <Layouts.grid>
      <p :for={number <- 1..6}>Cell {number}</p>
    </Layouts.grid>
    """
  end

  defp split_demo(assigns) do
    ~H"""
    <Layouts.split>
      <p>Main region</p><:secondary>
        <p>Secondary region</p>
      </:secondary>
    </Layouts.split>
    <Layouts.split
      id="example-split"
      resize_event="example:resize"
      separator_label="Resize the list"
      value={@state.split_value}
    >
      <p>List</p>
      <Atoms.button id="example-split-first" variant="secondary">First pane</Atoms.button>
      <:secondary>
        <p>Details</p>
        <Atoms.button id="example-split-second" variant="secondary">Second pane</Atoms.button>
      </:secondary>
    </Layouts.split>
    <p id="example-split-position">
      The list takes {@state.split_value}% of the width. Positions reported: {@state.split_reports}.
    </p>
    """
  end
end
