defmodule Armature.Components.Molecules.HeadingsTest do
  use Armature.ComponentsCase, async: true
  alias Armature.Components.Atoms
  alias Armature.Components.Molecules

  describe "breadcrumb" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.breadcrumb id="trail">
            <:item navigate="/customers">Customers</:item>
            <:item patch="/customers/ada">Ada Lovelace</:item>
            <:item href="/ignored">Invoice 42</:item>
          </Molecules.breadcrumb>
          <Molecules.breadcrumb id="short" label="Fil d'Ariane">
            <:item>Home</:item>
          </Molecules.breadcrumb>
          """
        end)

      %{doc: doc}
    end

    test "is a navigation landmark named Breadcrumb by default", %{doc: doc} do
      assert present?(doc, "nav#trail[aria-label=Breadcrumb]")
    end

    test "holds its items in an ordered list", %{doc: doc} do
      assert present?(doc, "nav#trail > ol > li")
      assert doc |> LazyHTML.query("#trail li") |> Enum.count() == 3
    end

    test "the ancestors link to their pages in order", %{doc: doc} do
      assert present?(doc, "#trail li:nth-child(1) > a.armature-link[href='/customers']")
      assert present?(doc, "#trail li:nth-child(2) > a.armature-link[href='/customers/ada']")
      assert text(doc, "#trail li:nth-child(1) > a") == "Customers"
      assert text(doc, "#trail li:nth-child(2) > a") == "Ada Lovelace"
    end

    test "the current page is plain text marked as the current page", %{doc: doc} do
      assert present?(doc, "#trail li:last-child > span[aria-current=page]")
      assert text(doc, "#trail li:last-child") == "Invoice 42"
      refute present?(doc, "#trail li:last-child a")
    end

    test "a separator hidden from assistive technology follows each ancestor only", %{doc: doc} do
      assert doc
             |> LazyHTML.query("#trail li > a + .armature-icon[aria-hidden=true]")
             |> Enum.count() == 2

      refute present?(doc, "#trail li:last-child .armature-icon")
    end

    test "takes a given name", %{doc: doc} do
      assert present?(doc, "nav#short[aria-label=\"Fil d'Ariane\"]")
    end

    test "a trail of one item shows only the current page", %{doc: doc} do
      assert doc |> LazyHTML.query("#short li") |> Enum.count() == 1
      assert present?(doc, "#short li > span[aria-current=page]")
      refute present?(doc, "#short a, #short .armature-icon")
    end
  end

  describe "page_heading description" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.page_heading
            id="records-heading"
            title="Records"
            description="Every synthetic record in the catalogue."
          />
          """
        end)

      %{doc: doc}
    end

    test "says what the page is for", %{doc: doc} do
      assert text(doc, ".armature-page-heading-description") ==
               "Every synthetic record in the catalogue."
    end

    test "follows the title", %{doc: doc} do
      assert present?(doc, "h1#records-heading + p.armature-page-heading-description")
    end
  end

  test "a page heading renders no description without one" do
    doc =
      document(fn assigns ->
        ~H"""
        <Molecules.page_heading id="plain-heading" title="Records" />
        """
      end)

    refute present?(doc, ".armature-page-heading-description")
  end

  describe "record_header" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.record_header
            id="record"
            title="Record R-1"
            context="Example collection"
            status="Ready"
          >
            <:actions><Atoms.button>Update</Atoms.button></:actions>
          </Molecules.record_header>
          """
        end)

      %{doc: doc}
    end

    test "renders the heading", %{doc: doc} do
      assert text(doc, "header#record h2#record-heading") == "Record R-1"
    end

    test "renders the context", %{doc: doc} do
      assert text(doc, "header p") == "Example collection"
    end

    test "renders the status", %{doc: doc} do
      assert text(doc, "header .armature-status") == "Ready"
    end

    test "renders the actions", %{doc: doc} do
      assert text(doc, "header button") == "Update"
    end

    test "a minimal header renders only its heading" do
      doc = document(&Molecules.record_header/1, %{id: "minimal", title: "Record"})
      refute present?(doc, "p, .armature-status, button")
    end
  end
end
