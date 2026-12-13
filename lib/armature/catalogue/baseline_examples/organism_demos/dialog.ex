defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.Dialog do
  @moduledoc false
  # Three dialogs, one of them a form that renames the example record.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.Layouts
  alias Armature.Components.Molecules
  alias Armature.Components.Organisms

  @impl true
  def examples do
    %{
      dialog: %{
        description:
          "Rename starts on its field, Details on its first link, and About, with no other control, on Close.",
        render: &dialog_demo/1
      }
    }
  end

  @impl true
  def init do
    %{
      dialog: nil,
      record_name: "Example record",
      rename_form: to_form(%{"name" => "Example record"}, as: :rename)
    }
  end

  @impl true
  def events, do: ~w(example:dialog-open example:dialog-close example:rename)

  @impl true
  def handle_event("example:dialog-open", %{"dialog" => dialog}, state)
      when dialog in ~w(rename details about),
      do: %{
        state
        | dialog: dialog,
          rename_form: to_form(%{"name" => state.record_name}, as: :rename)
      }

  def handle_event("example:dialog-close", _params, state), do: %{state | dialog: nil}

  def handle_event("example:rename", %{"rename" => %{"name" => name} = params}, state) do
    case String.trim(name) do
      "" ->
        %{
          state
          | rename_form: to_form(params, as: :rename, errors: [name: {"Enter a name.", []}])
        }

      trimmed ->
        %{state | record_name: trimmed, dialog: nil}
    end
  end

  def handle_event(_event, _params, state), do: state

  attr(:state, :map, required: true)

  defp dialog_demo(assigns) do
    ~H"""
    <p id="example-dialog-name">Record name: {@state.record_name}</p>
    <Layouts.cluster>
      <Atoms.button
        id="example-dialog-rename"
        phx-click="example:dialog-open"
        phx-value-dialog="rename"
      >
        Rename…
      </Atoms.button>
      <Atoms.button
        id="example-dialog-details"
        variant="secondary"
        phx-click="example:dialog-open"
        phx-value-dialog="details"
      >
        Details
      </Atoms.button>
      <Atoms.button
        id="example-dialog-about"
        variant="secondary"
        phx-click="example:dialog-open"
        phx-value-dialog="about"
      >
        About
      </Atoms.button>
    </Layouts.cluster>
    <Organisms.dialog
      id="example-rename"
      open={@state.dialog == "rename"}
      title="Rename the record"
      on_close="example:dialog-close"
      initial_focus="example-rename-name"
    >
      <p>
        Names follow the <Atoms.link href="#catalogue-usage">naming guidance</Atoms.link>.
      </p>
      <.form for={@state.rename_form} id="example-rename-form" phx-submit="example:rename">
        <Molecules.field id="example-rename-name" field={@state.rename_form[:name]} label="Name" />
      </.form>
      <:actions>
        <Atoms.button variant="secondary" phx-click="example:dialog-close">Cancel</Atoms.button>
        <Atoms.button id="example-rename-save" type="submit" form="example-rename-form">
          Save
        </Atoms.button>
      </:actions>
    </Organisms.dialog>
    <Organisms.dialog
      id="example-details"
      open={@state.dialog == "details"}
      title="Record details"
      on_close="example:dialog-close"
    >
      <p>The example record belongs to the Examples group and was last changed today.</p>
      <p><Atoms.link href="#catalogue-usage">Read the record's history</Atoms.link></p>
    </Organisms.dialog>
    <Organisms.dialog
      id="example-about"
      open={@state.dialog == "about"}
      title="About records"
      on_close="example:dialog-close"
    >
      <p>A record is one row of example data.</p>
    </Organisms.dialog>
    """
  end
end
