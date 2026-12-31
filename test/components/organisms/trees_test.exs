defmodule Armature.Components.Organisms.TreesTest do
  use Armature.ComponentsCase, async: true
  alias Armature.Components.Organisms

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
end
