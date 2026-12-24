defmodule Armature.Components.OrganismsTest do
  use Armature.ComponentsCase, async: true
  alias Armature.Components.Atoms
  alias Armature.Components.Molecules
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

  describe "side_nav given a mark" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.side_nav id="linked-mark" title="Library" home_patch="/index" items={[]}>
            <:mark><svg id="linked-art" viewBox="0 0 2 5"><path d="M1 0 2 5H0Z" /></svg></:mark>
          </Organisms.side_nav>
          <Organisms.side_nav id="plain-mark" title="Library" items={[]}>
            <:mark><svg id="plain-art" viewBox="0 0 2 5"><path d="M1 0 2 5H0Z" /></svg></:mark>
          </Organisms.side_nav>
          <Organisms.side_nav id="untitled-mark" subtitle="Examples" items={[]}>
            <:mark><svg id="untitled-art" viewBox="0 0 2 5"><path d="M1 0 2 5H0Z" /></svg></:mark>
          </Organisms.side_nav>
          """
        end)

      %{doc: doc}
    end

    test "renders the mark before the title inside the home link", %{doc: doc} do
      assert [{"span", attributes, _}, title] =
               children(doc, "#linked-mark .armature-side-nav-brand > a")

      assert {"class", "armature-side-nav-mark"} in attributes
      assert String.trim(title) == "Library"
    end

    test "renders the mark before the title when the brand is not a link", %{doc: doc} do
      assert [{"span", attributes, _}, title] =
               children(doc, "#plain-mark .armature-side-nav-brand > span")

      assert {"class", "armature-side-nav-mark"} in attributes
      assert String.trim(title) == "Library"
    end

    test "renders the caller's mark content", %{doc: doc} do
      assert present?(doc, "#linked-mark .armature-side-nav-mark > svg#linked-art")
    end

    test "hides the decorative mark from assistive technology", %{doc: doc} do
      assert present?(doc, "#linked-mark .armature-side-nav-mark[aria-hidden=true]")
      assert present?(doc, "#plain-mark .armature-side-nav-mark[aria-hidden=true]")
    end

    test "keeps the title as the home link's accessible name", %{doc: doc} do
      assert attribute(doc, "#linked-mark .armature-side-nav-brand > a", "aria-label") ==
               "Library home"
    end

    test "renders no mark without a title", %{doc: doc} do
      refute present?(doc, "#untitled-art")
    end

    test "the home link reads a supplied home_label" do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.side_nav
            id="named-home"
            title="Library"
            home_patch="/"
            home_label="Library start page"
            items={[]}
          />
          """
        end)

      assert attribute(doc, "#named-home .armature-side-nav-brand > a", "aria-label") ==
               "Library start page"
    end
  end

  describe "dialog" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.dialog
            id="rename"
            open
            title="Rename Birch"
            on_close="close_rename"
            initial_focus="rename-name"
            return_focus="trees-heading"
          >
            <p>Choose a new name.</p>
            <:actions><Atoms.button id="rename-save">Save</Atoms.button></:actions>
          </Organisms.dialog>
          <Organisms.dialog id="plain" title="About" on_close="close_about">
            <p>Version 1.</p>
          </Organisms.dialog>
          """
        end)

      %{doc: doc}
    end

    test "is a modal native dialog driven by its hook", %{doc: doc} do
      assert present?(doc, "dialog#rename[phx-hook=ArmatureDialog][data-armature-modal=true]")
      refute present?(doc, "dialog#rename.armature-sheet")
      refute present?(doc, "dialog[role]")
    end

    test "is named by its title", %{doc: doc} do
      assert text(doc, "#rename .armature-dialog-header h2#rename-title") == "Rename Birch"
      assert present?(doc, "dialog#rename[aria-labelledby=rename-title]")
    end

    test "tells the hook whether it is open", %{doc: doc} do
      assert present?(doc, "dialog#rename[data-armature-open=true]")
      assert present?(doc, "dialog#plain[data-armature-open=false]")
    end

    test "leaves out the native open attribute", %{doc: doc} do
      refute present?(doc, "dialog[open]")
    end

    test "has a named Close button in its title bar that sends on_close", %{doc: doc} do
      assert present?(
               doc,
               "#rename .armature-dialog-header button#rename-close[data-armature-dismiss][phx-click=close_rename]"
             )

      assert text(doc, "#rename-close .armature-sr-only") == "Close"
    end

    test "renders its content", %{doc: doc} do
      assert text(doc, "#rename .armature-dialog-body") == "Choose a new name."
    end

    test "renders its actions", %{doc: doc} do
      assert present?(doc, "#rename .armature-dialog-actions button#rename-save")
    end

    test "renders no actions bar without actions", %{doc: doc} do
      refute present?(doc, "#plain .armature-dialog-actions")
    end

    test "names its initial focus for the hook", %{doc: doc} do
      assert present?(doc, "dialog#rename[data-armature-initial-focus=rename-name]")
    end

    test "names no initial focus when given none", %{doc: doc} do
      refute present?(doc, "dialog#plain[data-armature-initial-focus]")
    end

    test "names its return focus for the hook", %{doc: doc} do
      assert present?(doc, "dialog#rename[data-armature-return-focus=trees-heading]")
    end
  end

  describe "sheet" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.sheet id="filters" open title="Filters" on_close="close_filters">
            <p>Choose the groups to show.</p>
          </Organisms.sheet>
          <Organisms.sheet id="photo" modal={false} title="van.jpg" on_close="close_photo">
            <p>The van outside a job.</p>
          </Organisms.sheet>
          """
        end)

      %{doc: doc}
    end

    test "is a dialog anchored to the edge", %{doc: doc} do
      assert present?(
               doc,
               "dialog#filters.armature-dialog.armature-sheet[phx-hook=ArmatureDialog]"
             )
    end

    test "is modal by default", %{doc: doc} do
      assert present?(doc, "dialog#filters[data-armature-modal=true]")
    end

    test "can be non-modal", %{doc: doc} do
      assert present?(doc, "dialog#photo.armature-sheet[data-armature-modal=false]")
    end

    test "is named by the title in its title bar", %{doc: doc} do
      assert present?(doc, "dialog#photo[aria-labelledby=photo-title]")
      assert text(doc, "#photo .armature-dialog-header h2#photo-title") == "van.jpg"
    end

    test "has a Close button that sends on_close", %{doc: doc} do
      assert present?(doc, "#photo-close[data-armature-dismiss][phx-click=close_photo]")
    end

    test "renders its content", %{doc: doc} do
      assert text(doc, "#photo .armature-dialog-body") == "The van outside a job."
    end

    test "tells the hook whether it is open", %{doc: doc} do
      assert present?(doc, "dialog#filters[data-armature-open=true]")
      assert present?(doc, "dialog#photo[data-armature-open=false]")
    end
  end

  describe "calendar" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.calendar
            id="cal"
            month={~D[2027-03-18]}
            today={~D[2027-03-18]}
            selected={~D[2027-03-09]}
            min={~D[2027-03-05]}
            max={~D[2027-06-20]}
            event="choose"
            navigate_event="month"
          />
          <Organisms.calendar
            id="plain"
            month={~D[2027-04-01]}
            today={~D[2027-03-18]}
            week_start={1}
            navigate_event="month"
            previous_label="Mois précédent"
          />
          <Organisms.calendar
            id="late"
            month={~D[2027-09-01]}
            today={~D[2027-03-18]}
            min={~D[2027-03-05]}
            max={~D[2027-06-20]}
            navigate_event="month"
          />
          """
        end)

      %{doc: doc}
    end

    test "carries its navigate event to the calendar hook", %{doc: doc} do
      assert present?(doc, "#cal[phx-hook=ArmatureCalendar][data-navigate-event=month]")
    end

    test "is a grid named by the month heading", %{doc: doc} do
      assert present?(doc, "table#cal-grid[role=grid][aria-labelledby=cal-heading]")
    end

    test "shows the month in a heading that is a polite live region", %{doc: doc} do
      assert text(doc, "h2#cal-heading[aria-live=polite]") == "March 2027"
    end

    test "a weekday's column header carries its full name", %{doc: doc} do
      assert present?(doc, "#cal-grid thead th:first-child[scope=col][abbr=Sunday]")
    end

    test "the week starts on Sunday by default", %{doc: doc} do
      assert text(doc, "#cal-grid thead th:first-child") == "Su"
    end

    test "the week starts on the day week_start names", %{doc: doc} do
      assert text(doc, "#plain-grid thead th:first-child") == "Mo"
    end

    test "makes the selected day the Tab stop", %{doc: doc} do
      assert present?(
               doc,
               "#cal-grid [aria-selected=true] > [data-date='2027-03-09'][tabindex='0']"
             )
    end

    test "marks today as the current date without making it the Tab stop", %{doc: doc} do
      assert present?(doc, "#cal-grid [data-date='2027-03-18'][aria-current=date][tabindex='-1']")
    end

    test "disables a day before min", %{doc: doc} do
      assert present?(doc, "#cal-grid [data-date='2027-03-04'][aria-disabled=true]")
    end

    test "gives a disabled day no action", %{doc: doc} do
      refute present?(doc, "#cal-grid [data-date='2027-03-04'][phx-click]")
    end

    test "the day of min sends the event with its date", %{doc: doc} do
      assert present?(
               doc,
               "#cal-grid [data-date='2027-03-05'][phx-click=choose][phx-value-id=cal][phx-value-date='2027-03-05']"
             )
    end

    test "shows the adjacent months' days without buttons", %{doc: doc} do
      refute present?(doc, "#cal-grid [data-date='2027-02-28']")
      assert text(doc, "#cal-grid tbody tr:first-child td:first-child") == "28"
    end

    test "the previous-month button sends the month before", %{doc: doc} do
      assert present?(
               doc,
               "button#plain-previous[phx-click=month][phx-value-id=plain][phx-value-month='2027-03-01']"
             )
    end

    test "the next-month button sends the month after", %{doc: doc} do
      assert present?(doc, "button#cal-next[phx-click=month][phx-value-month='2027-04-01']")
    end

    test "the previous-month button reads a supplied previous_label", %{doc: doc} do
      assert present?(doc, "button#plain-previous[title='Mois précédent']")
    end

    test "the month buttons are enabled when the calendar has no bounds", %{doc: doc} do
      refute present?(doc, "#plain-previous[aria-disabled], #plain-next[aria-disabled]")
    end

    test "the previous-month button is disabled in the month of min", %{doc: doc} do
      assert present?(doc, "button#cal-previous[aria-disabled=true]")
    end

    test "a disabled previous-month button sends nothing", %{doc: doc} do
      refute present?(doc, "#cal-previous[phx-click], #cal-previous[phx-value-month]")
    end

    test "the next-month button stays enabled in the month of min", %{doc: doc} do
      refute present?(doc, "#cal-next[aria-disabled]")
    end

    test "a month past max shows the month of max", %{doc: doc} do
      assert text(doc, "#late-heading") == "June 2027"
    end

    test "carries its bounds to the hook", %{doc: doc} do
      assert present?(doc, "#late[data-min='2027-03-05'][data-max='2027-06-20']")
    end

    test "the next-month button is disabled in the month of max", %{doc: doc} do
      assert present?(doc, "button#late-next[aria-disabled=true]")
    end

    test "a disabled next-month button sends nothing", %{doc: doc} do
      refute present?(doc, "#late-next[phx-click]")
    end

    test "the previous-month button steps back from the month of max", %{doc: doc} do
      assert present?(doc, "button#late-previous[phx-value-month='2027-05-01']")
    end

    test "the days carry no action without an event", %{doc: doc} do
      refute present?(doc, "#plain-grid [data-date][phx-click]")
    end

    test "the first day is the Tab stop when neither the selected day nor today is in the month",
         %{doc: doc} do
      assert present?(doc, "#plain-grid [data-date='2027-04-01'][tabindex='0']")
    end
  end

  describe "combobox" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.combobox
            id="customer"
            name="customer_id"
            value="2"
            selected_label="Grace Hopper"
            label="Customer"
            hint="Search by name."
            errors={["Choose a customer."]}
            search_event="customer-search"
            options={[
              {"Ada Lovelace", "1", "ada@example.com"},
              {"Grace Hopper", "2"}
            ]}
          />
          <Organisms.combobox
            id="owner"
            name="owner_id"
            label="Owner"
            search_event="owner-search"
            options={[]}
            no_matches_text="Aucun résultat"
            clear_label="Effacer"
            results_text={fn count -> "#{count} trouvés" end}
          />
          """
        end)

      %{doc: doc}
    end

    test "the input is a combobox with list autocomplete that controls a listbox", %{doc: doc} do
      assert present?(
               doc,
               "input#customer[role=combobox][aria-autocomplete=list][aria-expanded=false][aria-controls=customer-listbox][autocomplete=off]"
             )
    end

    test "the input has no name to submit", %{doc: doc} do
      refute present?(doc, "input#customer[name]")
    end

    test "the input is labelled by its label", %{doc: doc} do
      assert text(doc, "label[for=customer]") == "Customer"
    end

    test "the input shows the chosen option's words", %{doc: doc} do
      assert present?(doc, "input#customer[value='Grace Hopper']")
    end

    test "the form submits the chosen option's value", %{doc: doc} do
      assert present?(doc, "input#customer-value[type=hidden][name=customer_id][value='2']")
    end

    test "the form submits an empty value when there is no choice", %{doc: doc} do
      assert present?(doc, "input#owner-value[type=hidden][name=owner_id][value='']")
    end

    test "is described by its hint before its errors", %{doc: doc} do
      assert present?(doc, "input#customer[aria-describedby='customer-hint customer-errors']")
    end

    test "is invalid only while it has errors", %{doc: doc} do
      assert present?(doc, "input#customer[aria-invalid=true]")
      refute present?(doc, "input#owner[aria-invalid]")
    end

    test "the popup is a listbox named by the label", %{doc: doc} do
      assert present?(
               doc,
               "#customer-popup[popover=manual] > ul#customer-listbox[role=listbox][aria-label=Customer]"
             )
    end

    test "a record is an unselected option that carries its value for the hook", %{doc: doc} do
      assert present?(
               doc,
               "li#customer-option-0[role=option][aria-selected=false][data-value='1'][data-label='Ada Lovelace']"
             )
    end

    test "an option is described by its detail", %{doc: doc} do
      assert present?(doc, "li#customer-option-0[aria-describedby=customer-option-0-detail]")
      assert text(doc, "#customer-option-0-detail") == "ada@example.com"
    end

    test "an option without a detail has no description", %{doc: doc} do
      refute present?(doc, "#customer-option-1[aria-describedby]")
    end

    test "a popup with options shows no empty words", %{doc: doc} do
      refute present?(doc, "#customer-popup .armature-combobox-empty")
    end

    test "a popup without options reads a supplied no_matches_text", %{doc: doc} do
      assert text(doc, "#owner-popup .armature-combobox-empty") == "Aucun résultat"
    end

    test "a popup without records renders no option", %{doc: doc} do
      refute present?(doc, "#owner-listbox [role=option]")
    end

    test "carries its search event to the combobox hook", %{doc: doc} do
      assert present?(
               doc,
               "#customer-combobox[phx-hook=ArmatureCombobox][data-search-event=customer-search]"
             )
    end

    test "the hook gets the count to announce", %{doc: doc} do
      assert present?(doc, "#customer-combobox[data-results='2 results']")
    end

    test "the hook gets the no-matches words to announce when there are no options", %{doc: doc} do
      assert present?(doc, "#owner-combobox[data-results='Aucun résultat']")
    end

    test "announces in a status the redraw leaves alone", %{doc: doc} do
      assert present?(doc, "#customer-status[role=status][phx-update=ignore]")
    end

    test "the count announced comes from results_text when one is given" do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.combobox
            id="team"
            name="team_id"
            label="Team"
            search_event="team-search"
            options={[{"Blue", "1"}, {"Green", "2"}]}
            results_text={fn count -> "#{count} trouvés" end}
          />
          """
        end)

      assert present?(doc, "#team-combobox[data-results='2 trouvés']")
    end

    test "the clear button is out of the Tab order", %{doc: doc} do
      assert present?(doc, "button#customer-clear[tabindex='-1']")
    end

    test "the clear button shows only while there is a choice", %{doc: doc} do
      assert present?(doc, "button#customer-clear:not([hidden])")
      assert present?(doc, "button#owner-clear[hidden]")
    end

    test "the clear button reads Clear by default", %{doc: doc} do
      assert text(doc, "#customer-clear") == "Clear"
    end

    test "the clear button reads a supplied clear_label", %{doc: doc} do
      assert text(doc, "#owner-clear") == "Effacer"
    end

    test "needs an id when no form field is given" do
      assert_raise ArgumentError, ~r/combobox requires an id/, fn ->
        document(fn assigns ->
          ~H"""
          <Organisms.combobox
            name="customer_id"
            label="Customer"
            search_event="customer-search"
            options={[]}
          />
          """
        end)
      end
    end
  end

  describe "tree_view" do
    setup do
      nodes = [
        %{
          key: "docs",
          label: "docs",
          children: [%{key: "guide", label: "guide.md"}, %{key: "readme", label: "README.md"}]
        },
        %{key: "lib", label: "lib", children: [%{key: "app", label: "app.ex"}]},
        %{key: "archive", label: "archive", children: :not_loaded},
        %{key: "scratch", label: "scratch", children: []},
        %{key: "mix", label: "mix.exs"}
      ]

      doc =
        document(fn assigns ->
          assigns = assign(assigns, :nodes, nodes)

          ~H"""
          <Organisms.tree_view
            id="files"
            label="Files"
            nodes={@nodes}
            expanded={["docs", "archive", "scratch"]}
            selected={["readme", "app"]}
            expand_event="files-expand"
            select_event="files-select"
          />
          <Organisms.tree_view
            id="regions"
            label="Regions"
            nodes={@nodes}
            multiple
            expanded={["archive", "scratch"]}
            expand_event="regions-expand"
            select_event="regions-select"
            loading_text="Chargement"
            empty_text="Vide"
          />
          <Organisms.tree_view
            id="nothing"
            label="Nothing"
            nodes={[]}
            expand_event="nothing-expand"
            select_event="nothing-select"
            no_items_text="Aucun élément"
          />
          """
        end)

      %{doc: doc}
    end

    test "a row indents its contents with one hidden spacer per level below the top",
         %{doc: doc} do
      spacers = fn key ->
        doc
        |> LazyHTML.query(
          "#files-node-#{key} > .armature-tree-row > .armature-tree-indent[aria-hidden=true]"
        )
        |> Enum.count()
      end

      assert spacers.("docs") == 0
      assert spacers.("readme") == 1
      assert text(doc, "#files-node-readme > .armature-tree-row") == "README.md"

      refute present?(
               doc,
               "#files-node-readme > .armature-tree-row > :not(.armature-tree-indent, .armature-tree-toggle, .armature-tree-words)"
             )

      assert doc
             |> LazyHTML.query("#files-node-scratch-empty > .armature-tree-indent")
             |> Enum.count() == 1

      assert text(doc, "#files-node-scratch-empty") == "Empty"
    end

    test "is a tree named by its label that carries its events to the hook", %{doc: doc} do
      assert present?(
               doc,
               "ul#files[role=tree][aria-label=Files][phx-hook=ArmatureTree][data-expand-event=files-expand][data-select-event=files-select]"
             )

      refute present?(doc, "#files[aria-multiselectable]")
      assert present?(doc, "#regions[role=tree][aria-multiselectable=true]")
    end

    test "each node is a treeitem named by its words", %{doc: doc} do
      assert present?(
               doc,
               "#files > li#files-node-docs[role=treeitem][aria-labelledby=files-node-docs-words]"
             )

      assert text(doc, "#files-node-docs-words") == "docs"
    end

    test "each node reports its place in the tree", %{doc: doc} do
      assert present?(
               doc,
               "#files > li#files-node-docs[aria-level='1'][aria-posinset='1'][aria-setsize='5']"
             )

      assert present?(
               doc,
               "#files-node-docs > ul[role=group] > li#files-node-readme[aria-level='2'][aria-posinset='2'][aria-setsize='2']"
             )
    end

    test "every node states whether it is selected", %{doc: doc} do
      assert attribute(doc, "#files-node-readme", "aria-selected") == "true"
      assert attribute(doc, "#files-node-docs", "aria-selected") == "false"
      assert attribute(doc, "#regions-node-docs", "aria-selected") == "false"
      refute present?(doc, "[role=treeitem]:not([aria-selected])")
    end

    test "a parent states whether it is expanded", %{doc: doc} do
      assert attribute(doc, "#files-node-docs", "aria-expanded") == "true"
      assert attribute(doc, "#files-node-lib", "aria-expanded") == "false"
    end

    test "an end node has no expanded state", %{doc: doc} do
      refute present?(doc, "#files-node-mix[aria-expanded]")
      refute present?(doc, "#files-node-readme[aria-expanded]")
    end

    # The app node is selected, which does not reveal it.
    test "a collapsed parent renders no children", %{doc: doc} do
      refute present?(doc, "#files-node-lib [role=group]")
      refute present?(doc, "#files-node-app")
    end

    test "an expanded parent is busy only while its children are not loaded", %{doc: doc} do
      assert present?(doc, "#files-node-archive[aria-busy=true]")
      refute present?(doc, "#files-node-docs[aria-busy]")
    end

    test "a busy parent is described by Loading", %{doc: doc} do
      assert present?(doc, "#files-node-archive[aria-describedby=files-node-archive-loading]")
      assert text(doc, "#files-node-archive-loading[hidden]") == "Loading"
    end

    test "a busy parent shows a spinner in place of its chevron", %{doc: doc} do
      assert present?(doc, "#files-node-archive .armature-tree-toggle .armature-spinner-ring")
      refute present?(doc, "#files-node-archive .armature-tree-toggle .armature-icon")
    end

    test "a busy parent reads a supplied loading_text", %{doc: doc} do
      assert text(doc, "#regions-node-archive-loading") == "Chargement"
    end

    test "an expanded parent with no children is described by Empty", %{doc: doc} do
      assert present?(doc, "#files-node-scratch[aria-describedby=files-node-scratch-empty]")
      assert text(doc, "p#files-node-scratch-empty.armature-tree-empty") == "Empty"
      refute present?(doc, "#files-node-scratch [role=group]")
      assert text(doc, "#regions-node-scratch-empty") == "Vide"
    end

    test "a parent shows its chevron", %{doc: doc} do
      assert present?(
               doc,
               "#files-node-lib > .armature-tree-row > .armature-tree-toggle[aria-hidden=true] .armature-icon"
             )
    end

    test "an end node keeps the chevron's space empty", %{doc: doc} do
      refute present?(doc, "#files-node-mix .armature-tree-toggle > *")
    end

    test "the Tab stop is the first visible selected node", %{doc: doc} do
      assert attribute(doc, "#files-node-readme", "tabindex") == "0"
      assert length(LazyHTML.to_tree(LazyHTML.query(doc, "#files [tabindex='0']"))) == 1
    end

    test "the Tab stop is the first node when none is selected", %{doc: doc} do
      assert attribute(doc, "#regions-node-docs", "tabindex") == "0"
      assert attribute(doc, "#regions-node-lib", "tabindex") == "-1"
    end

    test "a tree with no nodes shows its words in place of the tree", %{doc: doc} do
      refute present?(doc, "#nothing[role=tree]")
      assert text(doc, "p#nothing.armature-tree-none") == "Aucun élément"
    end
  end

  describe "tree_grid" do
    setup do
      nodes = [
        %{
          key: "docs",
          label: "docs",
          size: 3,
          children: [
            %{key: "guide", label: "guide.md", size: 1},
            %{key: "readme", label: "README.md", size: 2}
          ]
        },
        %{key: "lib", label: "lib", size: 4, children: [%{key: "app", label: "app.ex", size: 4}]},
        %{key: "archive", label: "archive", size: 0, children: :not_loaded},
        %{key: "scratch", label: "scratch", size: 0, children: []},
        %{key: "mix", label: "mix.exs", size: 5}
      ]

      doc =
        document(fn assigns ->
          assigns = assign(assigns, :nodes, nodes)

          ~H"""
          <Organisms.tree_grid
            id="files"
            caption="Files"
            nodes={@nodes}
            expanded={["docs", "archive", "scratch"]}
            selected="readme"
            expand_event="files-expand"
            select_event="files-select"
            sort_event="files-sort"
            sort_by="name"
          >
            <:col :let={node} label="Name" sort_key="name">{node.label}</:col>
            <:col :let={node} label="Size" numeric>{node.size}</:col>
          </Organisms.tree_grid>
          <Organisms.tree_grid
            id="others"
            caption="Others"
            nodes={@nodes}
            expanded={["archive", "scratch"]}
            expand_event="others-expand"
            select_event="others-select"
            loading_text="Chargement"
            empty_text="Vide"
          >
            <:col :let={node} label="Name">{node.label}</:col>
          </Organisms.tree_grid>
          <Organisms.tree_grid
            id="nothing"
            caption="Nothing"
            nodes={[]}
            expand_event="nothing-expand"
            select_event="nothing-select"
            empty_label="Aucun dossier."
          >
            <:col :let={node} label="Name">{node.label}</:col>
          </Organisms.tree_grid>
          """
        end)

      %{doc: doc}
    end

    test "is a treegrid named by its caption that carries its events to the hook", %{doc: doc} do
      assert present?(
               doc,
               "table#files[role=treegrid][aria-labelledby=files-caption][phx-hook=ArmatureTreegrid][data-expand-event=files-expand][data-select-event=files-select]"
             )

      assert text(doc, "#files-caption") == "Files"
    end

    test "each row reports its node's place in the tree", %{doc: doc} do
      assert present?(
               doc,
               "tr#files-row-docs[aria-level='1'][aria-posinset='1'][aria-setsize='5']"
             )

      assert present?(
               doc,
               "tr#files-row-readme[aria-level='2'][aria-posinset='2'][aria-setsize='2']"
             )
    end

    test "each row is named by its first cell", %{doc: doc} do
      assert present?(doc, "tr#files-row-docs[aria-labelledby=files-row-docs-words]")
      assert present?(doc, "tr#files-row-docs > th[scope=row]:first-child #files-row-docs-words")
      assert text(doc, "#files-row-docs-words") == "docs"
    end

    test "visible nodes are sibling rows in tree order", %{doc: doc} do
      keys = doc |> LazyHTML.query("#files tbody tr") |> LazyHTML.attribute("data-key")
      assert keys == ~w(docs guide readme lib archive scratch mix)
    end

    test "a collapsed parent renders no children", %{doc: doc} do
      refute present?(doc, "#files-row-app")
    end

    test "each level indents the first cell by one spacer", %{doc: doc} do
      refute present?(doc, "#files-row-docs .armature-treegrid-name > .armature-tree-indent")

      spacers =
        doc
        |> LazyHTML.query("#files-row-readme .armature-treegrid-name > .armature-tree-indent")
        |> LazyHTML.to_tree()

      assert length(spacers) == 1
    end

    test "a row states whether it is selected", %{doc: doc} do
      assert attribute(doc, "#files-row-readme", "aria-selected") == "true"
      assert attribute(doc, "#files-row-docs", "aria-selected") == "false"
    end

    test "the selected row has the selected style", %{doc: doc} do
      assert present?(doc, "#files-row-readme.armature-row-selected")
    end

    test "a parent row states whether it is expanded", %{doc: doc} do
      assert attribute(doc, "#files-row-docs", "aria-expanded") == "true"
      assert attribute(doc, "#files-row-lib", "aria-expanded") == "false"
    end

    test "an end row has no expanded state", %{doc: doc} do
      refute present?(doc, "#files-row-mix[aria-expanded]")
    end

    test "an expanded parent row whose children are not loaded is busy", %{doc: doc} do
      assert present?(doc, "#files-row-archive[aria-busy=true]")
    end

    test "a busy parent row is described by Loading", %{doc: doc} do
      assert present?(doc, "#files-row-archive[aria-describedby=files-row-archive-loading]")
      assert text(doc, "#files-row-archive-loading[hidden]") == "Loading"
    end

    test "a busy parent row shows a spinner", %{doc: doc} do
      assert present?(doc, "#files-row-archive .armature-spinner-ring")
    end

    test "an expanded parent row with no children is described by Empty", %{doc: doc} do
      assert present?(doc, "#files-row-scratch[aria-describedby=files-row-scratch-empty]")
      assert text(doc, "#files-row-scratch-empty") == "Empty"
    end

    test "a busy parent row reads a supplied loading_text", %{doc: doc} do
      assert text(doc, "#others-row-archive-loading") == "Chargement"
    end

    test "an empty parent row reads a supplied empty_text", %{doc: doc} do
      assert text(doc, "#others-row-scratch-empty") == "Vide"
    end

    test "the Tab stop is the selected row", %{doc: doc} do
      assert attribute(doc, "#files-row-readme", "tabindex") == "0"
      assert attribute(doc, "#files-row-docs", "tabindex") == "-1"
    end

    test "the Tab stop is the first row when none is selected", %{doc: doc} do
      assert attribute(doc, "#others-row-docs", "tabindex") == "0"
    end

    test "no body cell is a Tab stop", %{doc: doc} do
      refute present?(doc, "#files tbody :is(th, td)[tabindex='0']")
    end

    test "a sortable column has a button that sends the sort event", %{doc: doc} do
      assert present?(doc, "#files thead th button[phx-click=files-sort][phx-value-key=name]")
    end

    test "the sorted column states its direction", %{doc: doc} do
      assert present?(doc, "#files thead th[aria-sort=ascending] button[phx-value-key=name]")
    end

    test "an unsortable column's heading is focusable for the hook", %{doc: doc} do
      assert present?(doc, "#files thead th:not([aria-sort])[tabindex='-1'] span")
    end

    test "a treegrid with no nodes shows its empty words", %{doc: doc} do
      refute present?(doc, "table#nothing")
      assert text(doc, "#nothing-empty") == "Aucun dossier."
    end
  end

  describe "date_picker" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.date_picker
            id="due"
            name="due"
            value="2027-03-10"
            label="Due date"
            hint="In spring."
            min="2027-03-05"
            max="2027-06-20"
            today={~D[2027-03-18]}
            navigate_event="due-month"
          />
          <Organisms.date_picker
            id="start"
            name="start"
            value=""
            label="Start"
            today={~D[2027-03-18]}
            month={~D[2027-08-01]}
            navigate_event="start-month"
            picker_label="Pick a start"
          />
          """
        end)

      %{doc: doc}
    end

    test "takes its behaviour from the date picker hook", %{doc: doc} do
      assert present?(doc, "#due-picker[phx-hook=ArmatureDatePicker]")
    end

    test "keeps the native date input", %{doc: doc} do
      assert present?(doc, "input#due[type=date][name=due][value='2027-03-10']")
    end

    test "the input carries its bounds", %{doc: doc} do
      assert present?(doc, "input#due[min='2027-03-05'][max='2027-06-20']")
    end

    test "the input is described by its hint", %{doc: doc} do
      assert present?(doc, "input#due[aria-describedby=due-hint]")
    end

    test "the input is labelled by its label", %{doc: doc} do
      assert text(doc, "label[for=due]") == "Due date"
    end

    test "has a calendar button that controls a modal dialog popover", %{doc: doc} do
      assert present?(
               doc,
               "button#due-open[popovertarget=due-dialog][aria-haspopup=dialog][aria-expanded=false][aria-controls=due-dialog]"
             )

      assert present?(
               doc,
               "#due-dialog[popover=auto][role=dialog][aria-modal=true][aria-label='Choose date']"
             )

      assert present?(doc, "button#start-open[title='Pick a start']")
    end

    test "the calendar shows the input's month", %{doc: doc} do
      assert text(doc, "#due-calendar-heading") == "March 2027"
    end

    test "the calendar selects the input's date", %{doc: doc} do
      assert present?(doc, "#due-calendar [aria-selected=true] > [data-date='2027-03-10']")
    end

    test "the calendar disables a day before min", %{doc: doc} do
      assert present?(doc, "#due-calendar [data-date='2027-03-04'][aria-disabled=true]")
    end

    test "the calendar's days send no event", %{doc: doc} do
      refute present?(doc, "#due-calendar [data-date][phx-click]")
    end

    test "the calendar carries the navigate event", %{doc: doc} do
      assert present?(doc, "#due-calendar[data-navigate-event=due-month]")
    end

    test "shows the application's month when it names one", %{doc: doc} do
      assert text(doc, "#start-calendar-heading") == "August 2027"
    end

    test "needs an id when no form field is given" do
      assert_raise ArgumentError, ~r/date_picker requires an id/, fn ->
        document(fn assigns ->
          ~H"""
          <Organisms.date_picker
            name="due"
            label="Due date"
            today={~D[2027-03-18]}
            navigate_event="due-month"
          />
          """
        end)
      end
    end
  end

  describe "tabs" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.tabs id="beam" label="Runtime graph groups" selected="memory" event="beam-tab">
            <:tab key="summary" label="Summary">
              <p>Summary graphs</p>
            </:tab>
            <:tab key="memory" label="Memory">
              <p>Memory graphs</p>
            </:tab>
          </Organisms.tabs>
          <Organisms.tabs
            id="trees"
            label="Trees"
            selected="alder"
            event="tree"
            orientation="vertical"
          >
            <:tab key="alder" label="Alder">
              <p>Alder</p>
            </:tab>
          </Organisms.tabs>
          """
        end)

      %{doc: doc}
    end

    test "takes its keyboard model from the tabs hook", %{doc: doc} do
      assert present?(doc, "div#beam.armature-tabs[phx-hook=ArmatureTabs]")
    end

    test "is horizontal by default", %{doc: doc} do
      refute present?(doc, "#beam.armature-tabs-vertical")
      assert present?(doc, "#beam > [role=tablist][aria-orientation=horizontal]")
    end

    test "is a tab list named by its label", %{doc: doc} do
      assert present?(doc, "#beam > [role=tablist][aria-label='Runtime graph groups']")
    end

    test "each tab shows its label", %{doc: doc} do
      assert text(doc, "#beam-tab-summary") == "Summary"
      assert text(doc, "#beam-tab-memory") == "Memory"
    end

    test "the first slot is the first tab", %{doc: doc} do
      assert text(doc, "#beam [role=tab]:first-child") == "Summary"
    end

    test "selects the tab whose key is selected", %{doc: doc} do
      assert present?(doc, "#beam-tab-memory[aria-selected=true]")
      assert present?(doc, "#beam-tab-summary[aria-selected=false]")
    end

    test "each tab sends the event with its key", %{doc: doc} do
      assert present?(doc, "#beam-tab-summary[phx-click=beam-tab][phx-value-tab=summary]")
      assert present?(doc, "#beam-tab-memory[phx-click=beam-tab][phx-value-tab=memory]")
    end

    test "each tab controls a focusable panel named by the tab", %{doc: doc} do
      for key <- ~w(summary memory) do
        assert present?(doc, "#beam-tab-#{key}[aria-controls=beam-panel-#{key}]")

        assert present?(
                 doc,
                 "#beam-panel-#{key}[role=tabpanel][aria-labelledby=beam-tab-#{key}][tabindex='0']"
               )
      end
    end

    test "shows only the selected tab's panel", %{doc: doc} do
      assert present?(doc, "#beam-panel-memory:not([hidden])")
      assert present?(doc, "#beam-panel-summary[hidden]")
    end

    test "renders only the selected tab's content", %{doc: doc} do
      assert text(doc, "#beam-panel-memory") == "Memory graphs"
      assert text(doc, "#beam-panel-summary") == ""
    end

    test "can stand vertically", %{doc: doc} do
      assert present?(
               doc,
               "#trees.armature-tabs-vertical > [role=tablist][aria-orientation=vertical]"
             )
    end

    test "rejects a selected key that matches no tab" do
      assert_raise ArgumentError, ~s(tabs has no tab with the selected key "missing"), fn ->
        document(fn assigns ->
          ~H"""
          <Organisms.tabs id="beam" label="Groups" selected="missing" event="beam-tab">
            <:tab key="summary" label="Summary">Summary</:tab>
          </Organisms.tabs>
          """
        end)
      end
    end
  end

  describe "toast_group" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.toast_group
            id="toasts"
            flash={%{"info" => "Saved.", "error" => "Could not publish.", "notice" => "Hidden."}}
          />
          <Organisms.toast_group id="quiet" flash={%{}} clear_event="clear" />
          """
        end)

      %{doc: doc}
    end

    test "puts an error in the assertive region", %{doc: doc} do
      assert text(doc, "#toasts-alerts[role=alert] #toasts-error .armature-notice-body > div") ==
               "Could not publish."
    end

    test "puts an info toast in the polite region", %{doc: doc} do
      assert text(doc, "#toasts-statuses[role=status] #toasts-info .armature-notice") ==
               "Saved."
    end

    test "keeps both regions when there is nothing to show", %{doc: doc} do
      assert present?(doc, "#quiet-alerts[role=alert]")
      assert present?(doc, "#quiet-statuses[role=status]")
      refute present?(doc, "#quiet [data-armature-toast]")
    end

    test "ignores a flash key that is not a toast kind", %{doc: doc} do
      assert doc |> LazyHTML.query("#toasts [data-armature-toast]") |> Enum.count() == 2
    end

    test "gives an error the error tone", %{doc: doc} do
      assert present?(doc, "#toasts-error .armature-notice.armature-tone-error")
    end

    test "gives an info toast the neutral tone", %{doc: doc} do
      assert present?(doc, "#toasts-info .armature-notice.armature-tone-neutral")
    end

    test "orders the polite region from warning through success to info" do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.toast_group
            id="all"
            flash={%{"info" => "I", "success" => "S", "warning" => "W"}}
          />
          """
        end)

      kinds =
        doc
        |> LazyHTML.query("#all-statuses [data-armature-toast]")
        |> LazyHTML.attribute("data-armature-toast")

      assert kinds == ~w(warning success info)
    end

    test "marks only the error toast as staying until dismissed", %{doc: doc} do
      assert present?(doc, "#toasts-error[data-armature-sticky]")
      refute present?(doc, "#toasts-info[data-armature-sticky]")
    end

    test "names a dismiss button Dismiss", %{doc: doc} do
      assert text(doc, "#toasts-info-dismiss .armature-sr-only") == "Dismiss"
    end

    test "a dismiss button clears its flash key", %{doc: doc} do
      assert [["push", %{"event" => "lv:clear-flash", "value" => %{"key" => "info"}}], _hide] =
               doc |> attribute("#toasts-info-dismiss", "phx-click") |> JSON.decode!()
    end

    test "a dismiss button hides its toast", %{doc: doc} do
      assert [_push, ["hide", %{"to" => "#toasts-info"}]] =
               doc |> attribute("#toasts-info-dismiss", "phx-click") |> JSON.decode!()
    end

    test "sends the caller's clear event when given one" do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.toast_group id="custom" flash={%{"info" => "Saved."}} clear_event="clear" />
          """
        end)

      assert attribute(doc, "#custom-info-dismiss", "phx-click") =~ ~s("event":"clear")
      assert present?(doc, "#custom[data-armature-clear-event=clear]")
    end

    test "hides the connection toast until the connection is lost", %{doc: doc} do
      assert present?(doc, "#toasts-alerts #toasts-connection[hidden]")
      assert text(doc, "#toasts-connection .armature-notice-title") == "Connection lost"
      assert text(doc, "#toasts-connection .armature-notice-body > div") == "Reconnecting…"
      refute present?(doc, "#toasts-connection button")
    end

    test "carries the auto-dismiss time to its hook", %{doc: doc} do
      assert present?(doc, "#toasts[phx-hook=ArmatureToasts][data-armature-timeout='8000']")
    end
  end

  describe "action_menu" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.action_menu id="row" label="Actions for Example">
            <:item id="rename" group="Edit" event="rename" value={%{id: "R-1"}}>Rename</:item>
            <:item id="download" group="Edit" event="download" value={%{id: "R-1"}} disabled>
              Download
            </:item>
            <:item id="remove" group="Remove" tone="error" event="remove">Remove</:item>
          </Organisms.action_menu>
          <Organisms.action_menu id="sort" text="Sort">
            <:item event="sort">By name</:item>
          </Organisms.action_menu>
          """
        end)

      %{doc: doc}
    end

    test "takes its keyboard model from the menu hook", %{doc: doc} do
      assert present?(doc, "#row[phx-hook=ArmatureMenu]")
    end

    test "names an icon trigger by its label", %{doc: doc} do
      assert text(doc, "#row-trigger .armature-sr-only") == "Actions for Example"
    end

    test "shows a text trigger's words", %{doc: doc} do
      assert text(doc, "#sort-trigger") == "Sort"
    end

    test "a text trigger is named by its words alone", %{doc: doc} do
      refute present?(doc, "#sort-trigger[aria-label], #sort-trigger .armature-sr-only")
      assert present?(doc, "#sort-menu[aria-labelledby=sort-trigger]")
    end

    test "needs exactly one of label or text" do
      for attrs <- [%{}, %{label: "Sort records", text: "Sort"}] do
        assert_raise ArgumentError, fn ->
          document(
            fn assigns ->
              ~H"""
              <Organisms.action_menu id="bad" label={@attrs[:label]} text={@attrs[:text]}>
                <:item event="sort">By name</:item>
              </Organisms.action_menu>
              """
            end,
            %{attrs: attrs}
          )
        end
      end
    end

    test "the trigger says it opens a closed menu", %{doc: doc} do
      assert present?(
               doc,
               "#row-trigger[aria-haspopup=menu][aria-expanded=false][aria-controls=row-menu]"
             )
    end

    test "the trigger opens the menu as a popover", %{doc: doc} do
      assert present?(doc, "#row-trigger[popovertarget=row-menu]")
      assert present?(doc, "#row-menu[popover]")
    end

    test "the menu is named by its trigger", %{doc: doc} do
      assert present?(doc, "#row-menu[role=menu][aria-labelledby=row-trigger]")
    end

    test "each item is a menu item", %{doc: doc} do
      assert doc |> LazyHTML.query("#row-menu [role=menuitem]") |> Enum.count() == 3
    end

    test "an item sends its event with its values", %{doc: doc} do
      assert present?(doc, "#rename[phx-click=rename][phx-value-id=R-1]")
    end

    test "a disabled item sends nothing", %{doc: doc} do
      assert present?(doc, "#download[aria-disabled=true]")
      refute present?(doc, "#download[phx-click], #download[phx-value-id]")
    end

    test "groups items under their group name", %{doc: doc} do
      assert present?(doc, "[role=group][aria-label=Edit] #rename")
      assert present?(doc, "[role=group][aria-label=Remove] #remove")
    end

    test "separates one group from the next", %{doc: doc} do
      assert doc |> LazyHTML.query("#row-menu [role=separator]") |> Enum.count() == 1
    end

    test "marks a destructive item with the error tone", %{doc: doc} do
      assert present?(doc, "#remove.armature-menu-item-error")
    end

    test "an ungrouped menu has no group or separator", %{doc: doc} do
      refute present?(doc, "#sort-menu [role=group], #sort-menu [role=separator]")
    end
  end

  describe "grouped_nav" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.grouped_nav
            id="components"
            label="Components"
            event="choose"
            groups={[
              %{
                label: "Atoms",
                items: [
                  %{id: "button-link", label: "Button", patch: "/?node=button", current: true},
                  %{id: "link-link", label: "Link", href: "/?node=link", current: false}
                ]
              }
            ]}
          />
          """
        end)

      %{doc: doc}
    end

    test "marks the current link", %{doc: doc} do
      assert present?(doc, "nav[aria-label=Components] #button-link[aria-current=page]")
      refute present?(doc, "#link-link[aria-current]")
    end

    test "labels the native picker", %{doc: doc} do
      assert text(doc, "label[for=components-choice]") == "Components"
    end

    test "selects the current destination", %{doc: doc} do
      assert present?(
               doc,
               "#components-choice optgroup[label=Atoms] option[value='/?node=button'][selected]"
             )
    end

    test "the picker gets the select chevron wrapper", %{doc: doc} do
      assert present?(
               doc,
               "#components .armature-grouped-nav-picker .armature-select-wrap > select#components-choice"
             )
    end

    test "the picker form sends the choose event on submit", %{doc: doc} do
      assert present?(doc, "form[phx-submit=choose] select[name=destination]")
    end

    test "changing the picker sends nothing", %{doc: doc} do
      refute present?(doc, "#components-form[phx-change]")
    end

    test "the picker submits with a Go button", %{doc: doc} do
      assert text(doc, "#components-form button#components-go[type=submit]") == "Go"
    end

    test "Enter in the picker submits its form", %{doc: doc} do
      assert present?(doc, "select#components-choice[phx-key=Enter]")

      assert [["dispatch", %{"event" => "submit", "to" => "#components-form"}]] =
               doc |> attribute("#components-choice", "phx-keydown") |> JSON.decode!()
    end

    test "the picker is described by its hint", %{doc: doc} do
      assert present?(doc, "select[name=destination][aria-describedby=components-hint]")
      assert text(doc, "#components-hint") == "Choose a page, then Go."
    end

    test "the picker prompts for a destination by default", %{doc: doc} do
      assert text(doc, "#components-choice option[value='']") == "Choose a destination"
    end
  end

  describe "grouped_nav given its own words" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.grouped_nav
            id="pages"
            label="Pages"
            event="choose"
            groups={[]}
            prompt="Seite wählen"
            hint="Die Auswahl öffnet die Seite."
          />
          """
        end)

      %{doc: doc}
    end

    test "renders a supplied prompt", %{doc: doc} do
      assert text(doc, "#pages-choice option[value='']") == "Seite wählen"
    end

    test "renders a supplied hint", %{doc: doc} do
      assert text(doc, "#pages-hint") == "Die Auswahl öffnet die Seite."
    end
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

  describe "feed" do
    defp feed_document(attrs) do
      document(fn assigns ->
        assigns = assign(assigns, attrs)

        ~H"""
        <Organisms.feed
          id="activity"
          label="Activity"
          articles={@articles}
          more_before={@more_before}
          more_after={@more_after}
          loading={@loading}
          load_event="activity-load"
        >
          <:byline :let={entry}>{entry.who}</:byline>
          <:body :let={entry}>
            <p>{entry.what}</p>
          </:body>
        </Organisms.feed>
        """
      end)
    end

    @entries [
      %{key: "a", who: "Ada", what: "updated an invoice"},
      %{key: "b", who: "Alan", what: "closed a question"}
    ]

    defp feed_with(overrides),
      do:
        feed_document(
          Map.merge(
            %{articles: @entries, more_before: false, more_after: false, loading: nil},
            Map.new(overrides)
          )
        )

    test "carries its load event to the feed hook" do
      doc = feed_with([])

      assert attribute(doc, "#activity", "phx-hook") == "ArmatureFeed"
      assert attribute(doc, "#activity", "data-load-event") == "activity-load"
    end

    test "is a feed named by its label" do
      assert attribute(feed_with([]), "#activity-articles[role=feed]", "aria-label") == "Activity"
    end

    test "is not busy when nothing is loading" do
      refute present?(feed_with([]), "[role=feed][aria-busy]")
    end

    test "each article is a Tab stop" do
      assert present?(
               feed_with([]),
               "#activity-articles > article#activity-article-b[tabindex='0']"
             )
    end

    test "each article is labelled by its byline" do
      doc = feed_with([])

      article = "#activity-articles > article#activity-article-b[data-key=b]"
      assert attribute(doc, article, "aria-labelledby") == "activity-article-b-byline"
      assert text(doc, "#activity-article-b-byline") == "Alan"
    end

    test "each article is described by its body" do
      doc = feed_with([])

      article = "#activity-articles > article#activity-article-b[data-key=b]"
      assert attribute(doc, article, "aria-describedby") == "activity-article-b-body"
      assert text(doc, "#activity-article-b-body") == "closed a question"
    end

    test "each article has its position in the feed" do
      assert attribute(feed_with([]), "#activity-article-b", "aria-posinset") == "2"
    end

    test "each article has the feed's size" do
      assert attribute(feed_with([]), "#activity-article-b", "aria-setsize") == "2"
    end

    for more_end <- ~w(before after) do
      @tag more: [{:"more_#{more_end}", true}]
      test "the feed's size is unknown while more can load #{more_end}", %{more: more} do
        assert attribute(feed_with(more), "#activity-article-a", "aria-setsize") == "-1"
      end

      @tag more: [{:"more_#{more_end}", true}]
      test "tells the hook that more can load #{more_end}", %{more: more} do
        assert attribute(feed_with(more), "#activity", "data-more-#{unquote(more_end)}") == "true"
      end
    end

    test "loading makes the feed busy" do
      doc = feed_with(more_after: true, loading: "after")
      assert attribute(doc, "[role=feed]", "aria-busy") == "true"
    end

    test "loading more after shows Loading only below the articles" do
      doc = feed_with(more_after: true, loading: "after")
      assert text(doc, "#activity-loading-after [role=status]") == "Loading"
      refute present?(doc, "#activity-loading-before")
      assert present?(doc, "#activity-articles + #activity-loading-after")
    end

    test "loading more before shows its loading row only above the articles" do
      doc = feed_with(more_before: true, loading: "before")
      assert present?(doc, "#activity-loading-before + #activity-articles")
      refute present?(doc, "#activity-loading-after")
    end

    test "a feed without articles shows No items" do
      assert text(feed_with(articles: []), "#activity-empty") == "No items"
    end

    test "a feed without articles hides No items while more can load" do
      refute present?(feed_with(articles: [], more_after: true), "#activity-empty")
    end

    test "a feed with articles hides No items" do
      refute present?(feed_with([]), "#activity-empty")
    end

    test "the words are parameters" do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.feed
            id="quiet"
            label="Quiet"
            articles={[]}
            more_after
            loading="after"
            loading_text="Chargement"
          >
            <:byline :let={entry}>{entry.key}</:byline>
            <:body :let={entry}>{entry.key}</:body>
          </Organisms.feed>
          <Organisms.feed id="none" label="None" articles={[]} empty_text="Rien">
            <:byline :let={entry}>{entry.key}</:byline>
            <:body :let={entry}>{entry.key}</:body>
          </Organisms.feed>
          """
        end)

      assert text(doc, "#quiet-loading-after [role=status]") == "Chargement"
      assert text(doc, "#none-empty") == "Rien"
    end
  end

  describe "composer on a form field" do
    setup do
      form = Phoenix.Component.to_form(%{"text" => "Hello"}, as: :compose)

      doc =
        document(fn assigns ->
          assigns = assign(assigns, :form, form)

          ~H"""
          <Organisms.composer field={@form[:text]} label="Message to Ada" maxlength="8000" />
          """
        end)

      %{doc: doc}
    end

    test "the text area is labelled by its label", %{doc: doc} do
      assert text(doc, ".armature-composer label[for=compose_text]") == "Message to Ada"
    end

    test "the text area takes its keyboard model from the composer hook", %{doc: doc} do
      assert attribute(doc, "textarea#compose_text", "phx-hook") == "ArmatureComposer"
    end

    test "the text area takes its name from the field", %{doc: doc} do
      assert attribute(doc, "textarea#compose_text", "name") == "compose[text]"
    end

    test "the text area shows the field's value", %{doc: doc} do
      assert text(doc, "textarea#compose_text") == "Hello"
    end

    test "the text area takes a maxlength", %{doc: doc} do
      assert attribute(doc, "textarea#compose_text", "maxlength") == "8000"
    end

    test "the text area is described by the keyboard hint", %{doc: doc} do
      assert attribute(doc, "textarea#compose_text", "aria-describedby") == "compose_text-hint"
      assert text(doc, "#compose_text-hint") == "Enter sends. Shift+Enter starts a new line."
    end

    test "the send button submits the form", %{doc: doc} do
      assert present?(
               doc,
               ".armature-composer-actions > button#compose_text-send[type=submit]:not([disabled])"
             )
    end

    test "the send button reads Send", %{doc: doc} do
      assert text(doc, "#compose_text-send") == "Send"
    end
  end

  describe "composer given its options" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.composer
            id="box"
            name="text"
            label="Message"
            hint_text="Entrée envoie."
            send_text="Envoyer"
            send_disabled
            errors={["Too long."]}
          />
          """
        end)

      %{doc: doc}
    end

    test "reads a supplied hint_text", %{doc: doc} do
      assert text(doc, "#box-hint") == "Entrée envoie."
    end

    test "the send button reads a supplied send_text", %{doc: doc} do
      assert text(doc, "#box-send") == "Envoyer"
    end

    test "send_disabled disables the send button", %{doc: doc} do
      assert present?(doc, "#box-send[disabled]")
    end

    test "is described by its hint before its errors", %{doc: doc} do
      assert attribute(doc, "#box", "aria-describedby") == "box-hint box-errors"
    end

    test "is invalid when it has errors", %{doc: doc} do
      assert attribute(doc, "#box", "aria-invalid") == "true"
    end
  end

  describe "composer" do
    test "needs an id when no form field is given" do
      assert_raise ArgumentError, ~r/composer requires an id/, fn ->
        document(fn assigns ->
          ~H"""
          <Organisms.composer name="text" label="Message" />
          """
        end)
      end
    end
  end

  describe "reorderable_list" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.reorderable_list id="queues" label="Queue order" reorder_event="reorder">
            <:item id="q-inbox" label="Inbox">Inbox <em>12 open</em></:item>
            <:item id="q-invoices" label="Invoices">Invoices</:item>
          </Organisms.reorderable_list>
          <Organisms.reorderable_list
            id="worded"
            label="Ordre"
            reorder_event="reorder"
            move_text="Déplacer %{label}"
            hint_text="Espace pour saisir."
            picked_text="Saisi %{label}."
            moved_text="Déplacé %{label}."
            dropped_text="Déposé %{label}."
            cancelled_text="Annulé %{label}."
          >
            <:item id="w-one" label="Un">Un</:item>
          </Organisms.reorderable_list>
          """
        end)

      %{doc: doc}
    end

    test "is a list named by its label", %{doc: doc} do
      assert attribute(doc, "ol#queues-list[role=list]", "aria-label") == "Queue order"
    end

    test "is described by a visible hint", %{doc: doc} do
      assert attribute(doc, "#queues-list", "aria-describedby") == "queues-hint"
      assert text(doc, "p#queues-hint.armature-hint") =~ "To move an item, press Space or Enter"
    end

    test "each item is a list item with its position in the given order", %{doc: doc} do
      assert present?(doc, "#queues-list > li#q-inbox[data-armature-position='1']")
      assert present?(doc, "#queues-list > li#q-invoices[data-armature-position='2']")
    end

    test "each item carries its label for the hook", %{doc: doc} do
      assert present?(doc, "#queues-list > li#q-inbox[data-label=Inbox]")
      assert present?(doc, "#queues-list > li#q-invoices[data-label=Invoices]")
    end

    test "an item renders the caller's content", %{doc: doc} do
      assert text(doc, "#q-inbox .armature-reorderable-content em") == "12 open"
    end

    test "each item's move button is an unpressed toggle", %{doc: doc} do
      assert present?(
               doc,
               "#q-invoices > button#q-invoices-move[data-armature-move][aria-pressed=false]"
             )
    end

    test "each item's move button is named for it", %{doc: doc} do
      assert text(doc, "#q-invoices-move .armature-sr-only") == "Move Invoices"
    end

    test "each item's move button is described by the hint", %{doc: doc} do
      assert attribute(doc, "#q-invoices-move", "aria-describedby") == "queues-hint"
    end

    test "the move button's icon is decorative", %{doc: doc} do
      assert present?(doc, "#q-invoices-move .armature-icon[aria-hidden=true]")
    end

    test "carries its reorder event to the reorderable list hook", %{doc: doc} do
      assert attribute(doc, "#queues", "phx-hook") == "ArmatureReorderableList"
      assert attribute(doc, "#queues", "data-reorder-event") == "reorder"
    end

    test "carries the words that announce a move", %{doc: doc} do
      assert attribute(doc, "#queues", "data-moved") ==
               "Moved %{label} to position %{position} of %{count}."
    end

    test "carries the words that announce a cancelled move", %{doc: doc} do
      assert attribute(doc, "#queues", "data-cancelled") =~ "is back at position"
    end

    test "announces in a polite status the redraw leaves alone", %{doc: doc} do
      assert present?(
               doc,
               "#queues-status.armature-sr-only[role=status][aria-live=polite][phx-update=ignore]"
             )
    end

    test "every word is a parameter", %{doc: doc} do
      assert text(doc, "#w-one-move .armature-sr-only") == "Déplacer Un"
      assert text(doc, "#worded-hint") == "Espace pour saisir."
      assert attribute(doc, "#worded", "data-picked") == "Saisi %{label}."
      assert attribute(doc, "#worded", "data-moved") == "Déplacé %{label}."
      assert attribute(doc, "#worded", "data-dropped") == "Déposé %{label}."
      assert attribute(doc, "#worded", "data-cancelled") == "Annulé %{label}."
    end
  end

  describe "shared attributes" do
    test "every form field component declares the same field contract" do
      names = ~w(field id name value label errors translate_error)a
      contract = MapSet.new(declared_attrs(:field, names))
      assert MapSet.size(contract) == length(names)

      for component <- ~w(radio_group combobox composer date_picker)a do
        assert MapSet.new(declared_attrs(component, names)) == contract, "in #{component}"
      end
    end

    test "date_picker declares the shared calendar attributes as calendar does" do
      names =
        ~w(week_start month_names weekday_names weekday_abbreviations previous_label next_label)a

      declared = declared_attrs(:calendar, names)
      assert length(declared) == length(names)
      assert declared_attrs(:date_picker, names) == declared
    end

    test "sheet declares the dialog attributes as dialog does" do
      names = ~w(id open title on_close close_label initial_focus return_focus)a
      declared = declared_attrs(:dialog, names)
      assert length(declared) == length(names)
      assert declared_attrs(:sheet, names) == declared
    end
  end

  describe "drop_zone" do
    setup do
      upload =
        %Phoenix.LiveView.Socket{}
        |> Phoenix.LiveView.allow_upload(:documents, accept: ~w(.pdf), max_entries: 2)
        |> then(& &1.assigns.uploads.documents)

      doc =
        document(
          fn assigns ->
            ~H"""
            <Organisms.drop_zone id="documents" upload={@upload} hint="PDF, up to 2 MB." />
            <Organisms.drop_zone
              id="refused"
              upload={@upload}
              title="Drop the signed copy"
              or_text="ou"
              choose_text="Choose a file"
              errors={["Attach up to two files."]}
            />
            """
          end,
          %{upload: upload}
        )

      %{doc: doc, upload: upload}
    end

    test "is a group named by its title", %{doc: doc} do
      assert present?(doc, "#documents[role=group][aria-labelledby=documents-title]")
      assert text(doc, "#documents-title") == "Drop files here"
    end

    test "is described by its hint", %{doc: doc} do
      assert attribute(doc, "#documents", "aria-describedby") == "documents-hint"
      assert text(doc, "#documents-hint") == "PDF, up to 2 MB."
    end

    test "is the upload's drop target", %{doc: doc, upload: upload} do
      assert attribute(doc, "#documents", "phx-drop-target") == upload.ref
    end

    test "takes its behaviour from the drop zone hook", %{doc: doc} do
      assert attribute(doc, "#documents", "phx-hook") == "ArmatureDropZone"
    end

    test "the control is the upload's file input inside a label named Choose files", %{
      doc: doc,
      upload: upload
    } do
      selector = "#documents label.armature-button.armature-button-secondary"
      assert text(doc, selector) == "Choose files"

      assert present?(
               doc,
               "#{selector} > input[type=file][id='#{upload.ref}'].armature-sr-only[accept='.pdf'][multiple]"
             )

      assert attribute(doc, "#documents input[type=file]", "aria-describedby") == "documents-hint"
      refute present?(doc, "#documents input[aria-invalid]")
    end

    test "its hint uses the shared hint style", %{doc: doc} do
      assert text(doc, "p#documents-hint.armature-hint") == "PDF, up to 2 MB."
    end

    test "its errors use the shared error style", %{doc: doc} do
      assert text(doc, "#refused-errors.armature-errors > p") == "Attach up to two files."
    end

    test "errors describe the group", %{doc: doc} do
      assert attribute(doc, "#refused", "aria-describedby") == "refused-errors"
      assert text(doc, "#refused-errors") == "Attach up to two files."
    end

    test "errors describe the control", %{doc: doc} do
      assert attribute(doc, "#refused input[type=file]", "aria-describedby") == "refused-errors"
    end

    test "errors make the control invalid", %{doc: doc} do
      assert present?(doc, "#refused input[aria-invalid=true]")
    end

    test "every word is a parameter", %{doc: doc} do
      assert text(doc, "#refused-title") == "Drop the signed copy"
      assert text(doc, "#refused .armature-drop-zone-or") == "ou"
      assert text(doc, "#refused label") == "Choose a file"
    end

    test "the upload icon is decorative", %{doc: doc} do
      assert present?(doc, "#documents > .armature-icon[aria-hidden=true]")
    end
  end

  describe "attachments with ready files" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.attachments id="files" label="Files">
            <:file id="f1" name="a.pdf" kind="PDF" size="2 MB" href="/files/a.pdf" />
            <:file id="f2" name="b.pdf" />
          </Organisms.attachments>
          """
        end)

      %{doc: doc}
    end

    test "is a focusable group named by its label", %{doc: doc} do
      assert attribute(doc, "#files[role=group][tabindex='-1']", "aria-label") == "Files"
    end

    test "takes its behaviour from the attachments hook", %{doc: doc} do
      assert attribute(doc, "#files", "phx-hook") == "ArmatureAttachments"
    end

    test "holds its files in a list", %{doc: doc} do
      assert present?(doc, "#files > ul > li#f1")
    end

    test "a file with an href is named by a link", %{doc: doc} do
      assert attribute(doc, "#files > ul > li#f1 a#f1-name", "href") == "/files/a.pdf"
    end

    test "a file without an href is named by plain text", %{doc: doc} do
      assert text(doc, "#f2 span#f2-name") == "b.pdf"
      refute present?(doc, "#f2 a")
    end

    test "a file's details give its kind before its size", %{doc: doc} do
      assert text(doc, "#f1 .armature-attachment-details") =~ ~r/PDF\s+2 MB/
    end

    test "a file given no kind or size has no details", %{doc: doc} do
      refute present?(doc, "#f2 .armature-attachment-details")
    end

    test "a file has no button without a remove event", %{doc: doc} do
      refute present?(doc, "#f1 button")
    end

    test "a group with files shows no empty words", %{doc: doc} do
      refute present?(doc, "#files-empty")
    end

    test "a ready file shows an icon", %{doc: doc} do
      assert present?(doc, "#f1.armature-attachment-ready > .armature-icon")
    end
  end

  describe "attachments with unfinished files" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.attachments id="files" label="Files" uploading_text="Envoi de %{name}">
            <:file id="up" name="photo.jpg" state="uploading" progress={40} href="/never" />
            <:file id="busy" name="scan.pdf" state="uploading" />
            <:file id="bad" name="big.xlsx" state="error" error="Too large." href="/never" />
          </Organisms.attachments>
          """
        end)

      %{doc: doc}
    end

    test "an upload's progress is named by the uploading words", %{doc: doc} do
      assert text(doc, "#up-progress-label") == "Envoi de photo.jpg"
    end

    test "an upload's progress bar has its value", %{doc: doc} do
      assert attribute(doc, "#up-progress-bar", "value") == "40"
    end

    test "an upload without a known progress has no value", %{doc: doc} do
      refute present?(doc, "#busy-progress-bar[value]")
    end

    test "an upload has no link", %{doc: doc} do
      refute present?(doc, "#up a")
    end

    test "an upload has no name element beside its progress", %{doc: doc} do
      refute present?(doc, "#up-name")
    end

    test "a failed file has no link", %{doc: doc} do
      refute present?(doc, "#bad a")
    end

    test "a failed file keeps its name", %{doc: doc} do
      assert text(doc, "#bad-name") == "big.xlsx"
    end

    test "a failed file shows its error words", %{doc: doc} do
      assert text(doc, "#bad .armature-attachment-error-words") == "Too large."
    end

    test "a failed file has the error style", %{doc: doc} do
      assert present?(doc, "#bad.armature-attachment-error")
    end
  end

  describe "attachments without files" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.attachments id="files" label="Files" empty_text="Aucun fichier." />
          """
        end)

      %{doc: doc}
    end

    test "renders no list", %{doc: doc} do
      refute present?(doc, "#files ul")
    end

    test "shows its empty words", %{doc: doc} do
      assert text(doc, "#files > #files-empty") == "Aucun fichier."
    end
  end

  describe "attachments" do
    test "a remove event gives every file a remove button named by its words" do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.attachments
            id="files"
            label="Files"
            remove_event="drop"
            remove_text="Retirer %{name}"
          >
            <:file id="f1" name="a.pdf" href="/a" />
          </Organisms.attachments>
          """
        end)

      assert attribute(doc, "#f1-remove", "phx-click") == "drop"
      assert attribute(doc, "#f1-remove", "phx-value-id") == "f1"
      assert attribute(doc, "#f1-remove", "data-armature-attachment-control") == "remove"
      assert attribute(doc, "#f1-name", "data-armature-attachment-control") == "open"
      assert text(doc, "#f1-remove .armature-sr-only") == "Retirer a.pdf"
    end
  end

  describe "conversation with messages" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.conversation
            :let={message}
            id="chat"
            label="Messages"
            messages={[%{key: "a", text: "Hello"}, %{key: "b", text: "Hi"}]}
            row_id={&("chat-" <> &1.key)}
          >
            <Molecules.message from="Ada" body={message.text} />
          </Organisms.conversation>
          """
        end)

      %{doc: doc}
    end

    test "takes its behaviour from the conversation hook", %{doc: doc} do
      assert attribute(doc, "#chat", "phx-hook") == "ArmatureConversation"
    end

    test "is a focusable log named by its label", %{doc: doc} do
      assert attribute(doc, "#chat-log[role=log][tabindex='0']", "aria-label") == "Messages"
    end

    test "a list of messages needs no phx-update", %{doc: doc} do
      refute present?(doc, "#chat-log[phx-update]")
    end

    test "each message is in a row carrying its id", %{doc: doc} do
      assert present?(doc, "#chat-log > #chat-a.armature-conversation-row > article")
    end

    test "each row renders its message", %{doc: doc} do
      assert text(doc, "#chat-b article .armature-message-words") == "Hi"
    end

    test "the log carries its empty words while it has messages", %{doc: doc} do
      assert text(doc, "#chat-log > #chat-empty") == "Nothing has been said yet."
    end
  end

  describe "conversation given its own words" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.conversation
            :let={message}
            id="chat"
            label="Messages"
            messages={[]}
            empty_text="Rien encore."
            jump_text="Aller au plus récent"
            new_message_text="1 nouveau message"
            new_messages_text="%{count} nouveaux messages"
          >
            {message}
          </Organisms.conversation>
          """
        end)

      %{doc: doc}
    end

    test "the jump control is a hidden button", %{doc: doc} do
      assert present?(doc, "#chat > #chat-jump-bar[hidden] > button#chat-jump[type=button]")
    end

    test "the jump control is outside the log", %{doc: doc} do
      refute present?(doc, "#chat-log #chat-jump")
    end

    test "the jump control reads a supplied jump_text", %{doc: doc} do
      assert text(doc, "#chat-jump-words") == "Aller au plus récent"
    end

    test "carries a supplied jump_text to the hook", %{doc: doc} do
      assert attribute(doc, "#chat", "data-jump-text") == "Aller au plus récent"
    end

    test "carries a supplied new_message_text to the hook", %{doc: doc} do
      assert attribute(doc, "#chat", "data-new-message-text") == "1 nouveau message"
    end

    test "carries a supplied new_messages_text to the hook", %{doc: doc} do
      assert attribute(doc, "#chat", "data-new-messages-text") == "%{count} nouveaux messages"
    end

    test "an empty log reads a supplied empty_text", %{doc: doc} do
      assert text(doc, "#chat-empty") == "Rien encore."
    end
  end

  describe "conversation" do
    test "a stream fills the log through phx-update with the stream's ids" do
      socket =
        Phoenix.LiveView.stream(
          %Phoenix.LiveView.Socket{private: %{lifecycle: %Phoenix.LiveView.Lifecycle{}}},
          :messages,
          [%{id: 1, text: "Hello"}]
        )

      doc =
        document(fn assigns ->
          assigns = assign(assigns, :messages, socket.assigns.streams.messages)

          ~H"""
          <Organisms.conversation :let={message} id="chat" label="Messages" messages={@messages}>
            <Molecules.message from="Ada" body={message.text} />
          </Organisms.conversation>
          """
        end)

      assert attribute(doc, "#chat-log", "phx-update") == "stream"
      assert text(doc, "#chat-log > #messages-1 .armature-message-words") == "Hello"
    end

    test "show_newest dispatches the event the hook listens for to the conversation" do
      assert %Phoenix.LiveView.JS{
               ops: [["dispatch", %{event: "armature:show-newest", to: "#chat"}]]
             } =
               Organisms.show_newest("chat")

      assert %Phoenix.LiveView.JS{ops: [["push", _], ["dispatch", _]]} =
               "send" |> Phoenix.LiveView.JS.push() |> Organisms.show_newest("chat")
    end
  end
end
