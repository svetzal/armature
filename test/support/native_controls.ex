defmodule Armature.NativeControls do
  @moduledoc false
  # Finds raw native controls in component source, so a level that must render
  # them through atoms can be held to it. A hidden input is a form value rather
  # than a control, and a `<label>` without `for` is a hit-target container, so
  # neither counts.

  @raw_control ~r/<(?:button|select|textarea|a)\b|<label\b[^>]*\sfor=|<input\b[^>]*/
  @hidden_input ~r/^<input\s+type="hidden"/

  @doc "The line of each raw native control in the source."
  @spec raw_control_lines(String.t()) :: [pos_integer()]
  def raw_control_lines(source) do
    @raw_control
    |> Regex.scan(source, return: :index)
    |> Enum.map(fn [{start, length}] -> {start, binary_part(source, start, length)} end)
    |> Enum.reject(fn {_start, element} -> element =~ @hidden_input end)
    |> Enum.map(fn {start, _element} -> line_number(source, start) end)
  end

  defp line_number(source, offset) do
    source
    |> binary_part(0, offset)
    |> String.split("\n")
    |> length()
  end
end
