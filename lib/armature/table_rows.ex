defmodule Armature.TableRows do
  @moduledoc false
  # The row identity and column rules behind
  # `Armature.Components.Organisms.data_table/1`. Every function is pure and
  # takes plain data, so the component only renders what they decide.

  alias Phoenix.LiveView.LiveStream

  @typedoc "A LiveView stream, which has no type of its own to name."
  @type stream :: %LiveStream{}

  @typedoc "Rows paired with their DOM ids, and the function that identifies a row."
  @type identity :: %{
          stream?: boolean(),
          entries: [{String.t(), term()}] | stream(),
          row_id: (term() -> term()) | nil
        }

  @doc """
  Pairs each row with a DOM id that starts with `table_id`.

  Selection needs an identifier per row; plain tables only need distinct DOM
  ids, so rows without one fall back to their position in this render. Each
  row becomes `{dom_id, row}`, the shape a stream's rows already have, so one
  comprehension renders both. A stream must reach it unconsumed.
  """
  @spec identify([term()] | stream(), String.t(), (term() -> term()) | nil, boolean()) ::
          identity()
  def identify(%LiveStream{} = rows, _table_id, row_id, _selectable?),
    do: %{stream?: true, entries: rows, row_id: row_id || (&own_id/1)}

  def identify(rows, table_id, row_id, _selectable?) when is_function(row_id, 1),
    do: identified(rows, table_id, row_id)

  def identify(rows, table_id, row_id, selectable?) do
    cond do
      Enum.all?(rows, &(is_map(&1) and Map.has_key?(&1, :id))) ->
        identified(rows, table_id, &own_id/1)

      selectable? ->
        raise ArgumentError,
              "selectable tables need a row identifier: pass row_id, or give every row an :id"

      true ->
        entries = Enum.with_index(rows, &{dom_id(table_id, "row-#{&2}"), &1})
        %{stream?: false, entries: entries, row_id: row_id}
    end
  end

  @doc """
  Raises unless a selectable table has exactly one `row_label` column and no
  `interactive` column. Other tables may have any columns.
  """
  @spec validate_columns!([map()], boolean()) :: :ok
  def validate_columns!(_cols, false), do: :ok

  def validate_columns!(cols, true) do
    if Enum.count(cols, & &1[:row_label]) != 1 do
      raise ArgumentError, "selectable tables require exactly one row_label column"
    end

    if Enum.any?(cols, & &1[:interactive]) do
      raise ArgumentError,
            "selectable rows allow only the row-label button; use a non-selectable table for actions"
    end

    :ok
  end

  defp identified(rows, table_id, row_id) do
    entries = Enum.map(rows, &{dom_id(table_id, row_id.(&1)), &1})
    %{stream?: false, entries: entries, row_id: row_id}
  end

  defp dom_id(table_id, key), do: table_id <> "-" <> to_string(key)

  defp own_id(row), do: row.id
end
