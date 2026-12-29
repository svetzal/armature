defmodule Armature.Integration.CatalogueJourneysTest do
  @moduledoc """
  What the catalogue must show when it runs as a LiveView behind a router:
  that clicks, form submits and patches reach it, and that routes mount it.

  The fast suite proves what each page shows and what each event decides:
  `test/catalogue_live_test.exs`, `test/catalogue_tokens_test.exs` and
  `test/baseline_examples/`.
  """
  use Armature.CatalogueCase

  describe "catalogue shell" do
    setup do
      {:ok, view, _} = live(build_conn(), "/ui?node=button")
      %{view: view}
    end

    test "choosing a destination patches to it", %{view: view} do
      choose_destination(view, "/ui?node=link")
      assert_patch(view, "/ui?node=link")
      assert has_element?(view, "#catalogue-node-link[aria-current=page]")
    end

    test "choosing a destination selects it in the picker", %{view: view} do
      choose_destination(view, "/ui?node=link")

      assert has_element?(
               view,
               "#catalogue-components-choice option[value='/ui?node=link'][selected]"
             )
    end

    test "patching between nodes moves aria-current", %{view: view} do
      render_patch(view, "/ui?node=link")
      render_patch(view, "/ui?node=button")
      assert has_element?(view, "#catalogue-node-button[aria-current=page]")
    end

    test "patching to a node remounts its heading", %{view: view} do
      render_patch(view, "/ui?node=link")
      render_patch(view, "/ui?node=button")
      render_patch(view, "/ui?node=link")
      assert has_element?(view, "#armature-catalogue-heading-link[phx-mounted]")
    end

    test "picker ignores destinations outside the catalogue", %{view: view} do
      render_patch(view, "/ui?node=link")
      render_submit(view, "catalogue:choose", %{destination: "https://example.invalid/"})
      assert has_element?(view, "#catalogue-node-link[aria-current=page]")
    end

    test "choosing a level filters the component list to that level", %{view: view} do
      view |> element("#catalogue-level-organism") |> render_click()
      assert_patch(view, "/ui?level=organism")
      assert has_element?(view, "#catalogue-level-organism[aria-current=page]")
      assert has_element?(view, "#catalogue-components nav section[data-level=organism]")
      refute has_element?(view, "#catalogue-components nav section[data-level=atom]")
    end

    test "brand link returns to the index", %{view: view} do
      view |> element(".armature-side-nav-brand a") |> render_click()
      assert_patch(view, "/ui")
      assert has_element?(view, "#armature-catalogue-heading-index")
    end
  end

  describe "full page examples" do
    setup do
      {:ok, view, _html} = live(build_conn(), "/ui?node=app_shell")
      %{view: view}
    end

    test "choosing a width resizes the iframe", %{view: view} do
      choose_width(view, "375")
      assert has_element?(view, "iframe[width='375']")
    end

    test "choosing a width announces the new width", %{view: view} do
      choose_width(view, "375")
      assert has_element?(view, "#catalogue-preview-status[role=status]", "Preview width: 375px")
    end

    test "resizing keeps a single main on the page", %{view: view} do
      choose_width(view, "375")
      doc = LazyHTML.from_fragment(render(view))
      assert doc |> LazyHTML.query("main") |> Enum.count() == 1
    end
  end

  test "consumer title is configurable" do
    {:ok, view, _} = live(build_conn(), "/nested/ui?node=theme_switch")
    assert has_element?(view, ".armature-side-nav-brand", "Example library")
  end

  test "theme switch example announces the chosen theme" do
    {:ok, view, _} = live(build_conn(), "/nested/ui?node=theme_switch")
    view |> form("#example-theme", %{theme: "dark"}) |> render_change()
    assert has_element?(view, "#example-theme-dark[checked]")
    assert has_element?(view, "p[role=status]", "Selected theme: dark")
  end

  test "grouped nav example announces the chosen destination" do
    {:ok, view, _} = live(build_conn(), "/nested/ui?node=grouped_nav")
    view |> form("#example-grouped-form", %{destination: "#catalogue-used-by"}) |> render_submit()
    assert has_element?(view, "p[role=status]", "Selected destination: #catalogue-used-by")
  end

  test "a component page does not load the token stylesheets" do
    {:ok, view, _html} = live(build_conn(), "/unreadable?node=button")

    assert has_element?(view, "#armature-catalogue-heading-button")
  end

  describe "tokens page" do
    setup do
      {:ok, view, _html} = live(build_conn(), "/ui?section=tokens")
      %{view: view}
    end

    test "theme control applies to the token page", %{view: view} do
      view |> form("#catalogue-theme", %{theme: "dark"}) |> render_change()
      assert has_element?(view, "#armature-catalogue[data-armature-theme='dark']")
    end

    test "returning from an atom restores the token page", %{view: view} do
      view |> element("#catalogue-level-atom") |> render_click()
      view |> element("#catalogue-node-button") |> render_click()
      assert has_element?(view, "#catalogue-tokens")
      view |> element("#catalogue-tokens") |> render_click()
      assert has_element?(view, "#armature-catalogue-heading-tokens")
    end
  end

  describe "relationship navigation" do
    setup do
      {:ok, view, _} = live(build_conn(), "/ui?node=field")
      %{view: view}
    end

    test "following a uses link patches to the used node", %{view: view} do
      follow_uses_link(view)
      assert_patch(view, "/ui?node=input")
    end

    test "the used node links back to the nodes that use it", %{view: view} do
      follow_uses_link(view)
      assert has_element?(view, "#catalogue-used-by a[href='/ui?node=field']")
    end

    test "the remounted heading can take focus", %{view: view} do
      follow_uses_link(view)
      assert has_element?(view, "#armature-catalogue-heading-input[tabindex='-1'][phx-mounted]")
    end

    test "returning to a node marks it current again", %{view: view} do
      follow_uses_link(view)
      render_patch(view, "/ui?node=field")
      assert has_element?(view, "#catalogue-node-field[aria-current='page']")
    end

    test "an unknown node falls back to the index", %{view: view} do
      render_patch(view, "/ui?node=unknown")
      assert has_element?(view, "h1", "Component catalogue")
    end

    test "an unknown node marks no component current", %{view: view} do
      render_patch(view, "/ui?node=unknown")
      refute has_element?(view, "nav[aria-label='Components'] [aria-current]")
    end
  end

  describe "every baseline node" do
    setup do
      {:ok, view, _} = live(build_conn(), "/ui")
      %{view: view}
    end

    test "renders examples", %{view: view} do
      for node <- Armature.UI.Registry.nodes() do
        render_patch(view, "/ui?node=#{node.id}")
        assert has_element?(view, "#catalogue-examples article")
        refute has_element?(view, "#catalogue-no-examples")
      end
    end

    test "renders usage notes", %{view: view} do
      for node <- Armature.UI.Registry.nodes() do
        render_patch(view, "/ui?node=#{node.id}")
        assert has_element?(view, "#catalogue-usage")
      end
    end
  end

  describe "theme control" do
    setup do
      {:ok, view, _} = live(build_conn(), "/ui")
      %{view: view}
    end

    # Auto sets no attribute, so the consumer's own :root tokens apply.
    test "explicit themes set the theme attribute", %{view: view} do
      for theme <- ~w(dark light) do
        choose_theme(view, theme)
        assert has_element?(view, "#armature-catalogue[data-armature-theme='#{theme}']")
      end
    end

    test "returning to auto clears the theme attribute", %{view: view} do
      choose_theme(view, "dark")
      choose_theme(view, "auto")
      refute has_element?(view, "#armature-catalogue[data-armature-theme]")
    end

    test "unknown themes are ignored", %{view: view} do
      render_change(view, "catalogue:theme", %{"theme" => "unknown"})
      refute has_element?(view, "#armature-catalogue[data-armature-theme]")
      choose_theme(view, "dark")
      render_change(view, "catalogue:theme", %{"theme" => "unknown"})
      assert has_element?(view, "#armature-catalogue[data-armature-theme='dark']")
    end
  end

  describe "record examples" do
    setup do
      {:ok, view, _} = live(build_conn(), "/ui?node=table_inspector")
      %{view: view}
    end

    test "sorting a column twice reverses its direction", %{view: view} do
      view |> element("button[phx-value-key=score]") |> render_click()
      assert has_element?(view, "th[aria-sort=ascending]", "Score")
      view |> element("button[phx-value-key=score]") |> render_click()
      assert has_element?(view, "th[aria-sort=descending]", "Score")
    end

    test "next page announces the following range", %{view: view} do
      view |> element("#example-records-pagination-next") |> render_click()
      assert has_element?(view, "#example-records-pagination-range", "26–50 of 200")
    end

    test "changing the page size returns to the first page", %{view: view} do
      view |> element("#example-records-pagination-next") |> render_click()

      view
      |> form("#example-records-pagination-size-form", %{"page_size" => "10"})
      |> render_change()

      assert has_element?(view, "#example-records-pagination-range", "1–10 of 200")
    end

    test "search narrows the result count", %{view: view} do
      search(view, "R-001")
      assert has_element?(view, "#example-records-toolbar-count", "1 results")
    end

    test "selecting a row marks it selected", %{view: view} do
      select_first_record(view)
      assert has_element?(view, "tr[aria-selected=true] button[phx-value-id=R-001]")
    end

    test "selecting a row shows its details", %{view: view} do
      select_first_record(view)
      assert has_element?(view, "#example-selected-record", "R-001")
    end

    test "a search that excludes the selection keeps it", %{view: view} do
      select_first_record(view)
      search(view, "no match")
      assert has_element?(view, "#example-selected-record", "R-001")
    end

    test "a search that excludes the selection explains why it remains", %{view: view} do
      select_first_record(view)
      search(view, "no match")
      assert has_element?(view, "p", "The selected record is outside the current results.")
    end

    test "a search with no matches announces an empty range", %{view: view} do
      select_first_record(view)
      search(view, "no match")
      assert has_element?(view, "#example-records-pagination-range", "0–0 of 0")
    end

    test "selection survives navigating to the data_table example", %{view: view} do
      select_first_record(view)
      render_patch(view, "/ui?node=data_table")
      assert has_element?(view, "#example-selected-record", "R-001")
    end

    for {event, params} <- [
          {"record_select", %{"id" => "unknown"}},
          {"record_sort", %{"key" => "unknown"}},
          {"record_page", %{"page" => "invalid"}},
          {"record_size", %{"page_size" => "0"}}
        ] do
      @event event
      @params params

      test "an unknown #{event} value leaves the selection unchanged", %{view: view} do
        select_first_record(view)
        render_click(view, @event, @params)
        assert has_element?(view, "#example-selected-record", "R-001")
      end
    end
  end

  test "the empty state example's action counts activations" do
    {:ok, view, _} = live(build_conn(), "/ui?node=empty_state")
    view |> element("#example-empty-state-add") |> render_click()
    assert has_element?(view, "p[role=status]", "Added 1 items.")
  end

  describe "action and form examples" do
    setup do
      {:ok, view, _} = live(build_conn(), "/ui?node=button")
      %{view: view}
    end

    test "example action counts activations", %{view: view} do
      view |> element("#example-action") |> render_click()
      assert has_element?(view, "p[role=status]", "Activated 1 times.")
    end

    test "blank names are marked invalid on submit", %{view: view} do
      submit_blank_name(view)
      assert has_element?(view, "#sample_name[aria-invalid=true]")
    end

    test "blank names are not saved", %{view: view} do
      submit_blank_name(view)
      refute has_element?(view, "#example-saved")
    end

    test "a corrected name clears invalid state", %{view: view} do
      submit_blank_name(view)
      view |> form("#sample-form", %{"sample" => %{"name" => "Sample"}}) |> render_change()
      refute has_element?(view, "#sample_name[aria-invalid=true]")
    end

    test "a corrected name saves", %{view: view} do
      submit_blank_name(view)
      view |> form("#sample-form", %{"sample" => %{"name" => "Sample"}}) |> render_change()
      view |> form("#sample-form", %{"sample" => %{"name" => "Sample"}}) |> render_submit()
      assert has_element?(view, "#example-saved[role=status]")
    end

    test "action state persists across navigation", %{view: view} do
      view |> element("#example-action") |> render_click()
      render_patch(view, "/ui?node=field")
      render_patch(view, "/ui?node=button")
      assert has_element?(view, "p[role=status]", "Activated 1 times.")
    end
  end

  describe "row label selection" do
    setup do
      {:ok, view, _} = live(build_conn(), "/ui?node=table_inspector")
      view |> form("#example-records-toolbar-search-form", %{query: "R-173"}) |> render_change()
      %{view: view}
    end

    test "selecting a row label announces the selection", %{view: view} do
      select_r173(view)
      assert has_element?(view, "#example-records-selection", "Selected R-173, Example 001.")
    end

    test "the selected row label is pressed", %{view: view} do
      select_r173(view)
      assert has_element?(view, "#example-records-table-R-173[aria-selected=true]")
    end

    test "the selected row label controls the inspector", %{view: view} do
      select_r173(view)

      assert has_element?(
               view,
               "#example-records-table-R-173 button[aria-controls=example-records-inspector]"
             )
    end

    test "clearing search keeps the selection announced", %{view: view} do
      select_r173(view)
      search(view, "")
      assert has_element?(view, "#example-records-selection", "Selected R-173, Example 001.")
    end

    test "paging keeps the selection announced", %{view: view} do
      select_r173(view)
      search(view, "")
      view |> element("#example-records-pagination-next") |> render_click()
      assert has_element?(view, "#example-records-selection", "Selected R-173, Example 001.")
    end

    test "paging keeps the selected record in the inspector", %{view: view} do
      select_r173(view)
      search(view, "")
      view |> element("#example-records-pagination-next") |> render_click()
      assert has_element?(view, "#example-selected-record", "R-173")
    end
  end

  describe "clearing search" do
    setup do
      {:ok, view, _} = live(build_conn(), "/ui?node=table_inspector")
      search(view, "R-001")
      %{view: view}
    end

    test "clearing search empties the search input", %{view: view} do
      view |> element("#example-records-toolbar-clear") |> render_click()
      assert has_element?(view, "#example-records-toolbar-search[value='']")
    end

    test "clearing search restores the full result count", %{view: view} do
      view |> element("#example-records-toolbar-clear") |> render_click()
      assert has_element?(view, "#example-records-toolbar-count", "200 results")
    end

    test "clearing search hides the clear button", %{view: view} do
      view |> element("#example-records-toolbar-clear") |> render_click()
      refute has_element?(view, "#example-records-toolbar-clear")
    end
  end

  describe "a search with no matches" do
    setup do
      {:ok, view, _} = live(build_conn(), "/ui?node=table_inspector")
      select_first_record(view)
      search(view, "no match")
      %{view: view}
    end

    test "shows the no-results empty state", %{view: view} do
      assert has_element?(view, "#example-records-no-results", "No matching records")
    end

    test "names the query in the empty state", %{view: view} do
      assert has_element?(view, "#example-records-no-results", "No records match “no match”.")
    end

    test "keeps the selected record in the inspector", %{view: view} do
      assert has_element?(view, "#example-selected-record", "R-001")
    end

    test "the empty state's action empties the search input", %{view: view} do
      view |> element("#example-records-no-results-clear") |> render_click()
      assert has_element?(view, "#example-records-toolbar-search[value='']")
    end

    test "the empty state's action restores the full result count", %{view: view} do
      view |> element("#example-records-no-results-clear") |> render_click()
      assert has_element?(view, "#example-records-toolbar-count", "200 results")
    end

    test "the empty state's action removes the empty state", %{view: view} do
      view |> element("#example-records-no-results-clear") |> render_click()
      refute has_element?(view, "#example-records-no-results")
    end

    test "the selection stays announced after clearing the search", %{view: view} do
      view |> element("#example-records-no-results-clear") |> render_click()
      assert has_element?(view, "#example-records-selection", "Selected R-001, Example 037.")
    end

    test "the inspector keeps the selection after clearing the search", %{view: view} do
      view |> element("#example-records-no-results-clear") |> render_click()
      assert has_element?(view, "#example-selected-record", "R-001")
    end
  end

  test "the list_row example selects a clicked row" do
    {:ok, view, _} = live(build_conn(), "/ui?node=list_row")
    view |> element("#example-list-row-R-173") |> render_click()
    assert has_element?(view, "#example-list-row-R-173[aria-selected=true]")
  end

  describe "list examples" do
    setup do
      {:ok, view, _} = live(build_conn(), "/ui?node=list_inspector")
      %{view: view}
    end

    test "search narrows the listed records", %{view: view} do
      list_search(view, "R-173")
      assert has_element?(view, "#example-list-toolbar-count", "1 results")
    end

    test "selecting a row marks it selected", %{view: view} do
      select_listed_r173(view)
      assert has_element?(view, "#example-list-item-R-173[aria-selected=true]")
    end

    test "Enter on an option selects it", %{view: view} do
      list_search(view, "R-173")
      view |> element("#example-list-item-R-173") |> render_keydown(%{"key" => "Enter"})
      assert has_element?(view, "#example-list-item-R-173[aria-selected=true]")
    end

    test "selecting a row announces the selection", %{view: view} do
      select_listed_r173(view)
      assert has_element?(view, "#example-list-selection", "Selected R-173, Example 001.")
    end

    test "selecting a row shows its details", %{view: view} do
      select_listed_r173(view)
      assert has_element?(view, "#example-list-inspector #example-selected-record", "R-173")
    end

    test "selection survives a re-render from another search", %{view: view} do
      select_listed_r173(view)
      list_search(view, "Group 2")
      assert has_element?(view, "#example-list-selection", "Selected R-173, Example 001.")
    end

    test "a search with no matches shows the no-results empty state", %{view: view} do
      list_search(view, "no match")
      assert has_element?(view, "#example-list-no-results", "No records match “no match”.")
    end

    test "the empty state's action restores every record", %{view: view} do
      list_search(view, "no match")
      view |> element("#example-list-no-results-clear") |> render_click()
      assert has_element?(view, "#example-list-toolbar-count", "200 results")
    end

    test "the empty state's action empties the search input", %{view: view} do
      list_search(view, "no match")
      view |> element("#example-list-no-results-clear") |> render_click()
      assert has_element?(view, "#example-list-toolbar-search[value='']")
    end

    test "the empty state's action keeps the selection", %{view: view} do
      select_listed_r173(view)
      list_search(view, "no match")
      view |> element("#example-list-no-results-clear") |> render_click()
      assert has_element?(view, "#example-list-item-R-173[aria-selected=true]")
    end
  end

  defp list_search(view, query) do
    view |> form("#example-list-toolbar-search-form", %{"query" => query}) |> render_change()
  end

  defp select_listed_r173(view) do
    list_search(view, "R-173")
    view |> element("#example-list-item-R-173") |> render_click()
  end

  describe "aliased nested scope" do
    setup do
      {:ok, view, _} = live(build_conn(), "/nested/ui?node=marker")
      %{view: view}
    end

    test "links nodes under its own path", %{view: view} do
      assert has_element?(
               view,
               "#catalogue-node-marker[aria-current=page][href='/nested/ui?node=marker']"
             )

      assert has_element?(view, "#catalogue-node-button[href='/nested/ui?node=button']")
    end

    test "renders consumer extension examples", %{view: view} do
      assert has_element?(view, "#example-extension", "Example extension")
    end

    test "renders consumer extension usage notes", %{view: view} do
      assert has_element?(view, "#catalogue-usage", "A synthetic extension with a visible name.")
    end
  end

  defp choose_destination(view, destination) do
    view
    |> form("#catalogue-components-form", %{destination: destination})
    |> render_submit()
  end

  defp choose_width(view, width) do
    view |> form("#catalogue-preview-form", %{width: width}) |> render_change()
  end

  defp choose_theme(view, theme) do
    view |> form("#catalogue-theme", %{"theme" => theme}) |> render_change()
  end

  defp follow_uses_link(view) do
    view |> element("#catalogue-uses a[href='/ui?node=input']") |> render_click()
  end

  defp search(view, query) do
    view |> form("#example-records-toolbar-search-form", %{"query" => query}) |> render_change()
  end

  defp select_first_record(view) do
    search(view, "R-001")
    view |> element("#example-records-table-R-001") |> render_click()
  end

  defp select_r173(view) do
    view |> element("#example-records-table-R-173 button") |> render_click()
  end

  defp submit_blank_name(view) do
    render_patch(view, "/ui?node=field")
    view |> form("#sample-form", %{"sample" => %{"name" => ""}}) |> render_submit()
  end
end
