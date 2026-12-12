defmodule Armature.Components.TemplatesTest do
  use Armature.ComponentsCase, async: true
  alias Armature.Components.Atoms
  alias Armature.Components.Layouts
  alias Armature.Components.Molecules
  alias Armature.Components.Organisms
  alias Armature.Components.Templates

  describe "responsive composition" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Templates.app_shell
            id="responsive-shell"
            title="Library"
            heading="Overview"
            heading_id="responsive-heading"
            context="Library"
            items={[]}
          >
            <Organisms.grouped_nav id="responsive-nav" label="Components" event="choose" groups={[]} />
            <Layouts.grid id="responsive-panels">
              <Organisms.panel id="first-panel" heading="First">Content</Organisms.panel>
              <Organisms.panel id="second-panel" heading="Second">Content</Organisms.panel>
            </Layouts.grid>
          </Templates.app_shell>
          """
        end)

      %{doc: doc}
    end

    test "grouped navigation renders inside the shell content", %{doc: doc} do
      assert present?(doc, "#responsive-shell .armature-app-shell-content #responsive-nav")
    end

    test "grouped navigation keeps its native picker", %{doc: doc} do
      assert present?(doc, "#responsive-nav > .armature-grouped-nav-picker")
    end

    test "panels render inside the grid items", %{doc: doc} do
      assert present?(doc, "#responsive-panels > .armature-grid-items > #first-panel")
    end

    test "panels are labelled by their headings", %{doc: doc} do
      assert present?(doc, "#second-panel[aria-labelledby=second-panel-heading]")
    end

    test "a composition keeps a single main landmark", %{doc: doc} do
      assert doc |> LazyHTML.query("main") |> Enum.count() == 1
    end
  end

  describe "table_inspector" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Templates.table_inspector
            id="browser"
            rows={[%{id: "R-1", name: "Example"}]}
            caption="Records"
            total={1}
            page={1}
            pages={1}
            first={1}
            last={1}
            search_debounce={250}
            search_placeholder="Name or code"
            search_maxlength={80}
            search_event="search"
            sort_event="sort"
            page_event="page"
            select_event="select"
            selected_id="R-1"
            selection_label="Selected R-1"
            inspector_title="Selected record"
            size_event="size"
            page_sizes={[10, 25, 50]}
            page_size={25}
          >
            <:col :let={row} label="Name" sort_key="name" row_label>{row.name}</:col>
            <:actions><Atoms.button>Export</Atoms.button></:actions>
            <:details><Molecules.record_header id="selected" title="Record R-1" /></:details>
          </Templates.table_inspector>
          """
        end)

      %{doc: doc}
    end

    test "passes search constraints to the native input", %{doc: doc} do
      assert present?(
               doc,
               "#browser-toolbar-search[phx-debounce='250'][placeholder='Name or code'][maxlength='80']"
             )
    end

    test "composes its workflow parts under its own id", %{doc: doc} do
      assert present?(doc, "#browser .armature-split #browser-table")
      assert present?(doc, "#browser-toolbar input[type=search]")
      assert present?(doc, "#browser-pagination nav, nav#browser-pagination")
    end

    test "selected row controls the inspector", %{doc: doc} do
      assert present?(doc, "tr[aria-selected=true] button[aria-controls=browser-inspector]")
    end

    test "offers a skip link to the inspector", %{doc: doc} do
      assert present?(doc, "a[href='#browser-inspector']")
    end

    test "the skip link defaults to the inspector title", %{doc: doc} do
      assert text(doc, "#browser > a:first-child") == "Skip to Selected record"
    end

    test "announces the selection as a polite status", %{doc: doc} do
      assert text(doc, "#browser-selection[role=status][aria-live=polite][aria-atomic=true]") ==
               "Selected R-1"
    end

    test "inspector is focusable by script", %{doc: doc} do
      assert present?(
               doc,
               "aside#browser-inspector[tabindex='-1'][aria-labelledby=browser-inspector-heading] h2"
             )
    end

    test "nothing takes focus on render", %{doc: doc} do
      refute present?(doc, "[autofocus]")
    end

    test "inspector is not a live region", %{doc: doc} do
      refute present?(doc, "aside[aria-live]")
    end

    test "takes its rows from a stream" do
      rows =
        %Phoenix.LiveView.Socket{private: %{lifecycle: %Phoenix.LiveView.Lifecycle{}}}
        |> Phoenix.LiveView.stream(:records, [%{id: "R-1", name: "Example"}])
        |> then(& &1.assigns.streams.records)

      doc =
        document(
          fn assigns ->
            ~H"""
            <Templates.table_inspector
              id="browser"
              rows={@rows}
              caption="Records"
              total={1}
              page={1}
              pages={1}
              first={1}
              last={1}
              search_event="search"
              sort_event="sort"
              page_event="page"
              select_event="select"
              selected_id="R-1"
            >
              <:col :let={row} label="Name" row_label>{row.name}</:col>
              <:details>Record R-1</:details>
            </Templates.table_inspector>
            """
          end,
          %{rows: rows}
        )

      assert text(doc, "#browser-table-rows > tr#records-R-1[aria-selected=true] button") ==
               "Example"
    end

    test "passes search_label to the toolbar" do
      doc =
        document(fn assigns ->
          ~H"""
          <Templates.table_inspector
            id="browser"
            rows={[]}
            caption="Records"
            total={0}
            page={1}
            pages={1}
            first={0}
            last={0}
            search_event="search"
            sort_event="sort"
            page_event="page"
            select_event="select"
            search_label="Datensätze suchen"
          >
            <:col :let={row} label="Name" row_label>{row.name}</:col>
            <:details>Nothing selected</:details>
          </Templates.table_inspector>
          """
        end)

      assert text(doc, "label[for=browser-toolbar-search]") == "Datensätze suchen"
    end

    test "declares the same col slot attributes as data_table" do
      assert slot_attrs(:table_inspector, :col) == slot_attrs(:data_table, :col)
    end

    test "declares the paging attributes as pagination does" do
      paging =
        ~w(page pages first last total page_event page_size page_sizes size_event label previous_label next_label page_size_label range_label)a

      assert declared_attrs(:table_inspector, paging) == declared_attrs(:pagination, paging)
    end

    test "declares the toolbar attributes as table_toolbar does" do
      words = ~w(search_label clear_label count_label query)a
      assert declared_attrs(:table_inspector, words) == declared_attrs(:table_toolbar, words)
    end

    test "declares the ordering attributes as data_table does" do
      ordering = ~w(density sort_by sort_direction sort_label)a
      assert declared_attrs(:table_inspector, ordering) == declared_attrs(:data_table, ordering)
    end
  end

  describe "table_inspector given its words" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Templates.table_inspector
            id="worded"
            rows={[%{id: "R-1", name: "Example"}]}
            caption="Records"
            total={1}
            page={1}
            pages={1}
            first={1}
            last={1}
            search_event="search"
            sort_event="sort"
            page_event="page"
            select_event="select"
            skip_label="Aller aux détails"
            sort_label={&("Trier par " <> &1)}
            range_label={fn first, last, total -> "#{first} à #{last} sur #{total}" end}
          >
            <:col :let={row} label="Name" sort_key="name" row_label>{row.name}</:col>
            <:details>Nothing selected</:details>
          </Templates.table_inspector>
          """
        end)

      %{doc: doc}
    end

    test "the skip link reads a supplied skip_label", %{doc: doc} do
      assert text(doc, "#worded > a:first-child") == "Aller aux détails"
    end

    test "passes sort_label to its table", %{doc: doc} do
      assert attribute(doc, "#worded-table th button[phx-value-key=name]", "aria-label") ==
               "Trier par Name"
    end

    test "renders a supplied range_label in its pagination range", %{doc: doc} do
      assert text(doc, "#worded-pagination-range") == "1 à 1 sur 1"
    end
  end

  describe "table_inspector when a search finds nothing" do
    setup do
      %{doc: empty_inspector_document(%{query: "zz"}), query: "zz"}
    end

    test "shows an empty state in the table region", %{doc: doc} do
      assert present?(doc, "#empty-table-scroll > #empty-no-results.armature-empty-state")
    end

    test "titles the empty state with the default words", %{doc: doc} do
      assert text(doc, "#empty-no-results .armature-empty-state-title") == "No matching records"
    end

    test "explains the empty state with the query", %{doc: doc} do
      assert text(doc, "#empty-no-results .armature-empty-state-description") ==
               "No records match “zz”."
    end

    test "offers a clear action named by clear_label", %{doc: doc} do
      assert text(doc, "#empty-no-results button#empty-no-results-clear") == "Clear search"
    end

    test "its clear action sends an empty query to the search event", %{doc: doc} do
      assert present?(
               doc,
               "#empty-no-results-clear[type=button][phx-click=search][phx-value-query='']"
             )
    end

    test "its clear action is a clear action for the toolbar's search", %{doc: doc} do
      assert present?(doc, "#empty-no-results-clear[data-clears=empty-toolbar-search]")
      assert present?(doc, "#empty-toolbar-search")
    end

    test "replaces the table's own empty words", %{doc: doc} do
      refute present?(doc, "#empty-table-empty")
    end

    test "is not a live region", %{doc: doc} do
      refute present?(doc, "#empty-no-results[role], #empty-no-results [aria-live]")
    end
  end

  test "a table_inspector with no search keeps the table's empty words" do
    doc = empty_inspector_document(%{query: ""})

    refute present?(doc, "#empty-no-results")
    assert text(doc, "#empty-table-empty") == "No records to display."
  end

  test "a table_inspector with results shows no empty state" do
    doc = empty_inspector_document(%{query: "Ex", rows: [%{id: "R-1", name: "Example"}]})
    refute present?(doc, "#empty-no-results")
  end

  describe "table_inspector given its no-results words" do
    setup do
      doc =
        empty_inspector_document(%{
          query: "zz",
          no_results_title: "Aucun résultat",
          no_results_label: &"Rien ne correspond à « #{&1} ».",
          clear_label: "Effacer la recherche"
        })

      %{doc: doc}
    end

    test "titles the empty state with no_results_title", %{doc: doc} do
      assert text(doc, "#empty-no-results .armature-empty-state-title") == "Aucun résultat"
    end

    test "explains the empty state with no_results_label", %{doc: doc} do
      assert text(doc, "#empty-no-results .armature-empty-state-description") ==
               "Rien ne correspond à « zz »."
    end

    test "names the clear action with clear_label", %{doc: doc} do
      assert text(doc, "#empty-no-results-clear") == "Effacer la recherche"
    end
  end

  defp empty_inspector_document(overrides) do
    assigns =
      Map.merge(
        %{
          rows: [],
          no_results_title: "No matching records",
          no_results_label: nil,
          clear_label: "Clear search"
        },
        overrides
      )

    document(
      fn assigns ->
        ~H"""
        <Templates.table_inspector
          id="empty"
          rows={@rows}
          caption="Records"
          query={@query}
          total={length(@rows)}
          page={1}
          pages={1}
          first={0}
          last={0}
          search_event="search"
          sort_event="sort"
          page_event="page"
          select_event="select"
          no_results_title={@no_results_title}
          no_results_label={@no_results_label}
          clear_label={@clear_label}
        >
          <:col :let={row} label="Name" row_label>{row.name}</:col>
          <:details>Nothing selected</:details>
        </Templates.table_inspector>
        """
      end,
      assigns
    )
  end

  describe "list_inspector" do
    setup do
      %{doc: list_document(%{selected_id: "R-2"})}
    end

    test "passes search constraints to the native input", %{doc: doc} do
      assert present?(
               doc,
               "#trees-toolbar-search[phx-debounce='250'][placeholder='Name or code'][maxlength='80']"
             )
    end

    test "names its listbox", %{doc: doc} do
      assert present?(doc, "#trees-list ul#trees-items[role=listbox][aria-label=Trees]")
    end

    test "the listbox controls the inspector", %{doc: doc} do
      assert present?(doc, "#trees-items[aria-controls=trees-inspector]")
    end

    test "the listbox carries the list hook", %{doc: doc} do
      assert present?(doc, "#trees-items[phx-hook=ArmatureList]")
    end

    test "labels the search input with the default words", %{doc: doc} do
      assert text(doc, "label[for=trees-toolbar-search]") == "Search records"
    end

    test "counts the listed items", %{doc: doc} do
      assert text(doc, "#trees-toolbar-count") == "2 results"
    end

    test "each row is an option that a click sends to the select event", %{doc: doc} do
      assert present?(doc, "li#trees-item-R-1[role=option][phx-click=select][phx-value-id=R-1]")
    end

    test "Enter on an option sends it to the select event without the hook", %{doc: doc} do
      assert present?(doc, "#trees-item-R-1[phx-keydown=select][phx-key=Enter]")
    end

    test "every option is a Tab stop until the hook roves them", %{doc: doc} do
      assert doc |> LazyHTML.query("[role=option][tabindex='0']") |> Enum.count() == 2
    end

    test "an option is labelled by its item slot", %{doc: doc} do
      assert attribute(doc, "#trees-item-R-1", "aria-labelledby") == "trees-item-R-1-label"
    end

    test "the item slot renders the row's label", %{doc: doc} do
      assert text(doc, "#trees-item-R-1 #trees-item-R-1-label") == "Alder"
    end

    test "an option is described by its secondary slot", %{doc: doc} do
      assert attribute(doc, "#trees-item-R-1", "aria-describedby") ==
               "trees-item-R-1-secondary"
    end

    test "the secondary slot renders the row's second line", %{doc: doc} do
      assert text(doc, "#trees-item-R-1 #trees-item-R-1-secondary") == "Deciduous"
    end

    test "the selected option is marked selected", %{doc: doc} do
      assert present?(doc, "#trees-item-R-2[aria-selected=true]")
    end

    test "an unselected option is marked unselected", %{doc: doc} do
      assert present?(doc, "#trees-item-R-1[aria-selected=false]")
    end

    test "the selected row carries the selected-row treatment", %{doc: doc} do
      assert present?(doc, "li#trees-item-R-2.armature-row-selected")
      refute present?(doc, "li#trees-item-R-1.armature-row-selected")
    end

    test "offers a skip link to its inspector", %{doc: doc} do
      assert text(doc, "#trees > a[href='#trees-inspector']") == "Skip to Tree details"
    end

    test "announces the selection as a polite status", %{doc: doc} do
      assert text(doc, "#trees-selection[role=status][aria-live=polite]") == "Selected Birch"
    end

    test "renders details inside the named inspector", %{doc: doc} do
      assert text(doc, "aside#trees-inspector #tree-detail") == "Birch"
    end

    test "nothing takes focus on render", %{doc: doc} do
      refute present?(doc, "[autofocus]")
    end
  end

  test "a list_inspector without a secondary slot describes no rows" do
    doc =
      document(fn assigns ->
        ~H"""
        <Templates.list_inspector
          id="plain"
          items={[%{id: 1, name: "Alder"}]}
          list_label="Trees"
          search_event="search"
          select_event="select"
        >
          <:item :let={tree}>{tree.name}</:item>
          <:details>Nothing selected</:details>
        </Templates.list_inspector>
        """
      end)

    refute present?(doc, "#plain-item-1[aria-describedby]")
  end

  test "a list_inspector identifies items with item_id" do
    doc =
      list_document(%{
        items: [%{key: "a", name: "Alder", kind: "Deciduous"}],
        item_id: & &1.key,
        selected_id: "a"
      })

    assert present?(doc, "#trees-item-a[phx-value-id=a][aria-selected=true]")
  end

  test "a list_inspector without item identifiers raises" do
    assert_raise ArgumentError, ~r/item_id/, fn ->
      list_document(%{items: [%{name: "Alder"}]})
    end
  end

  describe "list_inspector when a search finds nothing" do
    setup do
      %{doc: list_document(%{items: [], query: "zz", selected_id: "R-2"})}
    end

    test "shows the shared no-results empty state in the list region", %{doc: doc} do
      assert text(doc, "#trees-list > #trees-no-results .armature-empty-state-title") ==
               "No matching records"
    end

    test "names the query in the explanation", %{doc: doc} do
      assert text(doc, "#trees-no-results .armature-empty-state-description") ==
               "No records match “zz”."
    end

    test "its clear action sends an empty query to the search event", %{doc: doc} do
      assert text(
               doc,
               "#trees-no-results-clear[phx-click=search][phx-value-query='']"
             ) == "Clear search"
    end

    test "keeps the selection announced", %{doc: doc} do
      assert text(doc, "#trees-selection") == "Selected Birch"
    end

    test "renders no list", %{doc: doc} do
      refute present?(doc, "#trees-items, #trees-empty")
    end
  end

  describe "a list_inspector without items when nothing is searched" do
    setup do
      %{doc: list_document(%{items: [], query: ""})}
    end

    test "shows no search result words", %{doc: doc} do
      refute present?(doc, "#trees-no-results")
    end

    test "shows its empty words", %{doc: doc} do
      assert text(doc, "#trees-empty") == "No records to display."
    end
  end

  test "a list_inspector shows a supplied empty_label" do
    doc = list_document(%{items: [], query: "", empty_label: "Noch keine Bäume."})
    assert text(doc, "#trees-empty") == "Noch keine Bäume."
  end

  test "list_inspector declares the inspector attributes as table_inspector does" do
    shared =
      ~w(selection_label inspector_title skip_label no_results_title no_results_label search_label clear_label count_label query)a

    assert declared_attrs(:list_inspector, shared) == declared_attrs(:table_inspector, shared)
  end

  defp list_document(overrides) do
    assigns =
      Map.merge(
        %{
          items: [
            %{id: "R-1", name: "Alder", kind: "Deciduous"},
            %{id: "R-2", name: "Birch", kind: "Deciduous"}
          ],
          query: "",
          item_id: nil,
          selected_id: nil,
          empty_label: "No records to display."
        },
        overrides
      )

    document(
      fn assigns ->
        ~H"""
        <Templates.list_inspector
          id="trees"
          items={@items}
          list_label="Trees"
          query={@query}
          search_debounce={250}
          search_placeholder="Name or code"
          search_maxlength={80}
          search_event="search"
          select_event="select"
          item_id={@item_id}
          selected_id={@selected_id}
          selection_label={if @selected_id, do: "Selected Birch", else: "No record selected."}
          inspector_title="Tree details"
          empty_label={@empty_label}
        >
          <:item :let={tree}>{tree.name}</:item>
          <:secondary :let={tree}>{tree.kind}</:secondary>
          <:details>
            <p id="tree-detail">Birch</p>
          </:details>
        </Templates.list_inspector>
        """
      end,
      assigns
    )
  end

  describe "app_shell" do
    setup do
      %{doc: shell_document()}
    end

    test "skip link targets the main heading", %{doc: doc} do
      assert text(doc, "#shell > a:first-child[href='#overview']") == "Skip to main content"
    end

    test "skip link reads a supplied skip_label" do
      doc =
        document(fn assigns ->
          ~H"""
          <Templates.app_shell
            id="shell"
            heading="Overview"
            heading_id="overview"
            context="Overview"
            items={[]}
            skip_label="Zum Inhalt springen"
          >
            Content
          </Templates.app_shell>
          """
        end)

      assert text(doc, "#shell > a:first-child") == "Zum Inhalt springen"
    end

    test "brand link patches home with an accessible name", %{doc: doc} do
      assert present?(
               doc,
               ".armature-side-nav-brand a[href='/index'][data-phx-link=patch][aria-label='Library home']"
             )
    end

    test "main landmark is labelled by its focusable heading", %{doc: doc} do
      assert present?(doc, "main[aria-labelledby=overview] h1#overview[tabindex='-1']")
    end

    test "current item is marked inside the named main nav", %{doc: doc} do
      assert present?(doc, "nav[aria-label='Main'] #overview-link[aria-current=page]")
    end

    test "side_nav renders patch links without a false current marker", %{doc: doc} do
      assert present?(
               doc,
               "#separate-nav nav[aria-label='Example sections'] a[data-phx-link=patch]:not([aria-current])"
             )
    end

    test "top_bar names its header from context", %{doc: doc} do
      assert present?(doc, "header[aria-label='Library / Catalogue']")
    end

    test "panel is labelled by its heading", %{doc: doc} do
      assert text(doc, "#summary[aria-labelledby=summary-heading] h2") == "Summary"
    end

    test "panel renders its actions", %{doc: doc} do
      assert present?(doc, "#summary button")
    end

    test "top_actions slot renders its content", %{doc: doc} do
      assert present?(doc, ".armature-top-bar form#theme input#theme-dark[checked]")
    end

    test "footnote slot renders its content", %{doc: doc} do
      assert text(doc, ".armature-side-nav-footnote") == "Synthetic examples"
    end

    test "renders no brand mark when none is given", %{doc: doc} do
      refute present?(doc, ".armature-side-nav-mark")
    end
  end

  test "an app shell forwards its mark to the side navigation brand" do
    doc =
      document(fn assigns ->
        ~H"""
        <Templates.app_shell
          id="marked-shell"
          title="Library"
          heading="Overview"
          heading_id="marked-overview"
          context="Library"
          items={[%{label: "Overview", href: "/"}]}
        >
          <:mark><svg id="shell-art" viewBox="0 0 2 5"><path d="M1 0 2 5H0Z" /></svg></:mark>
          <p>Content</p>
        </Templates.app_shell>
        """
      end)

    assert present?(
             doc,
             "#marked-shell-rail .armature-side-nav-brand .armature-side-nav-mark > svg#shell-art"
           )
  end

  test "an app shell carries no catalogue words when the caller gives no brand or caption" do
    doc =
      document(fn assigns ->
        ~H"""
        <Templates.app_shell
          id="plain-shell"
          heading="Orders"
          heading_id="orders"
          context="Orders"
          items={[%{label: "Orders", href: "/orders", current: true}]}
        >
          <p>Content</p>
        </Templates.app_shell>
        """
      end)

    refute LazyHTML.text(doc) =~ "Library"
    refute LazyHTML.text(doc) =~ "catalogue"
    refute LazyHTML.text(doc) =~ "Armature"
    refute present?(doc, ".armature-side-nav > .armature-eyebrow")
    refute present?(doc, ".armature-side-nav-brand")
    assert present?(doc, "#plain-shell-rail nav[aria-label='Main'] a[aria-current=page]")
  end

  describe "app_shell given a brand" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Templates.app_shell
            id="named-shell"
            title="Ledger"
            subtitle="Finance"
            nav_label="Ledger sections"
            section_label="Accounts"
            heading="Overview"
            heading_id="named-overview"
            context="Ledger"
            items={[%{label: "Overview", href: "/"}]}
          >
            <p>Content</p>
          </Templates.app_shell>
          """
        end)

      %{doc: doc}
    end

    test "renders the section caption it is given", %{doc: doc} do
      assert text(doc, "#named-shell-rail > .armature-eyebrow") == "Accounts"
    end

    test "renders the brand title with its subtitle", %{doc: doc} do
      assert text(doc, "#named-shell-rail .armature-side-nav-brand span") == "Ledger"
      assert text(doc, "#named-shell-rail .armature-side-nav-brand small") == "Finance"
    end

    test "names the navigation as given", %{doc: doc} do
      assert present?(doc, "#named-shell-rail nav[aria-label='Ledger sections']")
    end

    test "passes home_label to the rail's brand link" do
      doc =
        document(fn assigns ->
          ~H"""
          <Templates.app_shell
            id="home-shell"
            title="Ledger"
            home_patch="/"
            home_label="Ledger start page"
            heading="Overview"
            heading_id="home-overview"
            context="Ledger"
            items={[]}
          >
            <p>Content</p>
          </Templates.app_shell>
          """
        end)

      assert attribute(doc, "#home-shell-rail .armature-side-nav-brand > a", "aria-label") ==
               "Ledger start page"
    end
  end

  defp shell_document do
    document(fn assigns ->
      ~H"""
      <Templates.app_shell
        id="shell"
        home_patch="/index"
        title="Library"
        heading="Overview"
        heading_id="overview"
        eyebrow="Library / Overview"
        context="Library / Catalogue"
        items={[%{id: "overview-link", label: "Overview", href: "/", current: true}]}
      >
        <:footnote>Synthetic examples</:footnote>
        <:top_actions><Molecules.theme_switch id="theme" value="dark" event="theme" /></:top_actions>
        <:heading_actions><Atoms.status label="Ready" /></:heading_actions>
        <Organisms.panel id="summary" heading="Summary">
          Content
          <:actions><Atoms.button>Refresh</Atoms.button></:actions>
        </Organisms.panel>
      </Templates.app_shell>
      <Organisms.side_nav
        id="separate-nav"
        title="Examples"
        label="Example sections"
        items={[%{label: "First", patch: "/first", current: false}]}
      />
      <Organisms.top_bar context="Examples">
        <:actions><Atoms.button>Action</Atoms.button></:actions>
      </Organisms.top_bar>
      <Molecules.page_heading id="separate-heading" title="Examples" eyebrow="Library" />
      <Atoms.eyebrow>Section</Atoms.eyebrow>
      """
    end)
  end
end
