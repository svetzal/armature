defmodule Armature.Catalogue.CatalogueLiveTest do
  use Armature.CataloguePageCase, async: true

  alias Armature.Catalogue.Fonts

  defmodule NoExamples do
    @behaviour Armature.Catalogue.Examples
    @impl true
    def examples(_id), do: []
  end

  @consumer [
    registry: Example.Catalogue.Registry,
    examples: Example.Catalogue.Examples,
    title: "Example library",
    path: "/nested/ui"
  ]

  describe "fonts for previews" do
    test "the font stylesheet is served as CSS" do
      assert Fonts.content_type("armature-fonts.css") == {:ok, "text/css"}
    end

    for weight <- [400, 600] do
      test "the Barlow #{weight} face is served as WOFF2" do
        assert Fonts.content_type("fonts/barlow-#{unquote(weight)}.woff2") ==
                 {:ok, "font/woff2"}
      end
    end

    test "no other file is served" do
      for path <- ~w(armature.css fonts/OFL.txt ../mix.exs) do
        assert Fonts.content_type(path) == :error
      end
    end

    test "previews link the stylesheet below the catalogue's own path" do
      doc = %{"node" => "app_shell"} |> open(path: "/second") |> document()

      assert srcdoc(doc) =~ ~s(href="/second/armature-fonts/armature-fonts.css")
    end
  end

  describe "catalogue shell" do
    setup do
      %{doc: %{"node" => "button"} |> open() |> document()}
    end

    test "rail renders the library sections nav", %{doc: doc} do
      assert present?(doc, "#armature-catalogue-rail nav[aria-label='Library sections']")
    end

    test "rail renders the library eyebrow", %{doc: doc} do
      assert text(doc, "#armature-catalogue-rail > .armature-eyebrow") == "Library"
    end

    test "rail renders the brand caption", %{doc: doc} do
      assert text(doc, "#armature-catalogue-rail .armature-side-nav-brand small") =~ "catalogue"
    end

    test "current level is marked", %{doc: doc} do
      assert present?(doc, "#catalogue-level-atom[aria-current=page]")
    end

    test "current component is marked", %{doc: doc} do
      assert present?(doc, "#catalogue-node-button[aria-current=page]")
    end

    test "current component is selected in the picker", %{doc: doc} do
      assert present?(
               doc,
               "#catalogue-components-choice option[value='/ui?node=button'][selected]"
             )
    end

    test "main is labelled by the node heading", %{doc: doc} do
      assert present?(doc, "main[aria-labelledby=armature-catalogue-heading-button]")
    end

    test "skip link targets the node heading", %{doc: doc} do
      assert present?(doc, "a.armature-skip-link[href='#armature-catalogue-heading-button']")
    end

    test "the heading can take focus when it mounts", %{doc: doc} do
      assert present?(doc, "#armature-catalogue-heading-button[tabindex='-1'][phx-mounted]")
    end

    test "page heading eyebrow shows the level path", %{doc: doc} do
      assert text(doc, ".armature-page-heading .armature-eyebrow") == "Library / Atoms"
    end

    test "the inline catalogue presentation sits in its own cascade layer", %{doc: doc} do
      assert text(doc, "style#armature-catalogue-stylesheet") =~ "@layer armature.catalogue"
    end

    test "the inline catalogue presentation styles the explorer", %{doc: doc} do
      assert text(doc, "style#armature-catalogue-stylesheet") =~ ".armature-catalogue-explorer"
    end

    test "components picker is labelled", %{doc: doc} do
      assert text(doc, "label[for=catalogue-components-choice]") == "Components"
    end

    test "components picker lists only the current level", %{doc: doc} do
      assert levels(doc) == ["atom"]
    end

    test "brand link leads to the index", %{doc: doc} do
      assert present?(doc, ".armature-side-nav-brand a[href='/ui']")
    end

    test "grouped navigation sits inside the layout it collapses against", %{doc: doc} do
      assert count(
               doc,
               ".armature-app-shell-content .armature-grouped-nav > .armature-grouped-nav-picker"
             ) == 1
    end
  end

  describe "a chosen level" do
    setup do
      %{doc: %{"level" => "organism"} |> open() |> document()}
    end

    test "is marked current", %{doc: doc} do
      assert present?(doc, "#catalogue-level-organism[aria-current=page]")
    end

    test "filters the component list to itself", %{doc: doc} do
      assert levels(doc) == ["organism"]
    end
  end

  describe "choosing a destination" do
    setup do
      %{socket: open(%{"node" => "button"})}
    end

    test "patches to a component of the catalogue", %{socket: socket} do
      chosen = event(socket, "catalogue:choose", %{"destination" => "/ui?node=link"})

      assert {:live, :patch, %{to: "/ui?node=link"}} = chosen.redirected
    end

    test "ignores a destination outside the catalogue", %{socket: socket} do
      chosen =
        event(socket, "catalogue:choose", %{"destination" => "https://example.invalid/"})

      assert chosen.redirected == nil
    end
  end

  describe "full page examples" do
    setup do
      socket = open(%{"node" => "app_shell"})
      doc = document(socket)
      %{socket: socket, doc: doc, framed: doc |> srcdoc() |> LazyHTML.from_document()}
    end

    test "the catalogue page has one main landmark", %{doc: doc} do
      assert count(doc, "main") == 1
    end

    test "the preview iframe is titled after the example", %{doc: doc} do
      assert present?(doc, "iframe[title='app_shell: app_shell in use'][srcdoc]")
    end

    test "the framed document has one main", %{framed: framed} do
      assert count(framed, "main") == 1
    end

    test "the framed document renders the shell grid", %{framed: framed} do
      assert count(framed, ".armature-app-shell > .armature-app-shell-grid") == 1
    end

    test "the framed stylesheet carries the shell container query", %{framed: framed} do
      assert text(framed, "style") =~ "@container armature-shell (width < 520px)"
    end

    test "the isolated preview carries only the library stylesheet", %{framed: framed} do
      refute text(framed, "style") =~ "armature-catalogue"
    end

    test "the preview width control is a field", %{doc: doc} do
      assert present?(
               doc,
               "#catalogue-preview-form .armature-field label[for='catalogue-preview-width']"
             )
    end

    test "the preview width form does not borrow the theme switch", %{doc: doc} do
      refute present?(doc, "#catalogue-preview-form.armature-theme-switch")
    end

    test "the width picker offers a 375px choice", %{doc: doc} do
      assert text(doc, "#catalogue-preview-width option[value='375']") == "375px"
    end

    test "a preview starts at the full width", %{doc: doc} do
      assert present?(doc, "iframe[width='100%']")
    end

    test "choosing a width resizes the iframe", %{socket: socket} do
      assert socket |> choose_width("375") |> document() |> present?("iframe[width='375']")
    end

    test "choosing a width announces the new width", %{socket: socket} do
      assert socket
             |> choose_width("375")
             |> document()
             |> text("#catalogue-preview-status[role=status]") == "Preview width: 375px"
    end

    test "resizing keeps a single main on the page", %{socket: socket} do
      assert socket |> choose_width("375") |> document() |> count("main") == 1
    end

    test "an unknown width is ignored", %{socket: socket} do
      assert choose_width(socket, "7").assigns.preview_width == "wide"
    end
  end

  describe "an example with a wrapped header or footer" do
    setup do
      %{doc: %{"node" => "masthead"} |> open(@consumer) |> document()}
    end

    test "keeps a single main on the page", %{doc: doc} do
      assert count(doc, "main") == 1
    end

    test "keeps its landmarks out of the catalogue's page", %{doc: doc} do
      assert count(doc, "main header, main footer") == 0
    end

    test "renders whole in an isolated document", %{doc: doc} do
      framed = doc |> srcdoc() |> LazyHTML.from_document()

      assert count(framed, ".example-frame > header") == 1
      assert count(framed, ".example-frame > footer") == 1
    end
  end

  describe "index" do
    setup do
      %{doc: %{} |> open() |> document()}
    end

    test "renders a single Component catalogue heading", %{doc: doc} do
      assert text(doc, "h1") == "Component catalogue"
      assert count(doc, "h1") == 1
    end

    test "groups components in level order", %{doc: doc} do
      assert levels(doc) == ~w(atom layout molecule organism template)
    end

    test "links to every registered node", %{doc: doc} do
      for node <- Armature.UI.Registry.nodes() do
        assert present?(doc, "#catalogue-node-#{node.id}[href='/ui?node=#{node.id}']")
      end
    end
  end

  describe "relationship navigation" do
    test "links to the components a node uses" do
      doc = %{"node" => "field"} |> open() |> document()

      assert present?(doc, "#catalogue-uses a[href='/ui?node=input']")
    end

    test "links back to the nodes that use a node" do
      doc = %{"node" => "input"} |> open() |> document()

      assert present?(doc, "#catalogue-used-by a[href='/ui?node=field']")
    end

    test "an unknown node falls back to the index" do
      doc = %{"node" => "unknown"} |> open() |> document()

      assert text(doc, "h1") == "Component catalogue"
    end

    test "an unknown node marks no component current" do
      doc = %{"node" => "unknown"} |> open() |> document()

      refute present?(doc, "nav[aria-label='Components'] [aria-current]")
    end
  end

  describe "every baseline node" do
    setup do
      socket = open(%{})

      pages =
        for node <- Armature.UI.Registry.nodes() do
          {node.id, socket |> visit(%{"node" => to_string(node.id)}) |> document()}
        end

      %{pages: pages}
    end

    test "renders examples", %{pages: pages} do
      for {id, doc} <- pages do
        assert present?(doc, "#catalogue-examples article"), "#{id} shows no example"
        refute present?(doc, "#catalogue-no-examples"), "#{id} says it has no example"
      end
    end

    test "renders usage notes", %{pages: pages} do
      for {id, doc} <- pages do
        assert text(doc, "#catalogue-usage") =~ "Example usage notes.", "#{id} shows no usage"
      end
    end
  end

  test "missing examples are explained in words" do
    doc = %{"node" => "button"} |> open(examples: NoExamples) |> document()

    assert text(doc, "#catalogue-no-examples") == "No examples supplied for this component."
  end

  describe "theme control" do
    setup do
      %{socket: open(%{})}
    end

    # Auto sets no attribute, so the consumer's own :root tokens apply.
    test "auto sets no theme attribute", %{socket: socket} do
      refute socket |> document() |> present?("#armature-catalogue[data-armature-theme]")
    end

    test "explicit themes set the theme attribute", %{socket: socket} do
      for theme <- ~w(dark light) do
        assert socket |> choose_theme(theme) |> document() |> themed?(theme)
      end
    end

    test "returning to auto clears the theme attribute", %{socket: socket} do
      doc = socket |> choose_theme("dark") |> choose_theme("auto") |> document()

      refute present?(doc, "#armature-catalogue[data-armature-theme]")
    end

    test "an unknown theme leaves the chosen theme", %{socket: socket} do
      assert socket
             |> choose_theme("dark")
             |> choose_theme("unknown")
             |> document()
             |> themed?("dark")
    end
  end

  test "example state persists across navigation" do
    doc =
      %{"node" => "button"}
      |> open()
      |> event("example:action", %{})
      |> visit(%{"node" => "field"})
      |> visit(%{"node" => "button"})
      |> document()

    assert text(doc, "p[role=status]") =~ "Activated 1 times."
  end

  describe "a consumer's registry" do
    setup do
      options = [usage: "A synthetic extension with a visible name."] ++ @consumer
      %{doc: %{"node" => "marker"} |> open(options) |> document()}
    end

    test "title is configurable", %{doc: doc} do
      assert text(doc, ".armature-side-nav-brand") =~ "Example library"
    end

    test "links nodes under its own path", %{doc: doc} do
      assert present?(
               doc,
               "#catalogue-node-marker[aria-current=page][href='/nested/ui?node=marker']"
             )

      assert present?(doc, "#catalogue-node-button[href='/nested/ui?node=button']")
    end

    test "renders consumer extension examples", %{doc: doc} do
      assert text(doc, "#example-extension") == "Example extension"
    end

    test "renders consumer extension usage notes", %{doc: doc} do
      assert text(doc, "#catalogue-usage") =~ "A synthetic extension with a visible name."
    end
  end

  defp srcdoc(doc) do
    [srcdoc] = doc |> LazyHTML.query("iframe") |> LazyHTML.attribute("srcdoc")
    srcdoc
  end

  defp levels(doc) do
    doc
    |> LazyHTML.query("nav[aria-label='Components'] section")
    |> LazyHTML.attribute("data-level")
  end

  defp choose_width(socket, width), do: event(socket, "catalogue:width", %{"width" => width})
  defp choose_theme(socket, theme), do: event(socket, "catalogue:theme", %{"theme" => theme})

  defp themed?(doc, theme),
    do: present?(doc, "#armature-catalogue[data-armature-theme='#{theme}']")
end
