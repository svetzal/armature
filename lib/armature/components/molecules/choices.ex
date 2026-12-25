defmodule Armature.Components.Molecules.Choices do
  @moduledoc false
  # The segmented choices, which share one segment.
  # `Armature.Components.Molecules` declares the contract.
  use Phoenix.Component

  alias Armature.Components.Atoms

  def theme_switch(assigns) do
    ~H"""
    <form
      id={@id}
      class={["armature-theme-switch"]}
      data-armature-theme-switch
      phx-change={@event}
      phx-submit={@event}
    >
      <fieldset>
        <legend class={[!@label_visible && "armature-sr-only"]}>{@label}</legend>
        <span class={["armature-theme-switch-options"]}>
          <.segment
            :for={
              {value, label, icon} <- [
                {"auto", @auto_label, "monitor"},
                {"light", @light_label, "sun"},
                {"dark", @dark_label, "moon"}
              ]
            }
            id={@id <> "-" <> value}
            name="theme"
            value={value}
            checked={@value == value}
            title={label}
          >
            <Atoms.icon name={icon} />
            <span class={["armature-sr-only"]}>{label}</span>
          </.segment>
        </span>
      </fieldset>
      {render_slot(@inner_block)}
    </form>
    """
  end

  def segmented_control(assigns) do
    ~H"""
    <fieldset id={@id} class={["armature-segmented-control"]} disabled={@disabled}>
      <legend class={["armature-sr-only"]}>{@label}</legend>
      <div class={["armature-segmented-control-options"]}>
        <.segment
          :for={{label, value} <- @options}
          id={@id <> "-" <> value}
          name={@name}
          value={value}
          checked={@value == value}
        >
          <span>{label}</span>
        </.segment>
      </div>
    </fieldset>
    """
  end

  attr(:id, :string, required: true)
  attr(:value, :string, required: true)
  attr(:name, :string, required: true)
  attr(:title, :string, default: nil)
  attr(:checked, :boolean, required: true)
  slot(:inner_block, required: true)

  defp segment(assigns) do
    ~H"""
    <label
      class={["armature-segmented-control-option", @title && "armature-theme-switch-option"]}
      title={@title}
    >
      <Atoms.input type="radio" id={@id} name={@name} value={@value} checked={@checked} />
      {render_slot(@inner_block)}
    </label>
    """
  end
end
