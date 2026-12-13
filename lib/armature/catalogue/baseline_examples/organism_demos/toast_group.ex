defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.ToastGroup do
  @moduledoc false
  # One toast of each flash kind.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.Layouts
  alias Armature.Components.Organisms

  @impl true
  def examples do
    %{
      toast_group: %{
        description:
          "Each button sets one flash kind; an error stays until dismissed and the others leave after 8 seconds.",
        render: &toast_group_demo/1
      }
    }
  end

  @impl true
  def init do
    %{
      toasts: %{},
      toasts_shown: 0
    }
  end

  @impl true
  def events, do: ~w(example:toast example:clear-toast)

  @impl true
  def handle_event("example:toast", %{"kind" => kind}, state)
      when kind in ~w(info success warning error),
      do: %{
        state
        | toasts_shown: state.toasts_shown + 1,
          toasts:
            Map.put(state.toasts, kind, "#{toast_message(kind)} (#{state.toasts_shown + 1})")
      }

  def handle_event("example:clear-toast", %{"key" => kind}, state),
    do: %{state | toasts: Map.delete(state.toasts, kind)}

  def handle_event(_event, _params, state), do: state

  defp toast_message("info"), do: "The example record is open in another tab."
  defp toast_message("success"), do: "Saved the example record."
  defp toast_message("warning"), do: "The example record has unsaved changes."
  defp toast_message("error"), do: "Could not save the example record."

  attr(:state, :map, required: true)

  defp toast_group_demo(assigns) do
    ~H"""
    <Layouts.cluster>
      <Atoms.button
        :for={kind <- ~w(info success warning error)}
        id={"example-toast-#{kind}"}
        variant="secondary"
        phx-click="example:toast"
        phx-value-kind={kind}
      >
        Show {kind}
      </Atoms.button>
    </Layouts.cluster>
    <Organisms.toast_group
      id="example-toasts"
      flash={@state.toasts}
      clear_event="example:clear-toast"
    />
    """
  end
end
