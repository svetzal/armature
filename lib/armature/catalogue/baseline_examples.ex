defmodule Armature.Catalogue.BaselineExamples do
  @moduledoc "Neutral, interactive demonstrations of every node in `Armature.UI.Registry`."
  @behaviour Armature.Catalogue.Examples

  alias Armature.Catalogue.BaselineExamples.Activations
  alias Armature.Catalogue.BaselineExamples.AtomDemos
  alias Armature.Catalogue.BaselineExamples.LayoutDemos
  alias Armature.Catalogue.BaselineExamples.MenuChoice
  alias Armature.Catalogue.BaselineExamples.MoleculeDemos
  alias Armature.Catalogue.BaselineExamples.OrganismDemos
  alias Armature.Catalogue.BaselineExamples.RecordBrowser
  alias Armature.Catalogue.BaselineExamples.TemplateDemos
  alias Armature.Catalogue.BaselineExamples.ThemeChoice

  # Scenarios that demonstrations at several levels share.
  @shared_state_modules [RecordBrowser, Activations, MenuChoice, ThemeChoice]

  # Demonstrations that own state and events.
  @own_state_modules [
    AtomDemos.Button,
    AtomDemos.Disclosure,
    AtomDemos.Meter,
    AtomDemos.Progress,
    AtomDemos.Timestamp,
    LayoutDemos,
    MoleculeDemos.Collapsible,
    MoleculeDemos.ConfirmDialog,
    MoleculeDemos.Field,
    MoleculeDemos.Identifier,
    MoleculeDemos.NotesTable,
    MoleculeDemos.RadioGroup,
    MoleculeDemos.SegmentedControl,
    MoleculeDemos.StepList,
    MoleculeDemos.Toolbar,
    MoleculeDemos.Trace,
    OrganismDemos.Attachments,
    OrganismDemos.Combobox,
    OrganismDemos.Composer,
    OrganismDemos.Conversation,
    OrganismDemos.DataTable,
    OrganismDemos.Dates,
    OrganismDemos.Dialog,
    OrganismDemos.Feed,
    OrganismDemos.GroupedNav,
    OrganismDemos.ReorderableList,
    OrganismDemos.Sheet,
    OrganismDemos.Tabs,
    OrganismDemos.ToastGroup,
    OrganismDemos.TreeGrid,
    OrganismDemos.TreeView
  ]

  # Demonstrations that only render.
  @stateless_modules [
    AtomDemos,
    MoleculeDemos,
    OrganismDemos,
    OrganismDemos.DropZone,
    TemplateDemos
  ]

  @state_modules @shared_state_modules ++ @own_state_modules
  @demo_modules @state_modules ++ @stateless_modules
  @event_owners for module <- @state_modules,
                    event <- module.events(),
                    into: %{},
                    do: {event, module}
  @default_description "A named native control or region using the current theme."

  @impl true
  def examples(id) do
    case Enum.find_value(@demo_modules, & &1.examples()[id]) do
      nil -> []
      example -> [Map.merge(%{title: "#{id} in use", description: @default_description}, example)]
    end
  end

  @impl true
  def init, do: Enum.reduce(@state_modules, %{}, &Map.merge(&2, &1.init()))

  @impl true
  def streams(state), do: OrganismDemos.DataTable.streams(state)

  @impl true
  def handle_event(event, params, state) do
    case @event_owners do
      %{^event => owner} -> owner.handle_event(event, params, state)
      _ -> state
    end
  end

  @doc false
  def demo_modules, do: @demo_modules

  @doc false
  def state_modules, do: @state_modules
end
