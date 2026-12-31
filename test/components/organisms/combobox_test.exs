defmodule Armature.Components.Organisms.ComboboxTest do
  use Armature.ComponentsCase, async: true
  alias Armature.Components.Organisms

  describe "combobox" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.combobox
            id="customer"
            name="customer_id"
            value="2"
            selected_label="Grace Hopper"
            label="Customer"
            hint="Search by name."
            errors={["Choose a customer."]}
            search_event="customer-search"
            options={[
              {"Ada Lovelace", "1", "ada@example.com"},
              {"Grace Hopper", "2"}
            ]}
          />
          <Organisms.combobox
            id="owner"
            name="owner_id"
            label="Owner"
            search_event="owner-search"
            options={[]}
            no_matches_text="Aucun résultat"
            clear_label="Effacer"
            results_text={fn count -> "#{count} trouvés" end}
          />
          """
        end)

      %{doc: doc}
    end

    test "the input is a combobox with list autocomplete that controls a listbox", %{doc: doc} do
      assert present?(
               doc,
               "input#customer[role=combobox][aria-autocomplete=list][aria-expanded=false][aria-controls=customer-listbox][autocomplete=off]"
             )
    end

    test "the input has no name to submit", %{doc: doc} do
      refute present?(doc, "input#customer[name]")
    end

    test "the input is labelled by its label", %{doc: doc} do
      assert text(doc, "label[for=customer]") == "Customer"
    end

    test "the input shows the chosen option's words", %{doc: doc} do
      assert present?(doc, "input#customer[value='Grace Hopper']")
    end

    test "the form submits the chosen option's value", %{doc: doc} do
      assert present?(doc, "input#customer-value[type=hidden][name=customer_id][value='2']")
    end

    test "the form submits an empty value when there is no choice", %{doc: doc} do
      assert present?(doc, "input#owner-value[type=hidden][name=owner_id][value='']")
    end

    test "is described by its hint before its errors", %{doc: doc} do
      assert present?(doc, "input#customer[aria-describedby='customer-hint customer-errors']")
    end

    test "is invalid only while it has errors", %{doc: doc} do
      assert present?(doc, "input#customer[aria-invalid=true]")
      refute present?(doc, "input#owner[aria-invalid]")
    end

    test "the popup is a listbox named by the label", %{doc: doc} do
      assert present?(
               doc,
               "#customer-popup[popover=manual] > ul#customer-listbox[role=listbox][aria-label=Customer]"
             )
    end

    test "a record is an unselected option that carries its value for the hook", %{doc: doc} do
      assert present?(
               doc,
               "li#customer-option-0[role=option][aria-selected=false][data-value='1'][data-label='Ada Lovelace']"
             )
    end

    test "an option is described by its detail", %{doc: doc} do
      assert present?(doc, "li#customer-option-0[aria-describedby=customer-option-0-detail]")
      assert text(doc, "#customer-option-0-detail") == "ada@example.com"
    end

    test "an option without a detail has no description", %{doc: doc} do
      refute present?(doc, "#customer-option-1[aria-describedby]")
    end

    test "a popup with options shows no empty words", %{doc: doc} do
      refute present?(doc, "#customer-popup .armature-combobox-empty")
    end

    test "a popup without options reads a supplied no_matches_text", %{doc: doc} do
      assert text(doc, "#owner-popup .armature-combobox-empty") == "Aucun résultat"
    end

    test "a popup without records renders no option", %{doc: doc} do
      refute present?(doc, "#owner-listbox [role=option]")
    end

    test "carries its search event to the combobox hook", %{doc: doc} do
      assert present?(
               doc,
               "#customer-combobox[phx-hook=ArmatureCombobox][data-search-event=customer-search]"
             )
    end

    test "the hook gets the count to announce", %{doc: doc} do
      assert present?(doc, "#customer-combobox[data-results='2 results']")
    end

    test "the hook gets the no-matches words to announce when there are no options", %{doc: doc} do
      assert present?(doc, "#owner-combobox[data-results='Aucun résultat']")
    end

    test "announces in a status the redraw leaves alone", %{doc: doc} do
      assert present?(doc, "#customer-status[role=status][phx-update=ignore]")
    end

    test "the count announced comes from results_text when one is given" do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.combobox
            id="team"
            name="team_id"
            label="Team"
            search_event="team-search"
            options={[{"Blue", "1"}, {"Green", "2"}]}
            results_text={fn count -> "#{count} trouvés" end}
          />
          """
        end)

      assert present?(doc, "#team-combobox[data-results='2 trouvés']")
    end

    test "the clear button is out of the Tab order", %{doc: doc} do
      assert present?(doc, "button#customer-clear[tabindex='-1']")
    end

    test "the clear button shows only while there is a choice", %{doc: doc} do
      assert present?(doc, "button#customer-clear:not([hidden])")
      assert present?(doc, "button#owner-clear[hidden]")
    end

    test "the clear button reads Clear by default", %{doc: doc} do
      assert text(doc, "#customer-clear") == "Clear"
    end

    test "the clear button reads a supplied clear_label", %{doc: doc} do
      assert text(doc, "#owner-clear") == "Effacer"
    end

    test "needs an id when no form field is given" do
      assert_raise ArgumentError, ~r/combobox requires an id/, fn ->
        document(fn assigns ->
          ~H"""
          <Organisms.combobox
            name="customer_id"
            label="Customer"
            search_event="customer-search"
            options={[]}
          />
          """
        end)
      end
    end
  end
end
