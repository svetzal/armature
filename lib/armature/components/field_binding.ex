defmodule Armature.Components.FieldBinding do
  @moduledoc false
  # How a form control takes its contract from a Phoenix form field, for the
  # components at more than one level that wrap a control.
  import Phoenix.Component, only: [assign: 2, used_input?: 1]

  @doc """
  A control's id, name, value and errors, taken from its FormField where the
  caller gave none. FormField errors show once Phoenix considers the input
  used. A multiple control's name ends in `[]`. `component` names the caller in
  the error raised when there is neither a FormField nor an id.
  """
  def resolve(%{field: %Phoenix.HTML.FormField{} = field} = assigns, component) do
    suffix = if Map.get(assigns, :multiple, false), do: "[]", else: ""

    assigns
    |> assign(
      field: nil,
      id: assigns.id || field.id,
      name: assigns.name || field.name <> suffix,
      value: if(is_nil(assigns.value), do: field.value, else: assigns.value),
      errors: field_errors(field, assigns.translate_error)
    )
    |> resolve(component)
  end

  def resolve(%{id: nil}, component) do
    raise ArgumentError, "#{component} requires an id when no FormField is supplied"
  end

  def resolve(assigns, _component), do: assigns

  @doc """
  The ids that describe a control: the caller's own `others`, then its hint and
  its errors, or nil when there are none.
  """
  def descriptions(id, hint, errors, others \\ nil) do
    descriptions =
      [others, hint && id <> "-hint", errors != [] && id <> "-errors"]
      |> Enum.filter(& &1)
      |> Enum.flat_map(&String.split/1)
      |> Enum.uniq()
      |> Enum.join(" ")

    if descriptions == "", do: nil, else: descriptions
  end

  defp field_errors(field, translate_error) do
    translator = translate_error || fn {message, _options} -> message end
    if used_input?(field), do: Enum.map(field.errors, translator), else: []
  end
end
