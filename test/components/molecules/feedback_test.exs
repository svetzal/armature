defmodule Armature.Components.Molecules.FeedbackTest do
  use Armature.ComponentsCase, async: true
  alias Armature.Components.Atoms
  alias Armature.Components.Molecules

  describe "notice" do
    @notice_tones ~w(neutral success warning error)

    test "error results use role alert" do
      doc = notice_document("error", true)
      assert present?(doc, "#feedback[role=alert][aria-atomic=true]")
    end

    test "non-error results use role status" do
      for tone <- @notice_tones -- ["error"] do
        doc = notice_document(tone, true)
        assert present?(doc, "#feedback[role=status][aria-atomic=true]")
      end
    end

    test "static guidance carries no live region" do
      for tone <- @notice_tones do
        doc = notice_document(tone, false)
        refute present?(doc, "#feedback[role], #feedback[aria-live], #feedback[aria-atomic]")
      end
    end

    test "renders the title" do
      for tone <- @notice_tones, result <- [false, true] do
        doc = notice_document(tone, result)
        assert text(doc, ".armature-notice-title") == "Outcome"
      end
    end

    test "renders actions" do
      for tone <- @notice_tones, result <- [false, true] do
        doc = notice_document(tone, result)
        assert text(doc, "button#continue[type=button]") == "Continue"
      end
    end
  end

  test "notices render without a title or actions" do
    doc =
      document(fn assigns ->
        ~H"""
        <Molecules.notice id="guidance">Supporting information</Molecules.notice>
        """
      end)

    refute present?(doc, ".armature-notice-title, .armature-notice-actions")
    assert text(doc, "#guidance") == "Supporting information"
  end

  describe "an untitled notice's tone" do
    setup do
      notice = fn tone, words ->
        document(
          fn assigns ->
            ~H"""
            <Molecules.notice id="untitled" tone={@tone} tone_text={@words}>
              Check the address.
            </Molecules.notice>
            """
          end,
          %{tone: tone, words: words}
        )
      end

      %{notice: notice}
    end

    test "shows a tone icon for each non-neutral tone", %{notice: notice} do
      for {tone, path} <- [
            {"success", "m16 9-5.5 5.5L8 12"},
            {"warning", "M12 9v4"},
            {"error", "12.01"}
          ] do
        doc = notice.(tone, nil)
        assert present?(doc, "#untitled > .armature-icon[aria-hidden=true] svg")

        assert doc |> LazyHTML.query("#untitled > .armature-icon") |> LazyHTML.to_html() =~ path
      end
    end

    test "says its tone in words for assistive technology", %{notice: notice} do
      for {tone, words} <- [{"success", "Success"}, {"warning", "Warning"}, {"error", "Error"}] do
        doc = notice.(tone, nil)

        assert text(doc, "#untitled > .armature-notice-body > .armature-sr-only:first-child") ==
                 words
      end
    end

    test "takes its tone words from tone_text", %{notice: notice} do
      doc = notice.("warning", "Attention")
      assert text(doc, "#untitled .armature-sr-only") == "Attention"
    end

    test "a neutral notice has no icon", %{notice: notice} do
      doc = notice.("neutral", nil)
      refute present?(doc, "#untitled .armature-icon")
    end

    test "a neutral notice has no tone words", %{notice: notice} do
      doc = notice.("neutral", nil)
      refute present?(doc, "#untitled .armature-sr-only")
    end
  end

  test "a titled notice says its tone before its title" do
    doc = notice_document("error", true)

    assert text(
             doc,
             "#feedback > .armature-notice-body > .armature-sr-only + .armature-notice-title"
           ) ==
             "Outcome"
  end

  describe "confirm_dialog" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.confirm_dialog
            id="remove"
            open
            title="Remove Alder?"
            confirm_label="Remove"
            on_confirm="remove"
            on_cancel="keep"
            tone="error"
            return_focus="records-heading"
          >
            Alder leaves the list.
          </Molecules.confirm_dialog>
          <Molecules.confirm_dialog
            id="closed"
            title="Publish?"
            confirm_label="Publish"
            on_confirm="publish"
            on_cancel="keep"
          >
            The page goes live.
          </Molecules.confirm_dialog>
          """
        end)

      %{doc: doc}
    end

    test "is a native dialog with the alertdialog role", %{doc: doc} do
      assert present?(doc, "dialog#remove[role=alertdialog][phx-hook=ArmatureDialog]")
    end

    test "is named by its title", %{doc: doc} do
      assert text(doc, "dialog#remove h2#remove-title") == "Remove Alder?"
      assert present?(doc, "dialog#remove[aria-labelledby=remove-title]")
    end

    test "is described by its explanation", %{doc: doc} do
      assert text(doc, "#remove-description") == "Alder leaves the list."
      assert present?(doc, "dialog#remove[aria-describedby=remove-description]")
    end

    test "tells the hook whether it is open", %{doc: doc} do
      assert present?(doc, "dialog#remove[data-armature-open=true]")
      assert present?(doc, "dialog#closed[data-armature-open=false]")
    end

    test "leaves out the native open attribute", %{doc: doc} do
      refute present?(doc, "dialog[open]")
    end

    test "puts Cancel before Confirm", %{doc: doc} do
      assert text(doc, "#remove button:first-of-type") == "Cancel"
    end

    test "Cancel sends its event", %{doc: doc} do
      assert present?(doc, "button#remove-cancel[phx-click=keep]")
    end

    test "Cancel is a secondary button", %{doc: doc} do
      assert present?(doc, "button#remove-cancel.armature-button-secondary")
    end

    test "marks Cancel as the button that dismisses the dialog", %{doc: doc} do
      assert present?(doc, "button#remove-cancel[data-armature-dismiss]")
    end

    test "Confirm sends its event", %{doc: doc} do
      assert text(doc, "button#remove-confirm[phx-click=remove]") == "Remove"
    end

    test "gives a destructive Confirm the error tone", %{doc: doc} do
      assert present?(doc, "button#remove-confirm.armature-button-error")
      refute present?(doc, "button#closed-confirm.armature-button-error")
    end

    test "names where focus goes when its opener is gone", %{doc: doc} do
      assert present?(doc, "dialog#remove[data-armature-return-focus=records-heading]")
      refute present?(doc, "dialog#closed[data-armature-return-focus]")
    end
  end

  describe "empty_state" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.empty_state id="no-items" title="No items yet" data-region="items">
            <p>Items you add appear here.</p>
            <:actions><Atoms.button id="add-item">Add an item</Atoms.button></:actions>
          </Molecules.empty_state>
          """
        end)

      %{doc: doc}
    end

    test "says what is missing in its title", %{doc: doc} do
      assert text(doc, "#no-items .armature-empty-state-title") == "No items yet"
    end

    test "explains the empty region in words", %{doc: doc} do
      assert text(doc, "#no-items .armature-empty-state-description") ==
               "Items you add appear here."
    end

    test "offers its actions", %{doc: doc} do
      assert text(doc, "#no-items .armature-empty-state-actions button#add-item") ==
               "Add an item"
    end

    test "is not a live region", %{doc: doc} do
      refute present?(doc, "#no-items[role], #no-items[aria-live], #no-items [aria-live]")
    end

    test "forwards other attributes to its outer element", %{doc: doc} do
      assert present?(doc, "#no-items[data-region=items]")
    end
  end

  describe "an empty state without a title" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.empty_state id="no-leads">
            Enquiries from your website appear here as they arrive.
          </Molecules.empty_state>
          """
        end)

      %{doc: doc}
    end

    test "says what the empty region means in its one message", %{doc: doc} do
      assert text(doc, "#no-leads .armature-empty-state-description") ==
               "Enquiries from your website appear here as they arrive."
    end

    test "renders no title", %{doc: doc} do
      refute present?(doc, "#no-leads .armature-empty-state-title")
    end

    test "adds no heading", %{doc: doc} do
      refute present?(doc, "#no-leads :is(h1, h2, h3, h4, h5, h6, [role=heading])")
    end
  end

  test "an empty state renders no actions region without actions" do
    doc =
      document(fn assigns ->
        ~H"""
        <Molecules.empty_state title="Nothing here">No records exist yet.</Molecules.empty_state>
        """
      end)

    refute present?(doc, ".armature-empty-state-actions")
  end

  defp notice_document(tone, result) do
    document(
      fn assigns ->
        ~H"""
        <Molecules.notice id="feedback" tone={@tone} result={@result} title="Outcome">
          Explained in words
          <:actions><Atoms.button id="continue">Continue</Atoms.button></:actions>
        </Molecules.notice>
        """
      end,
      %{tone: tone, result: result}
    )
  end
end
