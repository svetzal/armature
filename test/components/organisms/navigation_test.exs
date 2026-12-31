defmodule Armature.Components.Organisms.NavigationTest do
  use Armature.ComponentsCase, async: true
  alias Armature.Components.Organisms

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
end
