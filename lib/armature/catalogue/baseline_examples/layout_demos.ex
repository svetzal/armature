defmodule Armature.Catalogue.BaselineExamples.LayoutDemos do
  @moduledoc false
  # Layout demonstrations. Layouts carry no state.
  use Phoenix.Component
  alias Armature.Components.Atoms
  alias Armature.Components.Layouts

  @arrangement "Resize the page to explore wrapping and arrangement."

  @doc false
  def example(:stack),
    do: %{description: @arrangement, render: &stack_demo/1}

  def example(:cluster),
    do: %{description: @arrangement, render: &cluster_demo/1}

  def example(:grid),
    do: %{description: @arrangement, render: &grid_demo/1}

  def example(:split),
    do: %{description: @arrangement, render: &split_demo/1}

  def example(_id), do: nil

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
    """
  end
end
