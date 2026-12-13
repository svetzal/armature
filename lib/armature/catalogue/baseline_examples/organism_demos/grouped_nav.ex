defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.GroupedNav do
  @moduledoc false
  # Grouped navigation that reports the destination chosen.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Catalogue.BaselineExamples.OrganismDemos
  alias Armature.Components.Organisms

  @impl true
  def examples do
    %{grouped_nav: %{render: &grouped_nav_demo/1}}
  end

  @impl true
  def init, do: %{destination: ""}

  @impl true
  def events, do: ~w(example:choose)

  @impl true
  def handle_event("example:choose", %{"destination" => destination}, state),
    do: %{state | destination: destination}

  def handle_event(_event, _params, state), do: state

  attr(:state, :map, required: true)

  defp grouped_nav_demo(assigns) do
    ~H"""
    <Organisms.grouped_nav
      id="example-grouped"
      label="Example components"
      event="example:choose"
      prompt="Choose a component"
      groups={[%{label: "Examples", items: OrganismDemos.example_nav()}]}
    />
    <p role="status">Selected destination: {@state.destination}</p>
    """
  end
end
