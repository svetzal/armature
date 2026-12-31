defmodule Armature.Components.Organisms.DataTableTest do
  use Armature.ComponentsCase, async: true
  alias Armature.Components.Atoms
  alias Armature.Components.Organisms

  describe "data_table sorting" do
    test "marks only the heading sorted by sort_by with aria-sort" do
      for sort_by <- ~w(name score), direction <- ~w(asc desc) do
        doc = sortable_records_document(sort_by, direction)
        [inactive] = ~w(name score) -- [sort_by]

        assert present?(doc, "th[aria-sort] button[phx-value-key=#{sort_by}]")
        assert present?(doc, "th:not([aria-sort]) button[phx-value-key=#{inactive}]")
        refute present?(doc, "th[aria-sort] button[phx-value-key=#{inactive}]")
        assert length(LazyHTML.to_tree(LazyHTML.query(doc, "th[aria-sort]"))) == 1
      end
    end

    test "reports ascending or descending on the sorted heading" do
      for sort_by <- ~w(name score),
          {direction, aria_sort} <- [{"asc", "ascending"}, {"desc", "descending"}] do
        doc = sortable_records_document(sort_by, direction)
        assert attribute(doc, "th[aria-sort]", "aria-sort") == aria_sort
      end
    end

    test "an unsorted heading shows the both-ways glyph" do
      doc = sortable_records_document("name", "asc")

      assert present?(doc, "button[phx-value-key=score] .armature-icon path[d='M17 20V4']")
    end

    test "an ascending heading shows the up glyph" do
      doc = sortable_records_document("name", "asc")

      assert present?(doc, "th[aria-sort] .armature-icon path[d='m5 12 7-7 7 7']")
    end

    test "a descending heading shows the down glyph" do
      doc = sortable_records_document("name", "desc")

      assert present?(doc, "th[aria-sort] .armature-icon path[d='m19 12-7 7-7-7']")
    end

    test "sort buttons are named after their column" do
      for sort_by <- ~w(name score), direction <- ~w(asc desc) do
        doc = sortable_records_document(sort_by, direction)

        assert present?(
                 doc,
                 "th button[type=button][phx-value-key=name][aria-label='Sort by Name']"
               )

        assert present?(
                 doc,
                 "th button[type=button][phx-value-key=score][aria-label='Sort by Score']"
               )
      end
    end

    test "sort buttons take their name from sort_label" do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.data_table
            id="ordered"
            rows={[%{id: "R-1", name: "Example"}]}
            caption="Example records"
            sort_event="order"
            sort_label={&("Order by " <> &1)}
          >
            <:col :let={row} label="Name" sort_key="name">{row.name}</:col>
          </Organisms.data_table>
          """
        end)

      assert present?(doc, "th button[phx-value-key=name][aria-label='Order by Name']")
    end

    test "sort buttons send the sort event with the column key" do
      for sort_by <- ~w(name score), direction <- ~w(asc desc) do
        doc = sortable_records_document(sort_by, direction)

        assert present?(doc, "th button[phx-click=order][phx-value-key=name]")
        assert present?(doc, "th button[phx-click=order][phx-value-key=score]")
      end
    end
  end

  describe "data_table selection" do
    setup do
      %{doc: sortable_records_document("name", "asc")}
    end

    test "labels the caption", %{doc: doc} do
      assert text(doc, "table caption") == "Example records"
    end

    test "names its scroll region after the caption", %{doc: doc} do
      assert present?(doc, "#records-scroll[role=region][aria-label='Example records']")
    end

    test "leaves the tab stop to the grid rather than its scroll region", %{doc: doc} do
      refute present?(doc, "#records-scroll[tabindex]")
    end

    test "is a grid named by its caption", %{doc: doc} do
      assert present?(doc, "table#records[role=grid][aria-labelledby=records-caption]")
      assert text(doc, "caption#records-caption") == "Example records"
    end

    test "takes its keyboard model from the grid hook", %{doc: doc} do
      assert present?(doc, "table#records[phx-hook=ArmatureGrid]")
    end

    test "makes plain cells focusable for the grid hook", %{doc: doc} do
      assert attribute(doc, "#records-R-1 td.armature-numeric", "tabindex") == "-1"
    end

    test "leaves cells holding only a button to the button", %{doc: doc} do
      refute present?(doc, "#records-R-1 td:first-child[tabindex], thead th[tabindex]")
    end

    test "renders one column header per column with scope col", %{doc: doc} do
      assert length(LazyHTML.to_tree(LazyHTML.query(doc, "th[scope=col]"))) == 2
      assert doc |> LazyHTML.query("thead th") |> Enum.count() == 2
    end

    test "marks numeric columns throughout", %{doc: doc} do
      assert present?(doc, "th.armature-numeric button[phx-value-key=score]")
      assert present?(doc, "td.armature-numeric")
    end

    test "marks the selected row selected", %{doc: doc} do
      assert present?(doc, "tr#records-R-1[aria-selected=true]")
    end

    test "sends the select event from the row label", %{doc: doc} do
      assert present?(doc, "#records-R-1 button[phx-click=choose][phx-value-id=R-1]")
    end

    test "leaves selection state to the row rather than its label", %{doc: doc} do
      refute present?(doc, "tbody button[aria-pressed]")
    end

    test "points the row label at the inspector", %{doc: doc} do
      assert present?(doc, "button[phx-value-id=R-1][aria-controls=details]")
    end

    test "marks other rows unselected", %{doc: doc} do
      assert present?(doc, "tr#records-R-2[aria-selected=false]")
    end

    test "names the row button by its visible text", %{doc: doc} do
      assert text(doc, "#records-R-1 button") == "Example"
      refute present?(doc, "tbody button[aria-label]")
    end

    test "renders one selection button per row", %{doc: doc} do
      assert doc |> LazyHTML.query("#records-R-1 td") |> Enum.count() == 2
      assert doc |> LazyHTML.query("#records-R-1 button") |> Enum.count() == 1
    end

    test "makes the whole row clickable for selection", %{doc: doc} do
      assert present?(doc, "#records-R-1.armature-clickable-row[phx-click=choose]")
    end

    test "inspector is labelled by its heading", %{doc: doc} do
      assert present?(doc, "aside#details[aria-labelledby=details-heading]")
      assert text(doc, "#details-heading") == "Record details"
    end

    test "inspector is not a live region", %{doc: doc} do
      refute present?(doc, "aside[aria-live], aside[role=status]")
    end
  end

  describe "selectable table validation" do
    test "rejects a missing row label" do
      assert_raise ArgumentError, "selectable tables require exactly one row_label column", fn ->
        invalid_selectable_table_document([])
      end
    end

    test "rejects two row labels" do
      assert_raise ArgumentError, "selectable tables require exactly one row_label column", fn ->
        invalid_selectable_table_document([%{row_label: true}, %{row_label: true}])
      end
    end

    test "rejects an interactive column alongside selection" do
      assert_raise ArgumentError, ~r/selectable rows allow only the row-label button/, fn ->
        document(fn assigns ->
          ~H"""
          <Organisms.data_table
            id="actions"
            rows={[%{id: "R-1"}]}
            caption="Records"
            select_event="choose"
            inspector_id="details"
          >
            <:col :let={row} label="Identifier" row_label>{row.id}</:col>
            <:col label="Actions" interactive><Atoms.link href="/record">Open</Atoms.link></:col>
          </Organisms.data_table>
          """
        end)
      end
    end
  end

  test "tables without selection render rows that have no identifier" do
    doc =
      document(fn assigns ->
        ~H"""
        <Organisms.data_table
          id="totals"
          rows={[%{name: "First", total: 3}, %{name: "Second", total: 5}, [name: "Third", total: 8]]}
          caption="Totals"
        >
          <:col :let={row} label="Name">{row[:name]}</:col>
          <:col :let={row} label="Total" numeric>{row[:total]}</:col>
        </Organisms.data_table>
        """
      end)

    assert text(doc, "#totals-row-0 td:first-child") == "First"
    assert text(doc, "#totals-row-2 td:first-child") == "Third"
    assert doc |> LazyHTML.query("tbody tr") |> Enum.count() == 3
    refute present?(doc, "tr[phx-click], [phx-value-id]")
  end

  describe "row ids without selection" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.data_table id="by-id" rows={[%{id: "R-1"}]} caption="Records">
            <:col :let={row} label="Identifier">{row.id}</:col>
          </Organisms.data_table>
          <Organisms.data_table id="by-key" rows={[%{key: "K-1"}]} row_id={& &1.key} caption="Records">
            <:col :let={row} label="Key">{row.key}</:col>
          </Organisms.data_table>
          """
        end)

      %{doc: doc}
    end

    test "rows keep ids from their id field", %{doc: doc} do
      assert present?(doc, "tr#by-id-R-1")
    end

    test "rows take ids from row_id", %{doc: doc} do
      assert present?(doc, "tr#by-key-K-1")
    end
  end

  test "selectable tables need a row identifier" do
    assert_raise ArgumentError, ~r/selectable tables need a row identifier/, fn ->
      document(fn assigns ->
        ~H"""
        <Organisms.data_table
          id="unidentified"
          rows={[%{name: "First"}]}
          caption="Records"
          select_event="choose"
          inspector_id="details"
        >
          <:col :let={row} label="Name" row_label>{row.name}</:col>
        </Organisms.data_table>
        """
      end)
    end
  end

  test "selection requires an inspector destination" do
    assert_raise ArgumentError, "selection requires an existing inspector_id", fn ->
      document(&Organisms.data_table/1, %{
        id: "records",
        rows: [],
        caption: "Records",
        select_event: "select"
      })
    end
  end

  describe "a table people only read" do
    setup do
      %{doc: plain_table_document([%{id: "R-1", name: "Example"}])}
    end

    test "stays a plain table", %{doc: doc} do
      refute present?(doc, "table[role], table[phx-hook]")
    end

    test "makes no cell focusable", %{doc: doc} do
      refute present?(doc, "th[tabindex], td[tabindex]")
    end

    test "keeps its scroll region a tab stop for keyboard scrolling", %{doc: doc} do
      assert present?(doc, "#plain-scroll[tabindex='0'][role=region]")
    end

    test "marks no row selected", %{doc: doc} do
      refute present?(doc, "tr[aria-selected]")
    end
  end

  test "a table people only sort is a grid without row selection" do
    doc =
      document(fn assigns ->
        ~H"""
        <Organisms.data_table
          id="ordered"
          rows={[%{id: "R-1", name: "Example"}]}
          caption="Records"
          sort_event="order"
        >
          <:col :let={row} label="Name" sort_key="name">{row.name}</:col>
        </Organisms.data_table>
        """
      end)

    assert present?(doc, "table#ordered[role=grid][phx-hook=ArmatureGrid]")
    refute present?(doc, "tr[aria-selected]")
  end

  test "a sort event without sortable columns leaves a plain table" do
    doc =
      document(fn assigns ->
        ~H"""
        <Organisms.data_table
          id="unordered"
          rows={[%{id: "R-1", name: "Example"}]}
          caption="Records"
          sort_event="order"
        >
          <:col :let={row} label="Name">{row.name}</:col>
        </Organisms.data_table>
        """
      end)

    refute present?(doc, "table[role]")
  end

  test "tables without a sort event render no sort buttons" do
    for rows <- [[], [%{id: "R-1", name: "Example"}]] do
      refute present?(plain_table_document(rows), "button, th[aria-sort]")
    end
  end

  test "a hidden caption stays in the document for screen readers" do
    doc = plain_table_document([%{id: "R-1", name: "Example"}])

    assert present?(doc, "caption.armature-sr-only")
    assert present?(doc, "th[scope=col]")
  end

  test "empty tables explain the absence in words" do
    doc = plain_table_document([])

    refute present?(doc, "table")
    assert text(doc, "#plain-empty") == "No records to display."
  end

  describe "a table given empty content" do
    setup do
      table = fn rows ->
        document(
          fn assigns ->
            ~H"""
            <Organisms.data_table id="items" rows={@rows} caption="Items">
              <:col :let={row} label="Name">{row.name}</:col>
              <:empty>
                <p id="no-items">Add an item to begin.</p>
              </:empty>
            </Organisms.data_table>
            """
          end,
          %{rows: rows}
        )
      end

      %{empty: table.([]), filled: table.([%{id: "I-1", name: "Item"}])}
    end

    test "shows the empty content in its scroll region when there are no rows", %{empty: doc} do
      assert text(doc, "#items-scroll > #no-items") == "Add an item to begin."
    end

    test "replaces the empty words with the empty content", %{empty: doc} do
      refute present?(doc, "#items-empty")
    end

    test "hides the empty content when there are rows", %{filled: doc} do
      refute present?(doc, "#no-items")
    end
  end

  describe "a table given a stream" do
    setup do
      rows = [%{id: "R-1", name: "First"}, %{id: "R-2", name: "Second"}]
      %{doc: stream_table_document(rows), empty: stream_table_document([])}
    end

    test "fills its body through phx-update", %{doc: doc} do
      assert attribute(doc, "#streamed tbody#streamed-rows", "phx-update") == "stream"
    end

    test "rows keep the stream's DOM ids", %{doc: doc} do
      assert text(doc, "#streamed-rows > tr#records-R-2 > td:first-child") == "Second"
    end

    test "selection sends the record's id rather than the DOM id", %{doc: doc} do
      assert present?(doc, "tr#records-R-1[phx-value-id=R-1] button[phx-value-id=R-1]")
    end

    test "marks the selected record's row", %{doc: doc} do
      assert attribute(doc, "tr#records-R-1", "aria-selected") == "true"
      assert attribute(doc, "tr#records-R-2", "aria-selected") == "false"
    end

    # Only the browser knows whether rows remain.
    test "keeps the table when the stream starts empty", %{empty: doc} do
      assert present?(doc, "table#streamed")
    end

    test "marks the empty body with a hidden row the browser can match", %{empty: doc} do
      assert present?(doc, "#streamed-rows > tr#streamed-rows-empty[hidden]")
    end

    # The browser decides when to show them.
    test "carries its empty words while it has rows", %{doc: doc} do
      assert text(doc, "#streamed-scroll > .armature-table-stream-empty > #streamed-empty") ==
               "No records to display."
    end
  end

  test "a stream gives its empty slot in place of the empty words" do
    doc =
      document(fn assigns ->
        assigns = assign(assigns, :rows, record_stream([]))

        ~H"""
        <Organisms.data_table id="streamed" rows={@rows} caption="Records">
          <:col :let={row} label="Name">{row.name}</:col>
          <:empty>
            <p id="no-records">Add a record to begin.</p>
          </:empty>
        </Organisms.data_table>
        """
      end)

    assert present?(doc, ".armature-table-stream-empty > #no-records")
    refute present?(doc, "#streamed-empty")
  end

  test "tables render default density" do
    doc = density_document("default")

    assert present?(doc, "table#density[data-density=default]")
    assert text(doc, "#density td") == "R-001"
  end

  test "table density accepts compact" do
    doc = density_document("compact")

    assert present?(doc, "table#density[data-density=compact]")
    assert text(doc, "#density td") == "R-001"
  end

  defp sortable_records_document(sort_by, direction) do
    document(
      fn assigns ->
        ~H"""
        <Organisms.data_table
          id="records"
          rows={[%{id: "R-1", name: "Example", score: 12}, %{id: "R-2", name: "Other", score: 3}]}
          caption="Example records"
          sort_by={@sort_by}
          sort_direction={@direction}
          sort_event="order"
          select_event="choose"
          selected_id="R-1"
          inspector_id="details"
        >
          <:col :let={row} label="Name" sort_key="name" row_label>{row.name}</:col>
          <:col :let={row} label="Score" numeric sort_key="score">{row.score}</:col>
        </Organisms.data_table>
        <Organisms.inspector id="details" title="Record details">
          Supporting information
        </Organisms.inspector>
        """
      end,
      %{direction: direction, sort_by: sort_by}
    )
  end

  defp invalid_selectable_table_document(columns) do
    document(&Organisms.data_table/1, %{
      id: "invalid",
      rows: [],
      caption: "Records",
      select_event: "choose",
      inspector_id: "details",
      col: columns
    })
  end

  defp plain_table_document(rows) do
    document(
      fn assigns ->
        ~H"""
        <Organisms.data_table id="plain" rows={@rows} caption="Records" caption_hidden>
          <:col :let={row} label="Name" sort_key="name" row_label>{row.name}</:col>
        </Organisms.data_table>
        """
      end,
      %{rows: rows}
    )
  end

  defp record_stream(rows) do
    %Phoenix.LiveView.Socket{private: %{lifecycle: %Phoenix.LiveView.Lifecycle{}}}
    |> Phoenix.LiveView.stream(:records, rows)
    |> then(& &1.assigns.streams.records)
  end

  defp stream_table_document(rows) do
    document(
      fn assigns ->
        ~H"""
        <Organisms.data_table
          id="streamed"
          rows={@rows}
          caption="Records"
          sort_event="order"
          sort_by="name"
          select_event="choose"
          selected_id="R-1"
          inspector_id="details"
        >
          <:col :let={row} label="Name" sort_key="name" row_label>{row.name}</:col>
        </Organisms.data_table>
        """
      end,
      %{rows: record_stream(rows)}
    )
  end

  defp density_document(density) do
    document(
      fn assigns ->
        ~H"""
        <Organisms.data_table id="density" caption="Records" rows={[%{id: "R-001"}]} density={@density}>
          <:col :let={row} label="Identifier">{row.id}</:col>
        </Organisms.data_table>
        """
      end,
      %{density: density}
    )
  end
end
