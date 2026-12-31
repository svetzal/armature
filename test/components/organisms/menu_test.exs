defmodule Armature.Components.Organisms.MenuTest do
  use Armature.ComponentsCase, async: true
  alias Armature.Components.Organisms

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
end
