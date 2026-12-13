defmodule Armature.Catalogue.BaselineExamples.MoleculeDemos.ConfirmDialog do
  @moduledoc false
  # A list of trees whose removal asks first.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.Layouts
  alias Armature.Components.Molecules
  alias Armature.Components.Organisms

  @impl true
  def examples do
    %{
      confirm_dialog: %{
        description:
          "Each row's menu has a Remove item that asks first; Cancel keeps the tree and Remove takes it out.",
        render: &confirm_dialog_demo/1
      }
    }
  end

  @impl true
  def init do
    %{
      trees: ~w(Alder Birch Cedar),
      confirming: nil,
      confirm_status: "Nothing removed yet."
    }
  end

  @impl true
  def events, do: ~w(example:ask-remove example:keep example:remove example:restore-trees)

  @impl true
  def handle_event("example:ask-remove", %{"name" => name}, state),
    do: if(name in state.trees, do: %{state | confirming: name}, else: state)

  def handle_event("example:keep", _params, %{confirming: name} = state) when is_binary(name),
    do: %{state | confirming: nil, confirm_status: "Kept #{name}."}

  def handle_event("example:remove", _params, %{confirming: name} = state) when is_binary(name),
    do: %{
      state
      | trees: List.delete(state.trees, name),
        confirming: nil,
        confirm_status: "Removed #{name}."
    }

  def handle_event("example:restore-trees", _params, state),
    do: %{state | trees: ~w(Alder Birch Cedar), confirm_status: "Restored the trees."}

  def handle_event(_event, _params, state), do: state

  attr(:state, :map, required: true)

  defp confirm_dialog_demo(assigns) do
    ~H"""
    <h3 id="example-confirm-heading" tabindex="-1">Trees</h3>
    <ul id="example-confirm-trees">
      <li :for={name <- @state.trees} id={"example-tree-#{String.downcase(name)}"}>
        <Layouts.cluster>
          <span>{name}</span>
          <Organisms.action_menu
            id={"example-tree-#{String.downcase(name)}-menu"}
            label={"Actions for #{name}"}
          >
            <:item
              id={"example-tree-#{String.downcase(name)}-remove"}
              tone="error"
              event="example:ask-remove"
              value={%{name: name}}
            >
              Remove…
            </:item>
          </Organisms.action_menu>
        </Layouts.cluster>
      </li>
    </ul>
    <Atoms.button
      :if={length(@state.trees) < 3}
      id="example-restore-trees"
      variant="secondary"
      phx-click="example:restore-trees"
    >
      Restore the trees
    </Atoms.button>
    <p role="status">{@state.confirm_status}</p>
    <Molecules.confirm_dialog
      id="example-confirm"
      open={@state.confirming != nil}
      title={"Remove #{@state.confirming}?"}
      confirm_label="Remove"
      tone="error"
      on_confirm="example:remove"
      on_cancel="example:keep"
      return_focus="example-confirm-heading"
    >
      <p>{@state.confirming} leaves the list. You can restore the trees afterwards.</p>
    </Molecules.confirm_dialog>
    """
  end
end
