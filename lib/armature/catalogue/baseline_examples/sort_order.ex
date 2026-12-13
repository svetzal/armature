defmodule Armature.Catalogue.BaselineExamples.SortOrder do
  @moduledoc false
  # How the example tables answer a press on a sortable heading.

  @doc false
  # The sorted column turns round; any other column starts ascending.
  def next_direction(key, "asc", key), do: "desc"
  def next_direction(_sorted_by, _direction, _key), do: "asc"
end
