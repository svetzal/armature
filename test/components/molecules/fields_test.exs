defmodule Armature.Components.Molecules.FieldsTest do
  use Armature.ComponentsCase, async: true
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
end
