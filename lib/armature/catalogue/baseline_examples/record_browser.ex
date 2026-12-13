defmodule Armature.Catalogue.BaselineExamples.RecordBrowser do
  @moduledoc false
  # The synthetic record scenario shared by the data table, table toolbar,
  # pagination and inspector demonstrations at several levels.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Catalogue.BaselineExamples.SortOrder
  alias Armature.Catalogue.Records
  alias Armature.Components.Molecules

  @impl true
  def examples, do: %{}

  @doc false
  def description,
    do:
      "Synthetic records in compact density with local search, sorting, paging and selection. State carries across examples."

  @impl true
  def init do
    selected = Enum.min_by(Records.all(), & &1.name)

    refresh(%{
      query: "",
      sort_by: "name",
      sort_direction: "asc",
      page: 1,
      page_size: 25,
      selected: selected,
      selected_id: selected.id,
      selection_label: "Selected #{selected.id}, #{selected.name}."
    })
  end

  @impl true
  def events, do: ~w(record_search record_sort record_page record_size record_select)

  @impl true
  def handle_event("record_search", %{"query" => query}, state),
    do: refresh(%{state | query: query, page: 1})

  def handle_event("record_sort", %{"key" => key}, state) when key in ~w(name score) do
    direction = SortOrder.next_direction(state.sort_by, state.sort_direction, key)
    refresh(%{state | sort_by: key, sort_direction: direction, page: 1})
  end

  def handle_event("record_page", %{"page" => page}, state) do
    case Integer.parse(page) do
      {number, ""} -> refresh(%{state | page: number})
      _ -> state
    end
  end

  def handle_event("record_size", %{"page_size" => size}, state) when size in ~w(10 25 50),
    do: refresh(%{state | page_size: String.to_integer(size), page: 1})

  def handle_event("record_select", %{"id" => id}, state) do
    case Enum.find(Records.all(), &(&1.id == id)) do
      nil ->
        state

      record ->
        %{
          state
          | selected: record,
            selected_id: id,
            selection_label: "Selected #{id}, #{record.name}."
        }
    end
  end

  def handle_event(_event, _params, state), do: state

  attr(:state, :map, required: true)
  attr(:rows, :list, default: nil)

  @doc false
  def details(assigns) do
    assigns = assign(assigns, :rows, assigns.rows || assigns.state.records.rows)

    ~H"""
    <%= if @state.selected do %>
      <Molecules.record_header
        id="example-selected-record"
        title={@state.selected.name}
        context={@state.selected.id}
        status="Available"
      />
      <Molecules.facts>
        <:fact label="Group">{@state.selected.group}</:fact>
        <:fact label="Score">{@state.selected.score}</:fact>
      </Molecules.facts>
      <p :if={!Enum.any?(@rows, &(&1.id == @state.selected_id))}>
        The selected record is outside the current results.
      </p>
    <% else %>
      <p>Select a record to see its details.</p>
    <% end %>
    """
  end

  defp refresh(state) do
    records = Records.page(state)
    listed = state.query |> Records.matching() |> Enum.sort_by(&{&1.name, &1.id})
    Map.merge(state, %{records: records, page: records.page, listed: listed})
  end
end
