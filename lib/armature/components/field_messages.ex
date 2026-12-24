defmodule Armature.Components.FieldMessages do
  @moduledoc false
  # The hint and error markup that components at more than one level show. It
  # lives here, rather than in a level module, so it stays out of the public
  # surface. `Armature.Registry.CompiledCalls` leaves it out of the registry
  # checks for that reason.
  use Phoenix.Component

  attr(:id, :string, required: true)
  attr(:hint, :string, required: true)
  attr(:errors, :list, required: true)

  @doc """
  The hint and validation messages under a control, at the ids that
  `Armature.Components.Molecules.field_descriptions/4` names.
  """
  def field_messages(assigns) do
    ~H"""
    <p :if={@hint} id={@id <> "-hint"} class={["armature-hint"]}>{@hint}</p>
    <div :if={@errors != []} id={@id <> "-errors"} class={["armature-errors"]}>
      <p :for={error <- @errors}>{error}</p>
    </div>
    """
  end
end
