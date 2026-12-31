defmodule Armature.Components.Molecules.RecordsTest do
  use Armature.ComponentsCase, async: true
  alias Armature.Components.Molecules

  describe "list_row" do
    setup do
      render_row = fn selected ->
        document(
          fn assigns ->
            ~H"""
            <ul role="listbox" aria-label="Trees">
              <Molecules.list_row id="alder" value="T-1" select_event="choose" selected={@selected}>
                Alder
                <:secondary>Deciduous</:secondary>
              </Molecules.list_row>
            </ul>
            """
          end,
          %{selected: selected}
        )
      end

      %{doc: render_row.(false), selected: render_row.(true)}
    end

    test "is a listbox option", %{doc: doc} do
      assert present?(doc, "ul[role=listbox] > li#alder[role=option]")
    end

    test "a click sends its value to the select event", %{doc: doc} do
      assert present?(doc, "#alder[phx-click=choose][phx-value-id=T-1]")
    end

    test "Enter sends its value to the select event", %{doc: doc} do
      assert present?(doc, "#alder[phx-keydown=choose][phx-key=Enter]")
    end

    test "is a Tab stop on its own", %{doc: doc} do
      assert present?(doc, "#alder[tabindex='0']")
    end

    test "is labelled by its content", %{doc: doc} do
      assert attribute(doc, "#alder", "aria-labelledby") == "alder-label"
    end

    test "renders its content as the label", %{doc: doc} do
      assert text(doc, "#alder-label") == "Alder"
    end

    test "is described by its secondary line", %{doc: doc} do
      assert attribute(doc, "#alder", "aria-describedby") == "alder-secondary"
    end

    test "renders its secondary line", %{doc: doc} do
      assert text(doc, "#alder-secondary.armature-list-secondary") == "Deciduous"
    end

    test "an unselected row is marked unselected", %{doc: doc} do
      assert present?(doc, "#alder[aria-selected=false]:not(.armature-row-selected)")
    end

    test "a selected row is marked selected", %{selected: doc} do
      assert present?(doc, "#alder[aria-selected=true].armature-row-selected")
    end
  end

  test "a list_row without a secondary line has no description" do
    doc =
      document(fn assigns ->
        ~H"""
        <Molecules.list_row id="birch" value="T-2" select_event="choose">Birch</Molecules.list_row>
        """
      end)

    refute present?(doc, "#birch[aria-describedby], #birch-secondary")
  end

  test "a list_row forwards other attributes" do
    doc =
      document(fn assigns ->
        ~H"""
        <Molecules.list_row id="cedar" value="T-3" select_event="choose" data-kind="evergreen">
          Cedar
        </Molecules.list_row>
        """
      end)

    assert present?(doc, "#cedar[data-kind=evergreen]")
  end

  test "facts associate each visible label with its value" do
    doc =
      document(fn assigns ->
        ~H"""
        <Molecules.facts>
          <:fact label="Identifier">R-001</:fact>
          <:fact label="Score">42</:fact>
        </Molecules.facts>
        """
      end)

    assert text(doc, "dl.armature-facts > div:first-child dt") == "Identifier"
    assert text(doc, "dl.armature-facts > div:first-child dd") == "R-001"
    assert text(doc, "dl.armature-facts > div:last-child dt") == "Score"
    assert text(doc, "dl.armature-facts > div:last-child dd") == "42"
  end
end
