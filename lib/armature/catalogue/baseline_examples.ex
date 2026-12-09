defmodule Armature.Catalogue.BaselineExamples do
  @moduledoc "Neutral, interactive demonstrations of every node in `Armature.UI.Registry`."
  @behaviour Armature.Catalogue.Examples

  alias Armature.Catalogue.BaselineExamples.AtomDemos
  alias Armature.Catalogue.BaselineExamples.LayoutDemos
  alias Armature.Catalogue.BaselineExamples.MoleculeDemos
  alias Armature.Catalogue.BaselineExamples.OrganismDemos
  alias Armature.Catalogue.BaselineExamples.RecordBrowser
  alias Armature.Catalogue.BaselineExamples.TemplateDemos

  @demo_modules [AtomDemos, LayoutDemos, MoleculeDemos, OrganismDemos, TemplateDemos]
  @state_modules [RecordBrowser, AtomDemos, LayoutDemos, MoleculeDemos, OrganismDemos]
  @default_description "A named native control or region using the current theme."

  @impl true
  def examples(id) do
    case Enum.find_value(@demo_modules, & &1.example(id)) do
      nil -> []
      example -> [Map.merge(%{title: "#{id} in use", description: @default_description}, example)]
    end
  end

  @impl true
  def init, do: Enum.reduce(@state_modules, %{}, &Map.merge(&2, &1.init()))

  @impl true
  def streams(state), do: OrganismDemos.streams(state)

  @impl true
  def handle_event(event, params, state),
    do: Enum.reduce(@state_modules, state, & &1.handle_event(event, params, &2))
end
