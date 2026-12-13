defmodule Armature.Catalogue.BaselineExamples.AtomDemos.Disclosure do
  @moduledoc false
  # A disclosure button and the content it controls.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Components.Atoms

  @impl true
  def examples do
    %{
      disclosure: %{
        description:
          "Enter or Space shows and hides the content it controls; focus stays on the button.",
        render: &disclosure_demo/1
      }
    }
  end

  @impl true
  def init, do: %{disclosed: false}

  @impl true
  def events, do: ~w(example:disclosure)

  @impl true
  def handle_event("example:disclosure", _params, state),
    do: %{state | disclosed: !state.disclosed}

  def handle_event(_event, _params, state), do: state

  attr(:state, :map, required: true)

  defp disclosure_demo(assigns) do
    ~H"""
    <Atoms.disclosure
      id="example-disclosure"
      expanded={@state.disclosed}
      controls="example-disclosure-content"
      phx-click="example:disclosure"
    >
      More options
    </Atoms.disclosure>
    <p :if={@state.disclosed} id="example-disclosure-content">
      Options appear here while the button is expanded.
    </p>
    """
  end
end
