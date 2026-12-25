defmodule Armature.Components.Molecules.Buttons do
  @moduledoc false
  # The icon button, and the identifier whose copy button shares its markup.
  # `Armature.Components.Molecules` declares the contract.
  use Phoenix.Component

  alias Armature.Components.Atoms

  def icon_button(%{icon: nil, inner_block: []}) do
    raise ArgumentError, "icon_button needs an icon name or an inline SVG in its slot"
  end

  def icon_button(%{icon: icon, inner_block: [_ | _]}) when is_binary(icon) do
    raise ArgumentError, "icon_button takes an icon name or an inline SVG, not both"
  end

  def icon_button(assigns) do
    ~H"""
    <.square_icon_button
      label={@label}
      icon={@icon}
      type={@type}
      variant={@variant}
      disabled={@disabled}
      pressed={@pressed}
      rest={@rest}
      inner_block={@inner_block}
    />
    """
  end

  def identifier(%{copy: false} = assigns) do
    ~H"""
    <code id={@id} class={["armature-identifier"]} {@rest}>{@value}</code>
    """
  end

  def identifier(%{id: nil}),
    do: raise(ArgumentError, "an identifier with copy needs an `id` for its hook")

  def identifier(%{label: label}) when label in [nil, ""],
    do: raise(ArgumentError, "an identifier with copy needs a `label` that says what it copies")

  def identifier(assigns) do
    assigns =
      assign(assigns,
        button: %{
          label: String.replace(assigns.copy_text, "%{label}", assigns.label),
          icon: "copy",
          type: "button",
          variant: "secondary",
          disabled: false,
          pressed: nil,
          rest: %{id: assigns.id <> "-copy", "data-armature-copy": true},
          inner_block: []
        }
      )

    ~H"""
    <span
      id={@id}
      class={["armature-identifier-copy"]}
      phx-hook="ArmatureCopy"
      data-copied={@copied_text}
      data-failed={@failed_text}
      {@rest}
      phx-no-format
    ><code class={["armature-identifier"]}>{@value}</code><.square_icon_button {@button} /><span
        id={@id <> "-status"}
        class={["armature-identifier-status"]}
        role="status"
        aria-live="polite"
        phx-update="ignore"
      ></span></span>
    """
  end

  # The icon button's markup, shared with the copy button of identifier/1.
  defp square_icon_button(assigns) do
    ~H"""
    <Atoms.button
      type={@type}
      variant={@variant}
      disabled={@disabled}
      title={@label}
      aria-pressed={if(is_boolean(@pressed), do: to_string(@pressed))}
      data-armature-icon-button
      {@rest}
      phx-no-format
    ><Atoms.icon :if={@icon} name={@icon} /><Atoms.icon :if={!@icon}>{render_slot(@inner_block)}</Atoms.icon><span class={["armature-sr-only"]}>{@label}</span></Atoms.button>
    """
  end
end
