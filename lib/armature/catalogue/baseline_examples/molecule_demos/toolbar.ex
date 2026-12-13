defmodule Armature.Catalogue.BaselineExamples.MoleculeDemos.Toolbar do
  @moduledoc false
  # Toolbar actions on a count of items, with the icon buttons that share the
  # hidden items toggle.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.Layouts
  alias Armature.Components.Molecules

  @impl true
  def examples do
    %{
      toolbar: %{
        description:
          "One tab stop: arrow keys move between controls, Home and End reach the ends, and Delete is skipped while disabled.",
        render: &toolbar_demo/1
      },
      icon_button: %{
        description:
          "Secondary, primary, disabled and pressed icon-only buttons, each named in words; activation updates a local count.",
        render: &icon_button_demo/1
      }
    }
  end

  @impl true
  def init do
    %{
      items: 0,
      hidden_shown: false,
      toolbar_status: "No toolbar action yet."
    }
  end

  @impl true
  def events, do: ~w(example:toolbar)

  @impl true
  def handle_event("example:toolbar", %{"action" => action}, state),
    do: toolbar_action(action, state)

  def handle_event(_event, _params, state), do: state

  defp toolbar_action("add", state),
    do: %{
      state
      | items: state.items + 1,
        toolbar_status: "Added an item. Items: #{state.items + 1}."
    }

  defp toolbar_action("edit", state),
    do: %{state | toolbar_status: "Editing is not part of this preview."}

  defp toolbar_action("delete", %{items: items} = state) when items > 0,
    do: %{state | items: items - 1, toolbar_status: "Deleted an item. Items: #{items - 1}."}

  defp toolbar_action("hidden", state) do
    shown = !state.hidden_shown

    %{
      state
      | hidden_shown: shown,
        toolbar_status: if(shown, do: "Hidden items shown.", else: "Hidden items concealed.")
    }
  end

  defp toolbar_action("more", state),
    do: %{state | toolbar_status: "More actions would open here."}

  defp toolbar_action(_action, state), do: state

  attr(:state, :map, required: true)

  defp toolbar_demo(assigns) do
    ~H"""
    <Molecules.toolbar id="example-toolbar-actions" label="Item actions">
      <:group>
        <Molecules.icon_button
          id="example-toolbar-add"
          icon="plus"
          label="Add"
          phx-click="example:toolbar"
          phx-value-action="add"
        />
        <Molecules.icon_button
          id="example-toolbar-edit"
          icon="pencil"
          label="Edit"
          phx-click="example:toolbar"
          phx-value-action="edit"
        />
        <Molecules.icon_button
          id="example-toolbar-delete"
          icon="trash-2"
          label="Delete"
          disabled={@state.items == 0}
          phx-click="example:toolbar"
          phx-value-action="delete"
        />
      </:group>
      <:group label="View">
        <Molecules.icon_button
          id="example-toolbar-hidden"
          icon="eye"
          label="Show hidden items"
          pressed={@state.hidden_shown}
          phx-click="example:toolbar"
          phx-value-action="hidden"
        />
      </:group>
      <:group>
        <Molecules.icon_button
          id="example-toolbar-more"
          icon="ellipsis"
          label="More actions"
          phx-click="example:toolbar"
          phx-value-action="more"
        />
      </:group>
    </Molecules.toolbar>
    <p role="status">{@state.toolbar_status}</p>
    <h3>Vertical</h3>
    <Molecules.toolbar id="example-toolbar-vertical" label="Arrangement" orientation="vertical">
      <:group>
        <Atoms.button variant="secondary" phx-click="example:action">Move up</Atoms.button>
        <Atoms.button variant="secondary" phx-click="example:action">Move down</Atoms.button>
      </:group>
      <:group>
        <Molecules.icon_button icon="copy" label="Duplicate" phx-click="example:action" />
      </:group>
    </Molecules.toolbar>
    <p role="status">Arranged {@state.count} times.</p>
    """
  end

  attr(:state, :map, required: true)

  defp icon_button_demo(assigns) do
    ~H"""
    <Layouts.cluster>
      <Molecules.icon_button
        id="example-icon-add"
        icon="plus"
        label="Add example"
        phx-click="example:action"
      />
      <Molecules.icon_button
        icon="pencil"
        label="Edit example"
        variant="primary"
        phx-click="example:action"
      />
      <Molecules.icon_button icon="trash-2" label="Delete example" disabled />
      <Molecules.icon_button icon="settings" label="Example settings" variant="primary" disabled />
      <Molecules.icon_button
        id="example-icon-toggle"
        icon="eye"
        label="Show hidden items"
        pressed={@state.hidden_shown}
        phx-click="example:toolbar"
        phx-value-action="hidden"
      />
      <Molecules.icon_button label="Consumer glyph" phx-click="example:action">
        <svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 3 21 12 12 21 3 12Z" /></svg>
      </Molecules.icon_button>
    </Layouts.cluster>
    <p role="status">
      Activated {@state.count} times. Hidden items {if(@state.hidden_shown,
        do: "shown",
        else: "concealed"
      )}.
    </p>
    """
  end
end
