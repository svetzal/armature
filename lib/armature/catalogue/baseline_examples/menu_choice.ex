defmodule Armature.Catalogue.BaselineExamples.MenuChoice do
  @moduledoc false
  # The last menu action chosen, shared by the menu item and action menu
  # demonstrations.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  @impl true
  def examples, do: %{}

  @impl true
  def init, do: %{menu_status: "No menu action yet."}

  @impl true
  def events, do: ~w(example:menu)

  @impl true
  def handle_event("example:menu", %{"action" => action}, state)
      when action in ~w(Renamed Duplicated Archived),
      do: %{state | menu_status: "#{action} the example record."}

  def handle_event(_event, _params, state), do: state
end
