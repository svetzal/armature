defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.Tabs do
  @moduledoc false
  # Horizontal tabs whose panel can be redrawn, and vertical tabs.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.Layouts
  alias Armature.Components.Organisms

  @impl true
  def examples do
    %{
      tabs: %{
        description:
          "The arrow keys move between tabs without selecting; Enter or Space selects. Refresh redraws the panel while focus stays on a tab.",
        render: &tabs_demo/1
      }
    }
  end

  @impl true
  def init do
    %{
      tab: "overview",
      tree_tab: "alder",
      tabs_refreshed: 0
    }
  end

  @impl true
  def events, do: ~w(example:tab example:tree-tab example:tabs-refresh)

  @impl true
  def handle_event("example:tab", %{"tab" => tab}, state)
      when tab in ~w(overview growth notes),
      do: %{state | tab: tab}

  def handle_event("example:tree-tab", %{"tab" => tab}, state)
      when tab in ~w(alder birch cedar),
      do: %{state | tree_tab: tab}

  def handle_event("example:tabs-refresh", _params, state),
    do: %{state | tabs_refreshed: state.tabs_refreshed + 1}

  def handle_event(_event, _params, state), do: state

  defp tabs_demo(assigns) do
    ~H"""
    <Layouts.stack>
      <Layouts.cluster>
        <Atoms.button
          id="example-tabs-refresh"
          variant="secondary"
          phx-click="example:tabs-refresh"
        >
          Refresh
        </Atoms.button>
      </Layouts.cluster>
      <Organisms.tabs
        id="example-tabs"
        label="Example record"
        selected={@state.tab}
        event="example:tab"
      >
        <:tab key="overview" label="Overview">
          <p>Refreshed {@state.tabs_refreshed} times.</p>
        </:tab>
        <:tab key="growth" label="Growth">
          <p><Atoms.link href="#catalogue-usage">Read about growth</Atoms.link></p>
        </:tab>
        <:tab key="notes" label="Notes">
          <p>No notes yet.</p>
        </:tab>
      </Organisms.tabs>
      <Organisms.tabs
        id="example-tree-tabs"
        label="Trees"
        selected={@state.tree_tab}
        event="example:tree-tab"
        orientation="vertical"
      >
        <:tab :for={tree <- ~w(Alder Birch Cedar)} key={String.downcase(tree)} label={tree}>
          <p>{tree} is one of three example trees.</p>
        </:tab>
      </Organisms.tabs>
    </Layouts.stack>
    """
  end
end
