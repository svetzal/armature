defmodule Armature.Catalogue.BaselineExamples.MoleculeDemos.Collapsible do
  @moduledoc false
  # Sections stacked as an accordion.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.Layouts
  alias Armature.Components.Molecules

  @impl true
  def examples do
    %{
      collapsible: %{
        description:
          "Three sections stacked as an accordion, each its own Tab stop. Enter or Space shows or hides one; Redraw renders the page again and leaves them as they are.",
        render: &collapsible_demo/1
      }
    }
  end

  @impl true
  def init do
    %{
      open_sections: MapSet.new(["example-shipping"]),
      sections_redrawn: 0
    }
  end

  @impl true
  def events, do: ~w(example:section example:sections-redraw)

  @impl true
  def handle_event("example:section", %{"id" => id}, state)
      when id in ~w(example-shipping example-returns example-care),
      do: %{state | open_sections: toggle(state.open_sections, id)}

  def handle_event("example:sections-redraw", _params, state),
    do: %{state | sections_redrawn: state.sections_redrawn + 1}

  def handle_event(_event, _params, state), do: state

  defp toggle(set, id),
    do: if(MapSet.member?(set, id), do: MapSet.delete(set, id), else: MapSet.put(set, id))

  attr(:state, :map, required: true)

  defp collapsible_demo(assigns) do
    ~H"""
    <div>
      <Molecules.collapsible
        id="example-shipping"
        label="Shipping"
        open={MapSet.member?(@state.open_sections, "example-shipping")}
        event="example:section"
      >
        <p>Orders leave the warehouse within two working days.</p>
        <Atoms.link href="#catalogue-usage">Read the shipping terms</Atoms.link>
      </Molecules.collapsible>
      <Molecules.collapsible
        id="example-returns"
        label="Returns"
        open={MapSet.member?(@state.open_sections, "example-returns")}
        event="example:section"
      >
        <p>Return an unused item within thirty days for a refund.</p>
      </Molecules.collapsible>
      <Molecules.collapsible
        id="example-care"
        label="Care"
        open={MapSet.member?(@state.open_sections, "example-care")}
        event="example:section"
      >
        <p>Wipe clean with a damp cloth.</p>
      </Molecules.collapsible>
    </div>
    <Layouts.cluster>
      <Atoms.button
        id="example-sections-redraw"
        variant="secondary"
        phx-click="example:sections-redraw"
      >
        Redraw
      </Atoms.button>
      <p role="status">Redrawn {@state.sections_redrawn} times.</p>
    </Layouts.cluster>
    """
  end
end
