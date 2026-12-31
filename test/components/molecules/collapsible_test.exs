defmodule Armature.Components.Molecules.CollapsibleTest do
  use Armature.ComponentsCase, async: true
  alias Armature.Components.Molecules

  describe "collapsible" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.collapsible id="shipping" label="Shipping" open event="section">
            <p>Two working days.</p>
          </Molecules.collapsible>
          <Molecules.collapsible id="returns" label="Returns" event="section">
            <p>Thirty days.</p>
          </Molecules.collapsible>
          """
        end)

      %{doc: doc}
    end

    test "an open section's button is expanded", %{doc: doc} do
      assert present?(doc, "#shipping > button#shipping-button[aria-expanded=true]")
    end

    test "an open section's button controls the content below it", %{doc: doc} do
      assert present?(doc, "#shipping > button#shipping-button[aria-controls=shipping-content]")
      assert text(doc, "#shipping > #shipping-content") == "Two working days."
    end

    test "the button is named by the section's label", %{doc: doc} do
      assert text(doc, "#shipping-button") == "Shipping"
    end

    test "a closed section's button is collapsed", %{doc: doc} do
      assert present?(doc, "#returns-button[aria-expanded=false]")
    end

    test "a closed section's button still points at its content", %{doc: doc} do
      assert present?(doc, "#returns-button[aria-controls=returns-content]")
    end

    test "a closed section renders no content", %{doc: doc} do
      refute present?(doc, "#returns-content")
    end

    test "the button sends the event with the section's id", %{doc: doc} do
      assert present?(doc, "#returns-button[phx-click=section][phx-value-id=returns]")
    end
  end
end
