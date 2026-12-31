defmodule Armature.Components.Molecules.TablesTest do
  use Armature.ComponentsCase, async: true
  alias Armature.Components.Atoms
  alias Armature.Components.Molecules

  describe "custom table" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.table_frame id="trees" caption="Trees">
            <:head>
              <Molecules.table_heading label="Name" sort_key="name" sort_event="order" sort_by="name" />
            </:head>
            <tbody>
              <tr>
                <th scope="row"><a href="/alder">Alder</a></th>
              </tr>
              <Molecules.table_detail id="notes" colspan={1} expanded={false}>
                Private note
              </Molecules.table_detail>
            </tbody>
          </Molecules.table_frame>
          """
        end)

      %{doc: doc}
    end

    test "sorting preserves native table navigation", %{doc: doc} do
      assert present?(doc, "#trees-scroll[tabindex='0'] table:not([role]):not([phx-hook])")
    end

    test "the active column exposes its order", %{doc: doc} do
      assert present?(doc, "th[scope=col][aria-sort=ascending] button[phx-value-key=name]")
    end

    test "a closed disclosure has an empty hidden target", %{doc: doc} do
      assert present?(doc, "tr#notes[hidden] td[colspan='1']")
      assert text(doc, "#notes") == ""
    end
  end

  describe "table_toolbar" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.table_toolbar
            id="tools"
            search_label="Find records"
            search_event="search"
            query="Example"
            total={200}
          >
            <:actions><Atoms.button>Export</Atoms.button></:actions>
          </Molecules.table_toolbar>
          """
        end)

      %{doc: doc}
    end

    test "binds its label to the search input", %{doc: doc} do
      assert text(doc, "label[for=tools-search]") == "Find records"
    end

    test "search form sends the search event with the query value", %{doc: doc} do
      assert present?(
               doc,
               "form#tools-search-form[phx-change=search] input#tools-search[type=search][name=query][value=Example]"
             )
    end

    test "count is a polite atomic status", %{doc: doc} do
      assert text(doc, "#tools-count[role=status][aria-live=polite][aria-atomic=true]") ==
               "200 results"
    end

    test "renders caller actions", %{doc: doc} do
      assert text(doc, ".armature-toolbar-actions button") == "Export"
    end

    test "attaches the ArmatureSearch hook", %{doc: doc} do
      assert present?(doc, "#tools[phx-hook=ArmatureSearch]")
    end

    test "the clear button names the search input it clears", %{doc: doc} do
      assert present?(doc, "#tools-clear[data-clears=tools-search]")
    end

    test "names the clear button with a supplied clear_label" do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.table_toolbar
            id="tools"
            search_event="search"
            query="Example"
            total={2}
            clear_label="Suche leeren"
          />
          """
        end)

      assert present?(doc, "#tools-clear[aria-label='Suche leeren']")
    end

    test "formats the count with a supplied count_label" do
      doc =
        document(
          fn assigns ->
            ~H"""
            <Molecules.table_toolbar
              id="tools"
              search_event="search"
              total={1200}
              count_label={@count_label}
            />
            """
          end,
          %{count_label: fn total -> "Ergebnisse: #{total}" end}
        )

      assert text(doc, "#tools-count") == "Ergebnisse: 1200"
    end
  end

  describe "pagination" do
    @page_boundaries [
      {1, 80, 1, 25, 2000, true, false},
      {2, 80, 26, 50, 2000, false, false},
      {80, 80, 1976, 2000, 2000, false, true},
      {1, 1, 0, 0, 0, true, true}
    ]

    test "names the page navigation" do
      assert present?(
               pagination_document(1, 80, 1, 25, 2000),
               "nav#pages[aria-label='Table pages']"
             )
    end

    test "previous sends the preceding page number" do
      doc = pagination_document(2, 80, 26, 50, 2000)

      assert present?(
               doc,
               "button#pages-previous[phx-click=page][phx-value-page='1']"
             )
    end

    test "next sends the following page number" do
      doc = pagination_document(2, 80, 26, 50, 2000)

      assert present?(doc, "button#pages-next[phx-click=page][phx-value-page='3']")
    end

    test "marks previous disabled on the first page" do
      for {page, pages, first, last, total, previous_disabled?, _next_disabled?} <-
            @page_boundaries do
        doc = pagination_document(page, pages, first, last, total)

        assert present?(doc, "button#pages-previous[aria-disabled=true]") ==
                 previous_disabled?
      end
    end

    test "marks next disabled on the last page" do
      for {page, pages, first, last, total, _previous_disabled?, next_disabled?} <-
            @page_boundaries do
        doc = pagination_document(page, pages, first, last, total)
        assert present?(doc, "button#pages-next[aria-disabled=true]") == next_disabled?
      end
    end

    test "a button at a boundary sends no event" do
      doc = pagination_document(1, 1, 0, 0, 0)

      refute present?(doc, "#pages-previous[phx-click], #pages-next[phx-click]")
    end

    test "a button at a boundary stays focusable" do
      doc = pagination_document(1, 1, 0, 0, 0)

      refute present?(doc, "#pages-previous[disabled], #pages-next[disabled]")
    end

    test "announces the visible range with thousands separators as a polite status" do
      for {page, pages, first, last, total, announcement} <- [
            {1, 80, 1, 25, 2000, "1–25 of 2,000"},
            {2, 80, 26, 50, 2000, "26–50 of 2,000"},
            {80, 80, 1976, 2000, 2000, "1,976–2,000 of 2,000"},
            {1, 1, 0, 0, 0, "0–0 of 0"}
          ] do
        doc = pagination_document(page, pages, first, last, total)

        assert text(doc, "#pages-range[role=status][aria-live=polite][aria-atomic=true]") ==
                 announcement
      end
    end

    test "the range reads a supplied range_label" do
      doc =
        pagination_document(2, 80, 26, 50, 2000, %{
          range_label: fn first, last, total -> "#{first} à #{last} sur #{total}" end
        })

      assert text(doc, "#pages-range") == "26 à 50 sur 2000"
    end

    test "the page buttons are named by their visible text" do
      doc = pagination_document(2, 80, 26, 50, 2000)
      assert text(doc, "#pages-previous:not([aria-label])") == "Previous"
      assert text(doc, "#pages-next:not([aria-label])") == "Next"
    end

    test "renders caller-supplied labels" do
      doc =
        pagination_document(2, 80, 26, 50, 2000, %{
          label: "Seiten",
          previous_label: "Zurück",
          next_label: "Weiter",
          page_size_label: "Einträge pro Seite"
        })

      assert present?(doc, "nav#pages[aria-label=Seiten]")
      assert text(doc, "#pages-previous") == "Zurück"
      assert text(doc, "#pages-next") == "Weiter"
      assert text(doc, "label[for=pages-size]") == "Einträge pro Seite"
    end

    test "labels the page size picker" do
      doc = pagination_document(1, 80, 1, 25, 2000)
      assert text(doc, "label[for=pages-size]") == "Records per page"
    end

    test "selects the current page size" do
      doc = pagination_document(1, 80, 1, 25, 2000)

      assert present?(
               doc,
               "form[phx-change=size] select#pages-size[name=page_size] option[value='25'][selected]"
             )
    end

    test "omits the page size picker when no sizes are given" do
      doc =
        document(&Molecules.pagination/1, %{
          id: "one",
          page: 1,
          pages: 1,
          first: 1,
          last: 1,
          total: 1,
          page_event: "page"
        })

      refute present?(doc, "select")
    end
  end

  describe "toolbar search" do
    test "search icon is decorative" do
      for query <- ["", "Example"] do
        doc = toolbar_search_document(query)
        assert present?(doc, ".armature-search > .armature-icon[aria-hidden=true]")
      end
    end

    test "the clear button appears only with a query" do
      for query <- ["", "Example"] do
        doc = toolbar_search_document(query)
        assert present?(doc, "#search-clear") == (query != "")
      end
    end

    test "the clear button sends an empty query" do
      doc = toolbar_search_document("Example")

      assert present?(
               doc,
               "#search-clear[aria-label='Clear search'][phx-click=filter][phx-value-query='']"
             )
    end
  end

  defp pagination_document(page, pages, first, last, total, labels \\ %{}) do
    document(
      &Molecules.pagination/1,
      Map.merge(
        %{
          id: "pages",
          page: page,
          pages: pages,
          first: first,
          last: last,
          total: total,
          page_event: "page",
          page_size: 25,
          page_sizes: [10, 25, 50],
          size_event: "size"
        },
        labels
      )
    )
  end

  defp toolbar_search_document(query) do
    document(
      fn assigns ->
        ~H"""
        <Molecules.table_toolbar id="search" search_event="filter" query={@query} total={1} />
        """
      end,
      %{query: query}
    )
  end
end
