defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.DataTable do
  @moduledoc false
  # Tables of synthetic records, the last one taking its rows from a stream.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Catalogue.BaselineExamples.RecordBrowser
  alias Armature.Catalogue.BaselineExamples.SortOrder
  alias Armature.Catalogue.Records
  alias Armature.Components.Atoms
  alias Armature.Components.Layouts
  alias Armature.Components.Organisms

  @impl true
  def examples do
    %{
      data_table: %{
        description:
          RecordBrowser.description() <>
            " The last table takes its rows from a LiveView stream: it sorts, selects and moves by keys the same way, and shows its empty words when every row is removed.",
        render: &data_table_demo/1
      }
    }
  end

  @impl true
  def init do
    %{
      streamed_filled: true,
      streamed_sort_by: "name",
      streamed_sort_direction: "asc",
      streamed_selected: "R-001"
    }
  end

  @impl true
  def events, do: ~w(example:stream-sort example:stream-select example:stream-fill)

  @impl true
  def handle_event("example:stream-sort", %{"key" => key}, state) when key in ~w(name score) do
    direction =
      SortOrder.next_direction(state.streamed_sort_by, state.streamed_sort_direction, key)

    %{state | streamed_sort_by: key, streamed_sort_direction: direction}
  end

  def handle_event("example:stream-select", %{"id" => id}, state),
    do: %{state | streamed_selected: id}

  def handle_event("example:stream-fill", %{"filled" => filled}, state),
    do: %{state | streamed_filled: filled == "true"}

  def handle_event(_event, _params, state), do: state

  # The streamed table's rows, sorted, as the catalogue streams them. Each
  # carries whether it is selected, so a change of selection changes the
  # items and the catalogue streams them again: a stream redraws only the
  # rows it is given.
  @impl true
  def streams(state) do
    rows =
      if state.streamed_filled do
        key = if state.streamed_sort_by == "score", do: & &1.score, else: & &1.name
        direction = if state.streamed_sort_direction == "desc", do: :desc, else: :asc

        Records.all()
        |> Enum.take(6)
        |> Enum.sort_by(&{key.(&1), &1.id}, direction)
        |> Enum.map(&Map.put(&1, :selected, &1.id == state.streamed_selected))
      else
        []
      end

    [example_stream_records: rows]
  end

  attr(:state, :map, required: true)
  # A catalogue whose examples module does not pass on streams/1 gives no
  # stream; the table then takes the same rows as a list.
  attr(:streams, :map, default: %{})

  defp data_table_demo(assigns) do
    ~H"""
    <Organisms.data_table
      id="example-table"
      density="compact"
      rows={@state.records.rows}
      caption="Synthetic records"
      sort_by={@state.sort_by}
      sort_direction={@state.sort_direction}
      sort_event="record_sort"
      select_event="record_select"
      selected_id={@state.selected_id}
      inspector_id="example-details"
    >
      <:col :let={row} label="Name" sort_key="name" row_label>
        {row.name}{" "}<small>{row.group}</small>
      </:col>
      <:col :let={row} label="Score" numeric sort_key="score">{row.score}</:col>
    </Organisms.data_table>
    <Organisms.inspector id="example-details" title="Selected record">
      <RecordBrowser.details state={@state} />
    </Organisms.inspector>
    <Organisms.data_table id="example-empty-table" rows={[]} caption="Empty records">
      <:col label="Name" />
    </Organisms.data_table>
    <h3>Default density</h3>
    <Organisms.data_table
      id="example-table-default"
      rows={Enum.take(@state.records.rows, 3)}
      caption="Default density records"
    >
      <:col :let={row} label="Identifier">{row.id}</:col>
      <:col :let={row} label="Name" row_label>{row.name}{" "}<small>{row.group}</small></:col>
      <:col :let={row} label="Score" numeric>{row.score}</:col>
    </Organisms.data_table>
    <h3>Rows from a stream</h3>
    <Layouts.cluster>
      <Atoms.button
        id="example-stream-remove"
        variant="secondary"
        phx-click="example:stream-fill"
        phx-value-filled="false"
      >
        Remove every row
      </Atoms.button>
      <Atoms.button
        id="example-stream-restore"
        variant="secondary"
        phx-click="example:stream-fill"
        phx-value-filled="true"
      >
        Put the rows back
      </Atoms.button>
    </Layouts.cluster>
    <Organisms.data_table
      id="example-stream-table"
      density="compact"
      rows={@streams[:example_stream_records] || streams(@state)[:example_stream_records]}
      caption="Streamed records"
      sort_by={@state.streamed_sort_by}
      sort_direction={@state.streamed_sort_direction}
      sort_event="example:stream-sort"
      select_event="example:stream-select"
      selected_id={@state.streamed_selected}
      inspector_id="example-stream-details"
    >
      <:col :let={row} label="Name" sort_key="name" row_label>{row.name}</:col>
      <:col :let={row} label="Score" numeric sort_key="score">{row.score}</:col>
    </Organisms.data_table>
    <Organisms.inspector id="example-stream-details" title="Selected streamed record">
      <p>{@state.streamed_selected}</p>
    </Organisms.inspector>
    """
  end
end
