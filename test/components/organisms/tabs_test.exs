defmodule Armature.Components.Organisms.TabsTest do
  use Armature.ComponentsCase, async: true
  alias Armature.Components.Organisms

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
end
