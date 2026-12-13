defmodule Armature.Catalogue.BaselineExamples.ThemeChoice do
  @moduledoc false
  # The theme choice, shared by the theme switch and app shell demonstrations.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Components.Layouts
  alias Armature.Components.Molecules

  @themes Armature.Components.themes()

  @impl true
  def examples do
    %{
      theme_switch: %{
        description:
          "System, Light and Dark as native radios. The second switch shows its legend; both share one choice.",
        render: &theme_switch_demo/1
      }
    }
  end

  @impl true
  def init, do: %{theme: "auto"}

  @impl true
  def events, do: ~w(example:theme)

  @impl true
  def handle_event("example:theme", %{"theme" => theme}, state) when theme in @themes,
    do: %{state | theme: theme}

  def handle_event(_event, _params, state), do: state

  attr(:state, :map, required: true)

  defp theme_switch_demo(assigns) do
    ~H"""
    <Layouts.stack>
      <Molecules.theme_switch id="example-theme" value={@state.theme} event="example:theme" />
      <Molecules.theme_switch
        id="example-theme-labelled"
        value={@state.theme}
        label="Appearance"
        label_visible
        event="example:theme"
      />
    </Layouts.stack>
    <p role="status">Selected theme: {@state.theme}</p>
    """
  end
end
