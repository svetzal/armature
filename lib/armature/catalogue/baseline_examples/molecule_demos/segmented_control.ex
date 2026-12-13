defmodule Armature.Catalogue.BaselineExamples.MoleculeDemos.SegmentedControl do
  @moduledoc false
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Components.Layouts
  alias Armature.Components.Molecules

  @impl true
  def examples do
    %{
      segmented_control: %{
        description:
          "Choose a calendar view with the arrow keys. The second control shows a locked choice.",
        render: &render/1
      }
    }
  end

  @impl true
  def init, do: %{calendar_view: "week"}

  @impl true
  def events, do: ~w(example:calendar-view)

  @impl true
  def handle_event("example:calendar-view", %{"view" => view}, state)
      when view in ~w(day week month),
      do: %{state | calendar_view: view}

  def handle_event(_event, _params, state), do: state

  attr(:state, :map, required: true)

  defp render(assigns) do
    ~H"""
    <Layouts.stack>
      <.form for={%{}} id="example-calendar-view-form" phx-change="example:calendar-view">
        <Molecules.segmented_control
          id="example-calendar-view"
          label="Calendar view"
          name="view"
          value={@state.calendar_view}
          options={[{"Day", "day"}, {"Week", "week"}, {"Month", "month"}]}
        />
        <p role="status">Showing one {@state.calendar_view}.</p>
      </.form>
      <Molecules.segmented_control
        id="example-locked-view"
        label="Schedule format"
        name="format"
        value="calendar"
        options={[{"Calendar", "calendar"}, {"List", "list"}]}
        disabled
      />
    </Layouts.stack>
    """
  end
end
