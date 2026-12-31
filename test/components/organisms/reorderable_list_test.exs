defmodule Armature.Components.Organisms.ReorderableListTest do
  use Armature.ComponentsCase, async: true
  alias Armature.Components.Organisms

  describe "reorderable_list" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.reorderable_list id="queues" label="Queue order" reorder_event="reorder">
            <:item id="q-inbox" label="Inbox">Inbox <em>12 open</em></:item>
            <:item id="q-invoices" label="Invoices">Invoices</:item>
          </Organisms.reorderable_list>
          <Organisms.reorderable_list
            id="worded"
            label="Ordre"
            reorder_event="reorder"
            move_text="Déplacer %{label}"
            hint_text="Espace pour saisir."
            picked_text="Saisi %{label}."
            moved_text="Déplacé %{label}."
            dropped_text="Déposé %{label}."
            cancelled_text="Annulé %{label}."
          >
            <:item id="w-one" label="Un">Un</:item>
          </Organisms.reorderable_list>
          """
        end)

      %{doc: doc}
    end

    test "is a list named by its label", %{doc: doc} do
      assert attribute(doc, "ol#queues-list[role=list]", "aria-label") == "Queue order"
    end

    test "is described by a visible hint", %{doc: doc} do
      assert attribute(doc, "#queues-list", "aria-describedby") == "queues-hint"
      assert text(doc, "p#queues-hint.armature-hint") =~ "To move an item, press Space or Enter"
    end

    test "each item is a list item with its position in the given order", %{doc: doc} do
      assert present?(doc, "#queues-list > li#q-inbox[data-armature-position='1']")
      assert present?(doc, "#queues-list > li#q-invoices[data-armature-position='2']")
    end

    test "each item carries its label for the hook", %{doc: doc} do
      assert present?(doc, "#queues-list > li#q-inbox[data-label=Inbox]")
      assert present?(doc, "#queues-list > li#q-invoices[data-label=Invoices]")
    end

    test "an item renders the caller's content", %{doc: doc} do
      assert text(doc, "#q-inbox .armature-reorderable-content em") == "12 open"
    end

    test "each item's move button is an unpressed toggle", %{doc: doc} do
      assert present?(
               doc,
               "#q-invoices > button#q-invoices-move[data-armature-move][aria-pressed=false]"
             )
    end

    test "each item's move button is named for it", %{doc: doc} do
      assert text(doc, "#q-invoices-move .armature-sr-only") == "Move Invoices"
    end

    test "each item's move button is described by the hint", %{doc: doc} do
      assert attribute(doc, "#q-invoices-move", "aria-describedby") == "queues-hint"
    end

    test "the move button's icon is decorative", %{doc: doc} do
      assert present?(doc, "#q-invoices-move .armature-icon[aria-hidden=true]")
    end

    test "carries its reorder event to the reorderable list hook", %{doc: doc} do
      assert attribute(doc, "#queues", "phx-hook") == "ArmatureReorderableList"
      assert attribute(doc, "#queues", "data-reorder-event") == "reorder"
    end

    test "carries the words that announce a move", %{doc: doc} do
      assert attribute(doc, "#queues", "data-moved") ==
               "Moved %{label} to position %{position} of %{count}."
    end

    test "carries the words that announce a cancelled move", %{doc: doc} do
      assert attribute(doc, "#queues", "data-cancelled") =~ "is back at position"
    end

    test "announces in a polite status the redraw leaves alone", %{doc: doc} do
      assert present?(
               doc,
               "#queues-status.armature-sr-only[role=status][aria-live=polite][phx-update=ignore]"
             )
    end

    test "every word is a parameter", %{doc: doc} do
      assert text(doc, "#w-one-move .armature-sr-only") == "Déplacer Un"
      assert text(doc, "#worded-hint") == "Espace pour saisir."
      assert attribute(doc, "#worded", "data-picked") == "Saisi %{label}."
      assert attribute(doc, "#worded", "data-moved") == "Déplacé %{label}."
      assert attribute(doc, "#worded", "data-dropped") == "Déposé %{label}."
      assert attribute(doc, "#worded", "data-cancelled") == "Annulé %{label}."
    end
  end
end
