defmodule Armature.Components.MoleculesTest do
  use Armature.ComponentsCase, async: true
  alias Armature.Components.Atoms
  alias Armature.Components.Molecules

  describe "field with hint and errors" do
    setup do
      docs =
        for type <- ~w(text select textarea checkbox switch) do
          doc =
            document(
              fn assigns ->
                ~H"""
                <p id="external">Supporting text</p>
                <Molecules.field
                  id="sample"
                  name="sample"
                  value="first"
                  label="Sample"
                  type={@type}
                  hint="A hint"
                  errors={["Check this value"]}
                  aria-describedby="external sample-hint"
                  options={[{"First", "first"}]}
                />
                """
              end,
              %{type: type}
            )

          tag = if type in ~w(text checkbox switch), do: "input", else: type
          {tag, doc}
        end

      %{docs: docs}
    end

    test "binds a visible label to the control", %{docs: docs} do
      for {_tag, doc} <- docs, do: assert(text(doc, "label[for=sample]") == "Sample")
    end

    test "marks the control invalid when errors exist", %{docs: docs} do
      for {tag, doc} <- docs do
        assert present?(doc, "#{tag}#sample[name=sample][aria-invalid=true]")
      end
    end

    test "appends the errors id to the caller's aria-describedby", %{docs: docs} do
      for {_tag, doc} <- docs do
        assert attribute(doc, "#sample", "aria-describedby") ==
                 "external sample-hint sample-errors"
      end
    end

    test "every described-by id exists in the document", %{docs: docs} do
      for {_tag, doc} <- docs, do: assert_descriptions_exist(doc, "#sample")
    end

    test "renders the error text", %{docs: docs} do
      for {_tag, doc} <- docs, do: assert(text(doc, "#sample-errors") == "Check this value")
    end
  end

  describe "field descriptions" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.field id="valid" name="valid" label="Valid" aria-invalid="true" />
          <Molecules.field id="hinted" name="hinted" label="Hinted" hint="A hint" />
          <Molecules.field id="errored" name="errored" label="Errored" errors={["Required"]} />
          """
        end)

      %{doc: doc}
    end

    test "a valid field carries neither invalid state nor description", %{doc: doc} do
      refute present?(doc, "#valid[aria-invalid], #valid[aria-describedby]")
    end

    test "a hinted field without errors is not invalid", %{doc: doc} do
      refute present?(doc, "#hinted[aria-invalid]")
    end

    test "a hinted field is described by its hint", %{doc: doc} do
      assert attribute(doc, "#hinted", "aria-describedby") == "hinted-hint"
      assert_descriptions_exist(doc, "#hinted")
    end

    test "an errored field is described by its errors", %{doc: doc} do
      assert attribute(doc, "#errored", "aria-describedby") == "errored-errors"
      assert_descriptions_exist(doc, "#errored")
    end
  end

  describe "FormField errors" do
    test "derive the input identity from the form field" do
      for params <- [%{"name" => "", "_unused_name" => ""}, %{"name" => ""}] do
        doc = translated_form_field_document(params)
        assert present?(doc, "input#sample_name[name='sample[name]']")
        assert text(doc, "label[for=sample_name]") == "Name"
      end
    end

    test "are hidden for unused inputs" do
      doc = translated_form_field_document(%{"name" => "", "_unused_name" => ""})

      refute present?(doc, "#sample_name[aria-invalid=true]")
      refute present?(doc, "#sample_name-errors")
      assert_descriptions_exist(doc, "#sample_name")
    end

    test "are shown translated for used inputs" do
      doc = translated_form_field_document(%{"name" => ""})

      assert present?(doc, "#sample_name[aria-invalid=true]")
      assert text(doc, "#sample_name-errors") == "needs 2 characters"
      assert_descriptions_exist(doc, "#sample_name")
    end
  end

  describe "FormField attributes" do
    setup do
      form = to_form(%{"name" => "First"}, as: :sample, errors: [name: {"Invalid", []}])

      doc =
        document(
          fn assigns ->
            ~H"""
            <Molecules.field field={@form[:name]} label="Name" />
            <Molecules.field field={@form[:name]} id="override" name="other" value="Second" label="Other" />
            <Molecules.field
              field={@form[:name]}
              id="multi"
              type="select"
              multiple
              label="Choices"
              options={[{"First", "First"}]}
            />
            """
          end,
          %{form: form}
        )

      %{doc: doc}
    end

    test "take the value from the form", %{doc: doc} do
      assert present?(doc, "#sample_name[value=First]")
    end

    test "show the default error message", %{doc: doc} do
      assert text(doc, "#sample_name-errors") == "Invalid"
    end

    test "yield to explicit attributes", %{doc: doc} do
      assert present?(doc, "#override[name=other][value=Second]")
    end

    test "suffix a multiple select name with brackets", %{doc: doc} do
      assert present?(doc, "select#multi[multiple][name='sample[name][]']")
    end
  end

  describe "checkbox field" do
    @checkbox_values [
      {true, true},
      {"true", true},
      {false, false},
      {"false", false},
      {nil, false}
    ]

    test "checked state follows the form value" do
      for {value, checked?} <- @checkbox_values do
        doc = checkbox_field_document(value)
        assert present?(doc, "input#sample_accepted[checked]") == checked?
      end
    end

    test "the box submits true" do
      for {value, _checked?} <- @checkbox_values do
        doc = checkbox_field_document(value)
        assert present?(doc, "input#sample_accepted[type=checkbox][value=true]")
      end
    end

    test "places a hidden false before the box" do
      for {value, _checked?} <- @checkbox_values do
        doc = checkbox_field_document(value)

        [hidden, box] =
          doc |> LazyHTML.query("input[name='sample[accepted]']") |> LazyHTML.to_tree()

        assert {"type", "hidden"} in elem(hidden, 1)
        assert {"value", "false"} in elem(hidden, 1)
        assert {"type", "checkbox"} in elem(box, 1)
      end
    end

    test "renders one label right after the box in one row" do
      for {value, _checked?} <- @checkbox_values do
        doc = checkbox_field_document(value)

        assert present?(
                 doc,
                 ".armature-check > input#sample_accepted + label[for=sample_accepted]"
               )

        assert doc
               |> LazyHTML.query("label[for=sample_accepted]")
               |> LazyHTML.to_tree()
               |> length() ==
                 1
      end
    end

    # What a browser sends for an unticked and a ticked box, through Plug's
    # decoder. The hidden fallback relies on the later value winning.
    test "a later checkbox value wins over the hidden false when decoded" do
      assert Plug.Conn.Query.decode("sample[accepted]=false") == %{
               "sample" => %{"accepted" => "false"}
             }

      assert Plug.Conn.Query.decode("sample[accepted]=false&sample[accepted]=true") ==
               %{"sample" => %{"accepted" => "true"}}
    end
  end

  describe "switch field" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.field id="updates" name="updates" type="switch" label="Email me updates" checked />
          <Molecules.field id="plain" name="plain" type="checkbox" label="Plain" />
          """
        end)

      %{doc: doc}
    end

    test "is a checkbox with the switch role", %{doc: doc} do
      assert present?(
               doc,
               ".armature-check.armature-switch > input#updates[type=checkbox][role=switch]"
             )
    end

    test "puts its label after the control", %{doc: doc} do
      assert present?(doc, ".armature-switch > input#updates + label[for=updates]")
    end

    test "submits like a checkbox", %{doc: doc} do
      assert present?(doc, ".armature-switch input[type=hidden][name=updates][value=false]")
      assert present?(doc, "input#updates[name=updates][value=true][checked]")
    end

    test "a checkbox field has no switch role", %{doc: doc} do
      refute present?(doc, "#plain[role]")
      refute present?(doc, ".armature-switch #plain")
    end
  end

  describe "field trailing slot" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.field id="due" name="due" type="date" label="Due">
            <:trailing><button id="extra">Extra</button></:trailing>
          </Molecules.field>
          """
        end)

      %{doc: doc}
    end

    test "puts the trailing controls beside the input in one row", %{doc: doc} do
      assert present?(doc, ".armature-control-row > input#due[type=date] + button#extra")
    end

    test "keeps the field's label", %{doc: doc} do
      assert present?(doc, "label[for=due]")
    end
  end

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

  describe "radio_group" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.radio_group
            id="delivery"
            name="delivery"
            label="Delivery"
            hint="Pick one."
            value={:express}
            options={[
              {"Standard", "standard"},
              {"Express", "express"},
              [key: "Collect", value: "collect", disabled: true]
            ]}
          />
          <Molecules.radio_group
            id="contact"
            name="contact"
            label="Contact"
            options={[{"Email", "email"}]}
            errors={["Choose one."]}
            disabled
          />
          """
        end)

      %{doc: doc}
    end

    test "is a fieldset named by its legend", %{doc: doc} do
      assert text(doc, "fieldset#delivery.armature-radio-group > legend") == "Delivery"
    end

    test "renders each option as a labelled native radio", %{doc: doc} do
      for {label, value, index} <- [{"Standard", "standard", 0}, {"Express", "express", 1}] do
        assert present?(
                 doc,
                 "#delivery input#delivery-#{index}[type=radio][name=delivery][value=#{value}]"
               )

        assert text(doc, "label[for=delivery-#{index}]") == label
      end
    end

    test "checks the radio whose value matches", %{doc: doc} do
      assert present?(doc, "#delivery-1[checked]")
      refute present?(doc, "#delivery-0[checked]")
    end

    test "disables an option given as a keyword list", %{doc: doc} do
      assert present?(doc, "#delivery-2[value=collect][disabled]")
      refute present?(doc, "#delivery-0[disabled]")
    end

    test "the hint describes the group", %{doc: doc} do
      assert attribute(doc, "#delivery", "aria-describedby") == "delivery-hint"
    end

    test "the errors describe the group", %{doc: doc} do
      assert attribute(doc, "#contact", "aria-describedby") == "contact-errors"
      assert text(doc, "#contact-errors") == "Choose one."
    end

    test "every radio is invalid while errors show", %{doc: doc} do
      assert present?(doc, "#contact-0[aria-invalid=true]")
      refute present?(doc, "#delivery-0[aria-invalid]")
      refute present?(doc, "#contact-0[aria-describedby]")
    end

    test "disabled on the group disables the fieldset", %{doc: doc} do
      assert present?(doc, "fieldset#contact[disabled]")
      refute present?(doc, "fieldset#delivery[disabled]")
    end

    test "draws no cards by default", %{doc: doc} do
      refute present?(doc, "#delivery.armature-radio-cards")
      refute present?(doc, "#delivery .armature-radio-card")
    end

    test "options without descriptions render none", %{doc: doc} do
      refute present?(doc, "#delivery [aria-describedby]")
      refute present?(doc, "#delivery .armature-radio-description")
    end

    test "binds to a form field" do
      form = Phoenix.Component.to_form(%{"size" => "l"}, as: :sample)

      doc =
        document(
          fn assigns ->
            ~H"""
            <Molecules.radio_group field={@form[:size]} label="Size" options={[{"S", "s"}, {"L", "l"}]} />
            """
          end,
          %{form: form}
        )

      assert present?(
               doc,
               "fieldset#sample_size input#sample_size-1[name='sample[size]'][checked]"
             )
    end
  end

  describe "radio_group descriptions and cards" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.radio_group
            id="plan"
            name="plan"
            label="Plan"
            layout="cards"
            hint="Change it at any time."
            value="team"
            options={[
              [key: "Starter", value: "starter", description: "One site."],
              [key: "Team", value: "team"],
              [key: "Enterprise", value: "enterprise", description: "Needs a contract.", disabled: true]
            ]}
          />
          """
        end)

      %{doc: doc}
    end

    test "a description describes its own radio", %{doc: doc} do
      assert attribute(doc, "#plan-0", "aria-describedby") == "plan-0-description"
      assert text(doc, "p#plan-0-description.armature-radio-description") == "One site."
      assert attribute(doc, "#plan-2", "aria-describedby") == "plan-2-description"
    end

    test "an option without a description has none to point at", %{doc: doc} do
      refute present?(doc, "#plan-1[aria-describedby]")
      refute present?(doc, "#plan-1-description")
    end

    test "the group keeps its own hint", %{doc: doc} do
      assert attribute(doc, "#plan", "aria-describedby") == "plan-hint"
    end

    test "the cards layout draws each option as a card", %{doc: doc} do
      assert present?(doc, "fieldset#plan.armature-radio-group.armature-radio-cards")

      for index <- 0..2 do
        assert present?(doc, "#plan .armature-check.armature-radio-card > #plan-#{index}")
      end

      assert present?(doc, "#plan-1[checked]")
      assert present?(doc, "#plan-2[disabled]")
    end
  end

  describe "checkbox field overrides" do
    setup do
      form = to_form(%{"accepted" => false}, as: :sample)

      doc =
        document(
          fn assigns ->
            ~H"""
            <Molecules.field field={@form[:accepted]} type="checkbox" label="Locked" disabled />
            <Molecules.field
              field={@form[:accepted]}
              id="forced"
              type="checkbox"
              label="Forced"
              checked
            />
            """
          end,
          %{form: form}
        )

      %{doc: doc}
    end

    test "disabled checkbox fields disable their hidden fallback too", %{doc: doc} do
      assert present?(doc, "input[type=hidden][name='sample[accepted]'][disabled]")
      assert present?(doc, "input#sample_accepted[type=checkbox][disabled]")
    end

    test "an explicit checked attribute wins over the form value", %{doc: doc} do
      assert present?(doc, "input#forced[type=checkbox][checked]")
    end
  end

  test "plain fields require a stable id" do
    assert_raise ArgumentError, ~r/requires an id/, fn ->
      render_component(&Molecules.field/1, label: "Name", name: "name")
    end
  end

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

  describe "custom table" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.table_frame id="trees" caption="Trees">
            <:head>
              <Molecules.table_heading label="Name" sort_key="name" sort_event="order" sort_by="name" />
            </:head>
            <tbody>
              <tr>
                <th scope="row"><a href="/alder">Alder</a></th>
              </tr>
              <Molecules.table_detail id="notes" colspan={1} expanded={false}>
                Private note
              </Molecules.table_detail>
            </tbody>
          </Molecules.table_frame>
          """
        end)

      %{doc: doc}
    end

    test "sorting preserves native table navigation", %{doc: doc} do
      assert present?(doc, "#trees-scroll[tabindex='0'] table:not([role]):not([phx-hook])")
    end

    test "the active column exposes its order", %{doc: doc} do
      assert present?(doc, "th[scope=col][aria-sort=ascending] button[phx-value-key=name]")
    end

    test "a closed disclosure has an empty hidden target", %{doc: doc} do
      assert present?(doc, "tr#notes[hidden] td[colspan='1']")
      assert text(doc, "#notes") == ""
    end
  end

  describe "table_toolbar" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.table_toolbar
            id="tools"
            search_label="Find records"
            search_event="search"
            query="Example"
            total={200}
          >
            <:actions><Atoms.button>Export</Atoms.button></:actions>
          </Molecules.table_toolbar>
          """
        end)

      %{doc: doc}
    end

    test "binds its label to the search input", %{doc: doc} do
      assert text(doc, "label[for=tools-search]") == "Find records"
    end

    test "search form sends the search event with the query value", %{doc: doc} do
      assert present?(
               doc,
               "form#tools-search-form[phx-change=search] input#tools-search[type=search][name=query][value=Example]"
             )
    end

    test "count is a polite atomic status", %{doc: doc} do
      assert text(doc, "#tools-count[role=status][aria-live=polite][aria-atomic=true]") ==
               "200 results"
    end

    test "renders caller actions", %{doc: doc} do
      assert text(doc, ".armature-toolbar-actions button") == "Export"
    end

    test "attaches the ArmatureSearch hook", %{doc: doc} do
      assert present?(doc, "#tools[phx-hook=ArmatureSearch]")
    end

    test "the clear button names the search input it clears", %{doc: doc} do
      assert present?(doc, "#tools-clear[data-clears=tools-search]")
    end

    test "names the clear button with a supplied clear_label" do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.table_toolbar
            id="tools"
            search_event="search"
            query="Example"
            total={2}
            clear_label="Suche leeren"
          />
          """
        end)

      assert present?(doc, "#tools-clear[aria-label='Suche leeren']")
    end

    test "formats the count with a supplied count_label" do
      doc =
        document(
          fn assigns ->
            ~H"""
            <Molecules.table_toolbar
              id="tools"
              search_event="search"
              total={1200}
              count_label={@count_label}
            />
            """
          end,
          %{count_label: fn total -> "Ergebnisse: #{total}" end}
        )

      assert text(doc, "#tools-count") == "Ergebnisse: 1200"
    end
  end

  describe "pagination" do
    @page_boundaries [
      {1, 80, 1, 25, 2000, true, false},
      {2, 80, 26, 50, 2000, false, false},
      {80, 80, 1976, 2000, 2000, false, true},
      {1, 1, 0, 0, 0, true, true}
    ]

    test "names the page navigation" do
      assert present?(
               pagination_document(1, 80, 1, 25, 2000),
               "nav#pages[aria-label='Table pages']"
             )
    end

    test "previous sends the preceding page number" do
      doc = pagination_document(2, 80, 26, 50, 2000)

      assert present?(
               doc,
               "button#pages-previous[phx-click=page][phx-value-page='1']"
             )
    end

    test "next sends the following page number" do
      doc = pagination_document(2, 80, 26, 50, 2000)

      assert present?(doc, "button#pages-next[phx-click=page][phx-value-page='3']")
    end

    test "marks previous disabled on the first page" do
      for {page, pages, first, last, total, previous_disabled?, _next_disabled?} <-
            @page_boundaries do
        doc = pagination_document(page, pages, first, last, total)

        assert present?(doc, "button#pages-previous[aria-disabled=true]") ==
                 previous_disabled?
      end
    end

    test "marks next disabled on the last page" do
      for {page, pages, first, last, total, _previous_disabled?, next_disabled?} <-
            @page_boundaries do
        doc = pagination_document(page, pages, first, last, total)
        assert present?(doc, "button#pages-next[aria-disabled=true]") == next_disabled?
      end
    end

    test "a button at a boundary sends no event" do
      doc = pagination_document(1, 1, 0, 0, 0)

      refute present?(doc, "#pages-previous[phx-click], #pages-next[phx-click]")
    end

    test "a button at a boundary stays focusable" do
      doc = pagination_document(1, 1, 0, 0, 0)

      refute present?(doc, "#pages-previous[disabled], #pages-next[disabled]")
    end

    test "announces the visible range with thousands separators as a polite status" do
      for {page, pages, first, last, total, announcement} <- [
            {1, 80, 1, 25, 2000, "1–25 of 2,000"},
            {2, 80, 26, 50, 2000, "26–50 of 2,000"},
            {80, 80, 1976, 2000, 2000, "1,976–2,000 of 2,000"},
            {1, 1, 0, 0, 0, "0–0 of 0"}
          ] do
        doc = pagination_document(page, pages, first, last, total)

        assert text(doc, "#pages-range[role=status][aria-live=polite][aria-atomic=true]") ==
                 announcement
      end
    end

    test "the range reads a supplied range_label" do
      doc =
        pagination_document(2, 80, 26, 50, 2000, %{
          range_label: fn first, last, total -> "#{first} à #{last} sur #{total}" end
        })

      assert text(doc, "#pages-range") == "26 à 50 sur 2000"
    end

    test "the page buttons are named by their visible text" do
      doc = pagination_document(2, 80, 26, 50, 2000)
      assert text(doc, "#pages-previous:not([aria-label])") == "Previous"
      assert text(doc, "#pages-next:not([aria-label])") == "Next"
    end

    test "renders caller-supplied labels" do
      doc =
        pagination_document(2, 80, 26, 50, 2000, %{
          label: "Seiten",
          previous_label: "Zurück",
          next_label: "Weiter",
          page_size_label: "Einträge pro Seite"
        })

      assert present?(doc, "nav#pages[aria-label=Seiten]")
      assert text(doc, "#pages-previous") == "Zurück"
      assert text(doc, "#pages-next") == "Weiter"
      assert text(doc, "label[for=pages-size]") == "Einträge pro Seite"
    end

    test "labels the page size picker" do
      doc = pagination_document(1, 80, 1, 25, 2000)
      assert text(doc, "label[for=pages-size]") == "Records per page"
    end

    test "selects the current page size" do
      doc = pagination_document(1, 80, 1, 25, 2000)

      assert present?(
               doc,
               "form[phx-change=size] select#pages-size[name=page_size] option[value='25'][selected]"
             )
    end

    test "omits the page size picker when no sizes are given" do
      doc =
        document(&Molecules.pagination/1, %{
          id: "one",
          page: 1,
          pages: 1,
          first: 1,
          last: 1,
          total: 1,
          page_event: "page"
        })

      refute present?(doc, "select")
    end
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

  describe "field forwarding" do
    test "a textarea field forwards wrap" do
      doc =
        document(fn assigns ->
          ~H|<Molecules.field id="notes" name="notes" label="Notes" type="textarea" wrap="off" />|
        end)

      assert present?(doc, "textarea#notes[wrap=off]")
    end

    test "forwards every attribute its controls accept except multiple" do
      controls = Enum.flat_map([:input, :select, :textarea], &rest_include/1)

      assert Enum.sort(rest_include(:field)) ==
               controls |> Enum.uniq() |> List.delete("multiple") |> Enum.sort()
    end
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

  describe "toolbar search" do
    test "search icon is decorative" do
      for query <- ["", "Example"] do
        doc = toolbar_search_document(query)
        assert present?(doc, ".armature-search > .armature-icon[aria-hidden=true]")
      end
    end

    test "the clear button appears only with a query" do
      for query <- ["", "Example"] do
        doc = toolbar_search_document(query)
        assert present?(doc, "#search-clear") == (query != "")
      end
    end

    test "the clear button sends an empty query" do
      doc = toolbar_search_document("Example")

      assert present?(
               doc,
               "#search-clear[aria-label='Clear search'][phx-click=filter][phx-value-query='']"
             )
    end
  end

  describe "segmented_control" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.segmented_control
            id="view"
            name="display"
            label="View"
            options={[{"List", "list"}, {"Calendar", "calendar"}]}
            value="calendar"
            disabled
          />
          """
        end)

      %{doc: doc}
    end

    test "the legend names the control without repeating its name on screen", %{doc: doc} do
      assert text(doc, "#view > legend.armature-sr-only") == "View"
    end

    test "the selected radio submits its value under the supplied name", %{doc: doc} do
      assert present?(doc, ~s(#view input[type=radio][name=display][value=calendar][checked]))
      refute present?(doc, "#view-list[checked]")
    end

    test "the fieldset disables every choice", %{doc: doc} do
      assert present?(doc, "fieldset#view[disabled]")
    end
  end

  describe "theme_switch" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.theme_switch id="theme" value="light" />
          """
        end)

      %{doc: doc}
    end

    test "groups the choices in a fieldset named by its legend", %{doc: doc} do
      assert text(doc, "#theme > fieldset > legend") == "Theme"
    end

    test "hides the legend visually by default", %{doc: doc} do
      assert present?(doc, "#theme legend.armature-sr-only")
    end

    test "offers the three themes as radios named theme", %{doc: doc} do
      values =
        for {"input", attributes, _} <-
              doc |> LazyHTML.query("#theme input[type=radio][name=theme]") |> LazyHTML.to_tree(),
            do: :proplists.get_value("value", attributes)

      assert values == ["auto", "light", "dark"]
    end

    test "checks only the radio that matches value", %{doc: doc} do
      assert present?(doc, "#theme-light[checked]")
      refute present?(doc, "#theme-auto[checked], #theme-dark[checked]")
    end

    test "names each segment in words", %{doc: doc} do
      names = for value <- ~w(auto light dark), do: text(doc, "label:has(> #theme-#{value})")
      assert names == ["System", "Light", "Dark"]
    end

    test "gives each segment a tooltip matching its name", %{doc: doc} do
      assert attribute(doc, "label:has(> #theme-auto)", "title") == "System"
    end

    test "names each segment with supplied labels" do
      doc = translated_theme_switch_document()
      names = for value <- ~w(auto light dark), do: text(doc, "label:has(> #theme-#{value})")
      assert names == ["Automatique", "Clair", "Sombre"]
    end

    test "the tooltip follows a supplied label" do
      doc = translated_theme_switch_document()
      assert attribute(doc, "label:has(> #theme-auto)", "title") == "Automatique"
    end

    test "draws each icon as hidden decoration in the current colour", %{doc: doc} do
      assert doc
             |> LazyHTML.query("#theme .armature-icon[aria-hidden=true] > svg")
             |> Enum.count() ==
               3

      assert doc |> LazyHTML.query("#theme svg[stroke=currentColor]") |> Enum.count() == 3
    end

    test "checks auto when no value is given" do
      doc = document(fn assigns -> ~H|<Molecules.theme_switch id="theme" />| end)
      assert present?(doc, "#theme-auto[checked]")
    end

    test "shows the legend when label_visible is set" do
      doc =
        document(fn assigns ->
          ~H|<Molecules.theme_switch id="theme" label="Appearance" label_visible />|
        end)

      assert text(doc, "#theme legend:not(.armature-sr-only)") == "Appearance"
    end

    test "themes/0 lists the values theme_switch accepts" do
      value = Enum.find(Molecules.__components__().theme_switch.attrs, &(&1.name == :value))
      assert Armature.Components.themes() == Keyword.fetch!(value.opts, :values)
    end

    test "theme_attribute/1 omits the attribute for auto" do
      assert Armature.Components.theme_attribute("auto") == nil
    end

    test "theme_attribute/1 names an explicit theme" do
      assert Armature.Components.theme_attribute("dark") == "dark"
    end
  end

  defp translated_theme_switch_document do
    document(fn assigns ->
      ~H"""
      <Molecules.theme_switch
        id="theme"
        auto_label="Automatique"
        light_label="Clair"
        dark_label="Sombre"
      />
      """
    end)
  end

  defp pagination_document(page, pages, first, last, total, labels \\ %{}) do
    document(
      &Molecules.pagination/1,
      Map.merge(
        %{
          id: "pages",
          page: page,
          pages: pages,
          first: first,
          last: last,
          total: total,
          page_event: "page",
          page_size: 25,
          page_sizes: [10, 25, 50],
          size_event: "size"
        },
        labels
      )
    )
  end

  defp translated_form_field_document(params) do
    form =
      to_form(params, as: :sample, errors: [name: {"needs %{count} characters", [count: 2]}])

    translate = fn {message, options} ->
      String.replace(message, "%{count}", to_string(options[:count]))
    end

    document(
      fn assigns ->
        ~H"""
        <Molecules.field field={@form[:name]} label="Name" hint="A hint" translate_error={@translate} />
        """
      end,
      %{form: form, translate: translate}
    )
  end

  defp checkbox_field_document(value) do
    document(
      fn assigns ->
        ~H"""
        <Molecules.field field={@form[:accepted]} type="checkbox" label="Accept the terms" />
        """
      end,
      %{form: to_form(%{"accepted" => value}, as: :sample)}
    )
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

  defp toolbar_search_document(query) do
    document(
      fn assigns ->
        ~H"""
        <Molecules.table_toolbar id="search" search_event="filter" query={@query} total={1} />
        """
      end,
      %{query: query}
    )
  end

  describe "icon_button" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.icon_button id="add" icon="plus" label="Add record" phx-click="add" />
          <Molecules.icon_button id="show" icon="eye" label="Show hidden" pressed variant="primary" />
          <Molecules.icon_button id="hide" icon="eye-off" label="Hide hidden" pressed={false} disabled />
          <Molecules.icon_button id="own" label="Own glyph"><svg><path d="M0 0" /></svg></Molecules.icon_button>
          """
        end)

      %{doc: doc}
    end

    test "renders the native button atom with type button", %{doc: doc} do
      assert present?(doc, "button#add.armature-button[type=button]")
    end

    test "is named by its label in words", %{doc: doc} do
      assert text(doc, "#add .armature-sr-only") == "Add record"
    end

    test "offers its label as the native title", %{doc: doc} do
      assert attribute(doc, "#add", "title") == "Add record"
    end

    test "shows its named glyph as hidden decoration", %{doc: doc} do
      assert present?(doc, "#add > .armature-icon[aria-hidden=true] > svg > path")
    end

    test "shows a consumer glyph from its slot", %{doc: doc} do
      assert present?(doc, "#own > .armature-icon[aria-hidden=true] > svg > path[d='M0 0']")
    end

    test "defaults to the secondary variant", %{doc: doc} do
      assert present?(doc, "#add.armature-button-secondary")
    end

    test "takes the primary variant", %{doc: doc} do
      assert present?(doc, "#show.armature-button-primary")
    end

    test "has no pressed state as an ordinary action", %{doc: doc} do
      refute present?(doc, "#add[aria-pressed]")
    end

    test "exposes a pressed toggle", %{doc: doc} do
      assert attribute(doc, "#show", "aria-pressed") == "true"
    end

    test "exposes an unpressed toggle", %{doc: doc} do
      assert attribute(doc, "#hide", "aria-pressed") == "false"
    end

    test "renders disabled only when asked", %{doc: doc} do
      assert present?(doc, "#hide[disabled]")
      refute present?(doc, "#add[disabled]")
    end

    test "forwards rest attributes such as phx-click", %{doc: doc} do
      assert present?(doc, "#add[phx-click=add]")
    end

    test "marks itself for the square icon button styles", %{doc: doc} do
      assert present?(doc, "#add[data-armature-icon-button]")
    end

    for name <- [:type, :variant] do
      test "accepts the same #{name} values as button" do
        [{unquote(name), _, _, _, values}] = declared_attrs(:icon_button, [unquote(name)])
        [{unquote(name), _, _, _, ^values}] = declared_attrs(:button, [unquote(name)])
      end
    end
  end

  test "an icon button cannot render without a label" do
    assert_raise KeyError, fn -> document(&Molecules.icon_button/1, %{icon: "plus"}) end
  end

  test "an icon button needs an icon name or an inline SVG" do
    assert_raise ArgumentError, ~r/needs an icon name or an inline SVG/, fn ->
      document(&Molecules.icon_button/1, %{label: "Add"})
    end
  end

  test "an icon button with an icon name refuses an inline SVG" do
    assert_raise ArgumentError, ~r/not both/, fn ->
      document(fn assigns ->
        ~H|<Molecules.icon_button icon="x" label="Close"><svg /></Molecules.icon_button>|
      end)
    end
  end

  describe "toolbar" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.toolbar id="tools" label="Record actions">
            <:group>
              <Molecules.icon_button id="add" icon="plus" label="Add" />
              <Molecules.icon_button id="edit" icon="pencil" label="Edit" disabled />
            </:group>
            <:group label="View">
              <Molecules.icon_button id="show" icon="eye" label="Show hidden" pressed={false} />
            </:group>
            <:group><Atoms.button id="more" variant="secondary">More</Atoms.button></:group>
          </Molecules.toolbar>
          <Molecules.toolbar id="column" label="Arrangement" orientation="vertical">
            <:group><Atoms.button id="up">Move up</Atoms.button></:group>
            <:group><Atoms.button id="down">Move down</Atoms.button></:group>
          </Molecules.toolbar>
          """
        end)

      %{doc: doc}
    end

    test "is a toolbar named by its label", %{doc: doc} do
      assert attribute(doc, "#tools[role=toolbar]", "aria-label") == "Record actions"
    end

    test "is horizontal by default", %{doc: doc} do
      assert attribute(doc, "#tools", "aria-orientation") == "horizontal"
    end

    test "takes a vertical orientation", %{doc: doc} do
      assert attribute(doc, "#column", "aria-orientation") == "vertical"
    end

    test "separates each group from the next", %{doc: doc} do
      assert doc |> LazyHTML.query("#tools > [role=separator]") |> Enum.count() == 2
    end

    test "places separators only between groups", %{doc: doc} do
      refute present?(
               doc,
               "#tools > [role=separator]:first-child, #tools > [role=separator]:last-child"
             )
    end

    test "orients separators across a horizontal toolbar", %{doc: doc} do
      assert attribute(doc, "#tools > [role=separator]:nth-child(2)", "aria-orientation") ==
               "vertical"
    end

    test "orients separators across a vertical toolbar", %{doc: doc} do
      assert attribute(doc, "#column > [role=separator]", "aria-orientation") == "horizontal"
    end

    test "names a labelled group", %{doc: doc} do
      assert attribute(doc, "#tools > [role=group]", "aria-label") == "View"
    end

    test "leaves an unlabelled group without a role", %{doc: doc} do
      assert doc |> LazyHTML.query("#tools > [role=group]") |> Enum.count() == 1
    end

    test "renders the caller's controls in order", %{doc: doc} do
      ids =
        for {"button", attributes, _} <-
              doc |> LazyHTML.query("#tools button") |> LazyHTML.to_tree(),
            do: :proplists.get_value("id", attributes)

      assert ids == ~w(add edit show more)
    end

    test "attaches the roving tabindex hook", %{doc: doc} do
      assert present?(doc, "#tools[phx-hook=ArmatureToolbar]")
    end

    test "leaves every control in the tab order without the hook", %{doc: doc} do
      refute present?(doc, "#tools [tabindex]")
    end
  end

  describe "field with type range" do
    defp slider_doc(attrs) do
      assigns = Map.merge(%{value: "40", min: nil, max: nil, step: nil, errors: []}, attrs)

      document(fn _ ->
        ~H"""
        <Molecules.field
          id="level"
          name="level"
          type="range"
          label="Level"
          unit="%"
          hint="How bright."
          value={@value}
          min={@min}
          max={@max}
          step={@step}
          errors={@errors}
        />
        """
      end)
    end

    test "a value outside the range shows at the nearest end" do
      assert present?(
               slider_doc(%{value: "140"}),
               "#level-slider.armature-slider-at-100 input[value='100']"
             )

      assert present?(
               slider_doc(%{value: -5}),
               "#level-slider.armature-slider-at-0 input[value='0']"
             )
    end

    test "with no value the slider sits on the step nearest the middle of the range" do
      doc = slider_doc(%{value: nil, min: "0", max: "10", step: "4"})
      assert present?(doc, "input#level[value='4']")
      assert text(doc, "#level-value") == "4%"
    end

    test "a fractional value keeps its decimals" do
      doc = slider_doc(%{value: "0.5", min: "0", max: "1", step: "0.1"})

      assert present?(
               doc,
               "#level-slider.armature-slider-at-50 input[value='0.5'][aria-valuetext='0.5%']"
             )
    end

    test "a range with no width fills nothing" do
      assert present?(
               slider_doc(%{value: "5", min: "5", max: "5"}),
               "#level-slider.armature-slider-at-0"
             )
    end

    test "an unreadable value falls back to the middle" do
      assert present?(slider_doc(%{value: "loud"}), "input#level[value='50']")
    end
  end

  describe "field with type range by default" do
    setup do
      %{doc: slider_doc(%{})}
    end

    test "puts its value after its label in one row", %{doc: doc} do
      assert present?(doc, ".armature-slider-label-row > label[for=level] + #level-value")
    end

    test "has no label outside that row", %{doc: doc} do
      refute present?(doc, ".armature-field > label")
    end

    test "shows its value with its unit", %{doc: doc} do
      assert text(doc, "#level-value") == "40%"
    end

    test "hides the shown value from assistive technology", %{doc: doc} do
      assert present?(doc, "#level-value[aria-hidden=true]")
    end

    test "fills a decorative track up to its value", %{doc: doc} do
      assert present?(
               doc,
               "#level-slider.armature-slider.armature-slider-at-40 > .armature-slider-track[aria-hidden=true] > .armature-slider-fill"
             )
    end

    test "attaches the slider hook", %{doc: doc} do
      assert present?(doc, "#level-slider[phx-hook=ArmatureSlider]")
    end

    test "gives the hook its unit", %{doc: doc} do
      assert present?(doc, "#level-slider[data-unit='%']")
    end

    test "is a native range input holding its value", %{doc: doc} do
      assert present?(doc, "#level-slider > input#level[type=range][name=level][value='40']")
    end

    test "gives its value with its unit as value text", %{doc: doc} do
      assert present?(doc, "input#level[aria-valuetext='40%']")
    end

    test "is described by its hint", %{doc: doc} do
      assert present?(doc, "input#level[aria-describedby=level-hint]")
    end
  end

  describe "field with type range given limits" do
    setup do
      %{doc: slider_doc(%{value: "30", min: "20", max: "60", step: "10", errors: ["Too dim."]})}
    end

    test "passes the range to the input", %{doc: doc} do
      assert present?(doc, "input#level[min='20'][max='60']")
    end

    test "passes the step to the input", %{doc: doc} do
      assert present?(doc, "input#level[step='10']")
    end

    test "errors mark the input invalid", %{doc: doc} do
      assert present?(doc, "input#level[aria-invalid=true]")
    end

    test "errors describe the input after its hint", %{doc: doc} do
      assert present?(doc, "input#level[aria-describedby='level-hint level-errors']")
    end

    test "fills the track by the value's place in the range", %{doc: doc} do
      assert present?(doc, "#level-slider.armature-slider-at-25")
    end
  end

  describe "trace" do
    test "collapsed by default: a disclosure that controls no rendered steps" do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.trace id="t" label="Worked through 1 step" event="toggle">
            <:step id="s1" title="Read" state="done" />
          </Molecules.trace>
          """
        end)

      assert attribute(doc, "#t-button", "aria-expanded") == "false"
      assert attribute(doc, "#t-button", "aria-controls") == "t-steps"
      assert attribute(doc, "#t-button", "phx-click") == "toggle"
      assert attribute(doc, "#t-button", "phx-value-id") == "t"
      refute present?(doc, "#t-steps")
    end
  end

  describe "an open trace" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.trace
            id="t"
            label="Trace"
            open
            event="toggle"
            step_event="step"
            running_text="En cours"
            done_text="Fini"
            error_text="Échec"
          >
            <:step id="s1" title="Read" state="done" open>
              <p>Details</p>
            </:step>
            <:step id="s2" title="Search" state="error">
              <p>Hidden</p>
            </:step>
            <:step id="s3" title="Draft" state="running" />
          </Molecules.trace>
          """
        end)

      %{doc: doc}
    end

    test "lists its steps in an ordered list", %{doc: doc} do
      assert present?(doc, "ol#t-steps[role=list] > li#s1 + li#s2 + li#s3")
    end

    test "an open step's button is expanded", %{doc: doc} do
      assert attribute(doc, "#s1-button", "aria-expanded") == "true"
    end

    test "an open step shows its details", %{doc: doc} do
      assert text(doc, "#s1-details") == "Details"
    end

    test "a closed step's button is collapsed", %{doc: doc} do
      assert attribute(doc, "#s2-button", "aria-expanded") == "false"
    end

    test "a closed step renders no details", %{doc: doc} do
      refute present?(doc, "#s2-details")
    end

    test "a step's button sends the step event with the step's id", %{doc: doc} do
      assert attribute(doc, "#s1-button", "phx-click") == "step"
      assert attribute(doc, "#s1-button", "phx-value-id") == "s1"
    end

    test "a step without details shows its title without a button", %{doc: doc} do
      refute present?(doc, "#s3-button")
      assert text(doc, "#s3 .armature-step-title") == "Draft"
    end

    test "the state words are parameters", %{doc: doc} do
      assert text(doc, "#s1 .armature-step-state") == "Fini"
      assert text(doc, "#s2 .armature-step-state") == "Échec"
      assert text(doc, "#s3 .armature-step-state") == "En cours"
    end

    test "a running step's words are a status", %{doc: doc} do
      assert text(doc, "#s3 .armature-step-state [role=status]") == "En cours"
    end

    test "a failed step takes the error treatment", %{doc: doc} do
      assert present?(doc, "#s2.armature-step-error")
    end
  end

  describe "message" do
    test "a marker is a paragraph with no speaker" do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.message id="m" side="center" body="Today" />
          """
        end)

      assert present?(doc, "p#m.armature-message.armature-message-center")
      assert text(doc, "#m") == "Today"
      refute present?(doc, "article")
    end

    test "a start or end message without a speaker is an error" do
      for side <- ~w(start end), from <- [nil, ""] do
        assert_raise ArgumentError, ~r/needs `from`/, fn ->
          document(fn assigns ->
            assigns = assign(assigns, side: side, from: from)

            ~H"""
            <Molecules.message side={@side} from={@from} body="Hello" />
            """
          end)
        end
      end
    end

    for {given, missing, time, datetime} <- [
          {"time", "datetime", "10:42", nil},
          {"datetime", "time", nil, "2026-12-08T10:42:00Z"}
        ] do
      test "a #{given} without a #{missing} is an error" do
        assert_raise ArgumentError, ~r/together/, fn ->
          document(fn assigns ->
            assigns = assign(assigns, time: unquote(time), datetime: unquote(datetime))

            ~H"""
            <Molecules.message from="Ada" time={@time} datetime={@datetime} body="Hello" />
            """
          end)
        end
      end
    end
  end

  describe "a start message" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.message
            id="m"
            from="Ada"
            time="10:42"
            datetime="2026-12-08T10:42:00Z"
            body={Enum.join(["one", "two"], "\n")}
            status="Not sent"
            status_tone="error"
          >
            <:note><a href="#retry">Retry</a></:note>
          </Molecules.message>
          """
        end)

      %{doc: doc}
    end

    test "is an article", %{doc: doc} do
      assert present?(doc, "article#m.armature-message")
    end

    test "sits at the start", %{doc: doc} do
      assert present?(doc, "#m.armature-message-start")
    end

    test "reads its parts in order", %{doc: doc} do
      assert Enum.map(children(doc, "#m"), fn {_tag, attrs, _} ->
               attrs |> List.keyfind("class", 0) |> elem(1)
             end) == [
               "armature-message-byline",
               "armature-message-words",
               "armature-message-status armature-message-status-error",
               "armature-message-note"
             ]
    end

    test "names its speaker", %{doc: doc} do
      assert text(doc, "#m .armature-message-from") == "Ada"
    end

    test "shows its time", %{doc: doc} do
      assert text(doc, "#m time") == "10:42"
    end

    test "carries its moment in datetime", %{doc: doc} do
      assert attribute(doc, "#m time", "datetime") == "2026-12-08T10:42:00Z"
    end

    test "keeps the line breaks in its words", %{doc: doc} do
      assert text(doc, "#m .armature-message-words") == "one\ntwo"
    end

    test "shows its status", %{doc: doc} do
      assert text(doc, "#m .armature-message-status") == "Not sent"
    end

    test "gives its status the status tone", %{doc: doc} do
      assert present?(doc, "#m .armature-message-status.armature-message-status-error")
    end

    test "is not a live region", %{doc: doc} do
      refute present?(doc, "#m [aria-live], #m[aria-live], #m [role]")
    end
  end

  describe "an end message of words alone" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.message id="m" side="end" from="You">Thanks.</Molecules.message>
          """
        end)

      %{doc: doc}
    end

    test "is an article at the end", %{doc: doc} do
      assert present?(doc, "article#m.armature-message-end")
    end

    test "shows its words", %{doc: doc} do
      assert text(doc, "#m .armature-message-words") == "Thanks."
    end

    test "leaves out every part it was not given", %{doc: doc} do
      refute present?(doc, "#m time, #m .armature-message-status, #m .armature-message-note")
    end
  end

  describe "identifier" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.identifier value="R-000142" data-role="plain" />
          <Molecules.identifier id="sha" value="9f2c4e1a" copy label="commit SHA" />
          <Molecules.identifier
            id="fr"
            value="9f2c4e1a"
            copy
            label="empreinte"
            copy_text="Copier %{label}"
            copied_text="Copié"
            failed_text="Copie impossible."
          />
          """
        end)

      %{doc: doc}
    end

    test "is code showing the value exactly", %{doc: doc} do
      assert text(doc, "code[data-role=plain].armature-identifier") == "R-000142"
    end

    test "has no copy button by default", %{doc: doc} do
      refute present?(doc, "code[data-role=plain] ~ button")
      refute present?(doc, "[data-role=plain][phx-hook]")
    end

    test "a copyable identifier shows its value", %{doc: doc} do
      assert text(doc, "#sha > code") == "9f2c4e1a"
    end

    test "the copy button is named for what it copies", %{doc: doc} do
      assert text(doc, "#sha-copy[type=button] .armature-sr-only") == "Copy commit SHA"
    end

    test "the copy button's icon is decorative", %{doc: doc} do
      assert present?(doc, "#sha-copy .armature-icon[aria-hidden=true]")
    end

    test "an empty polite status follows the copy button", %{doc: doc} do
      assert present?(doc, "#sha-copy + #sha-status[role=status][aria-live=polite]")
      assert text(doc, "#sha-status") == ""
    end

    test "the copy status survives a redraw", %{doc: doc} do
      assert present?(doc, "#sha-status[phx-update=ignore]")
    end

    test "a copyable identifier attaches the copy hook", %{doc: doc} do
      assert present?(doc, "#sha[phx-hook=ArmatureCopy]")
    end

    test "gives the copy hook the words it says", %{doc: doc} do
      assert attribute(doc, "#sha", "data-copied") == "Copied"

      assert attribute(doc, "#sha", "data-failed") ==
               "Could not copy. Select the text to copy it."
    end

    test "every word is a parameter", %{doc: doc} do
      assert text(doc, "#fr-copy .armature-sr-only") == "Copier empreinte"
      assert attribute(doc, "#fr", "data-copied") == "Copié"
      assert attribute(doc, "#fr", "data-failed") == "Copie impossible."
    end

    test "copy needs an id" do
      assert_raise ArgumentError, ~r/needs an `id`/, fn ->
        render_component(&Molecules.identifier/1, value: "x", copy: true, label: "ID")
      end
    end

    test "copy needs a label that says what it copies" do
      assert_raise ArgumentError, ~r/needs a `label`/, fn ->
        render_component(&Molecules.identifier/1, value: "x", copy: true, id: "x")
      end
    end
  end

  describe "step_list" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.step_list id="launch" label="Launch stages" numbered>
            <:step id="copy" title="Copy" state="done">Copied at noon.</:step>
            <:step id="agent" title="Start the agent" state="running" />
            <:step id="check" title="Check" state="error">No answer.</:step>
            <:step id="open" title="Open" state="waiting" />
          </Molecules.step_list>
          <Molecules.step_list
            id="flow"
            label="Getting a number"
            current_text="Vous êtes ici"
            waiting_text="À venir"
          >
            <:step id="pick" title="Pick" state="current" />
            <:step id="busy" title="Busy" state="running" />
            <:step id="confirm" title="Confirm" state="waiting" />
          </Molecules.step_list>
          """
        end)

      %{doc: doc}
    end

    test "is an ordered list named by its label", %{doc: doc} do
      assert present?(doc, "ol#launch[aria-label='Launch stages'][role=list]")
      assert length(children(doc, "ol#launch")) == 4
    end

    test "a step reads its parts in order", %{doc: doc} do
      assert text(doc, "li#copy") =~ ~r/^1\s+Copy\s+Done\s+Copied at noon\.$/
    end

    test "numbers show only when asked", %{doc: doc} do
      refute present?(doc, "#flow .armature-step-number")
    end

    test "each state says itself in words", %{doc: doc} do
      assert text(doc, "#agent .armature-step-state") == "Running"
      assert text(doc, "#check .armature-step-state") == "Failed"
      assert text(doc, "#open .armature-step-state") == "Not started"
    end

    test "the words are parameters", %{doc: doc} do
      assert text(doc, "#pick .armature-step-state") == "Vous êtes ici"
      assert text(doc, "#confirm .armature-step-state") == "À venir"
    end

    test "a running step's words are a status", %{doc: doc} do
      assert text(doc, "#agent [role=status]") == "Running"
    end

    test "only a running step is live", %{doc: doc} do
      refute present?(doc, "#copy [role], #check [role], #open [role], #launch [aria-live]")
    end

    test "the first running step is current when no step is", %{doc: doc} do
      assert present?(doc, "li#agent[aria-current=step]")
      assert length(LazyHTML.to_tree(LazyHTML.query(doc, "#launch [aria-current]"))) == 1
    end

    test "a current step wins over a running one", %{doc: doc} do
      assert present?(doc, "li#pick[aria-current=step]")
      refute present?(doc, "li#busy[aria-current]")
    end

    test "a step without a detail has none", %{doc: doc} do
      refute present?(doc, "#open .armature-step-detail")
      assert text(doc, "#check .armature-step-detail") == "No answer."
    end

    test "the icons are decorative", %{doc: doc} do
      for icon <- LazyHTML.to_tree(LazyHTML.query(doc, "#launch .armature-icon")) do
        assert {"aria-hidden", "true"} in elem(icon, 1)
      end
    end
  end

  test "a step_list with no current or running step marks none" do
    doc =
      document(fn assigns ->
        ~H"""
        <Molecules.step_list label="Done">
          <:step title="One" state="done" />
        </Molecules.step_list>
        """
      end)

    refute present?(doc, "[aria-current]")
  end

  describe "a step_list whose steps give their own words" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.step_list id="progress" label="Progress">
            <:step id="blocked" title="Publish" state="waiting" state_text="Waiting for attention" />
            <:step id="failed" title="Verify" state="error" state_text="Needs attention" />
            <:step id="checking" title="Check" state="running" state_text="Checking" />
            <:step id="plain" title="Archive" state="done" />
          </Molecules.step_list>
          """
        end)

      %{doc: doc}
    end

    test "says a step's own words in place of its state's word", %{doc: doc} do
      assert text(doc, "#blocked .armature-step-state") == "Waiting for attention"
    end

    test "keeps the state's icon beside its own words", %{doc: doc} do
      assert present?(doc, "#failed.armature-step-error .armature-step-state .armature-icon")
      assert text(doc, "#failed .armature-step-state") == "Needs attention"
    end

    test "announces a running step's own words", %{doc: doc} do
      assert text(doc, "#checking [role=status]") == "Checking"
    end

    test "keeps the list's word for a step without its own", %{doc: doc} do
      assert text(doc, "#plain .armature-step-state") == "Done"
    end

    test "a running step with its own words is still the current step", %{doc: doc} do
      assert present?(doc, "#checking[aria-current=step]")
    end
  end

  describe "a step_list of ordered stages with no states" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.step_list id="journey" label="Journey" numbered>
            <:step id="first" title="Describe the shop">What it does and where.</:step>
            <:step id="second" title="Shape the site" />
          </Molecules.step_list>
          """
        end)

      %{doc: doc}
    end

    test "shows no state words or marker", %{doc: doc} do
      refute present?(doc, "#journey .armature-step-state")
    end

    test "marks no step current", %{doc: doc} do
      refute present?(doc, "#journey [aria-current]")
    end

    test "keeps the numbers", %{doc: doc} do
      assert text(doc, "#second .armature-step-number") == "2"
    end

    test "keeps the titles", %{doc: doc} do
      assert text(doc, "#second .armature-step-title") == "Shape the site"
    end

    test "keeps a step's detail", %{doc: doc} do
      assert text(doc, "#first .armature-step-detail") == "What it does and where."
    end
  end

  test "a step's own words need a state" do
    assert_raise ArgumentError, ~r/state_text needs a state/, fn ->
      document(fn assigns ->
        ~H"""
        <Molecules.step_list label="Journey">
          <:step title="Describe the shop" state_text="Soon" />
        </Molecules.step_list>
        """
      end)
    end
  end

  # A message's words keep their own line breaks, so an identifier or an icon
  # button written on one line among them must add none of its own.
  describe "phrasing molecules among words that keep their line breaks" do
    test "an identifier with a copy button" do
      assert_no_stray_whitespace(fn assigns ->
        ~H|<Molecules.identifier id="sha" value="4f2a9c1" copy label="commit SHA" />|
      end)
    end

    test "an icon button" do
      assert_no_stray_whitespace(fn assigns ->
        ~H|<Molecules.icon_button icon="copy" label="Copy" />|
      end)
    end
  end
end
