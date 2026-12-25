defmodule Armature.Components.Organisms.DataTable do
  @moduledoc false
  # The data table, as a plain table or a grid.
  # `Armature.Components.Organisms` declares the contract.
  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.Molecules
  alias Armature.TableRows

  def data_table(assigns) do
    if assigns.select_event && !assigns.inspector_id do
      raise ArgumentError, "selection requires an existing inspector_id"
    end

    selectable? = not is_nil(assigns.select_event)
    TableRows.validate_columns!(assigns.col, selectable?)

    assigns =
      assigns
      |> assign(TableRows.identify(assigns.rows, assigns.id, assigns.row_id, selectable?))
      |> assign(:grid, grid?(assigns))

    ~H"""
    <Molecules.table_frame
      id={@id}
      caption={@caption}
      caption_hidden={@caption_hidden}
      striped={@striped}
      density={@density}
      grid={@grid}
    >
      <:empty :if={!@stream? && @rows == []}>
        <.table_empty id={@id} label={@empty_label} empty={@empty} />
      </:empty>
      <:stream_empty :if={@stream?}>
        <.table_empty id={@id} label={@empty_label} empty={@empty} />
      </:stream_empty>
      <:head>
        <Molecules.table_heading
          :for={col <- @col}
          label={col.label}
          numeric={col[:numeric]}
          sort_key={col[:sort_key]}
          grid={@grid}
          sort_event={@sort_event}
          sort_by={@sort_by}
          sort_direction={@sort_direction}
          sort_label={@sort_label}
        />
      </:head>
      <tbody id={@stream? && @id <> "-rows"} phx-update={@stream? && "stream"}>
        <tr :if={@stream?} id={@id <> "-rows-empty"} class={["armature-table-stream-marker"]} hidden>
        </tr>
        <tr
          :for={{dom_id, row} <- @entries}
          id={dom_id}
          class={[
            @select_event && "armature-clickable-row",
            @select_event && @selected_id == @row_id.(row) && "armature-row-selected"
          ]}
          phx-click={@select_event}
          phx-value-id={@select_event && @row_id.(row)}
          aria-selected={@select_event && to_string(@selected_id == @row_id.(row))}
        >
          <td
            :for={col <- @col}
            class={[col[:numeric] && "armature-numeric"]}
            tabindex={@grid && !(@select_event && col[:row_label]) && "-1"}
          >
            <%= if @select_event && col[:row_label] do %>
              <Atoms.button
                variant="secondary"
                phx-click={@select_event}
                phx-value-id={@row_id.(row)}
                aria-controls={@inspector_id}
              >
                {render_slot(col, row)}
              </Atoms.button>
            <% else %>
              {render_slot(col, row)}
            <% end %>
          </td>
        </tr>
      </tbody>
    </Molecules.table_frame>
    """
  end

  # A table people sort or select from is a grid with one tab stop; a table
  # that only shows data stays a plain table, read with the screen reader's
  # own table commands.
  defp grid?(%{select_event: select_event}) when not is_nil(select_event), do: true
  defp grid?(%{sort_event: nil}), do: false
  defp grid?(assigns), do: Enum.any?(assigns.col, & &1[:sort_key])

  # The words, or the caller's empty content, for a table with no rows.
  attr(:id, :string, required: true)
  attr(:label, :string, required: true)
  attr(:empty, :list, required: true)

  defp table_empty(assigns) do
    ~H"""
    <p :if={@empty == []} id={@id <> "-empty"} class={["armature-table-empty"]}>{@label}</p>
    {render_slot(@empty)}
    """
  end
end
