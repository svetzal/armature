defmodule Armature.Components.AtomsTest do
  use Armature.ComponentsCase, async: true
  alias Armature.Components.Atoms

  describe "label" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Atoms.label for="shown">Shown</Atoms.label>
          <Atoms.label for="hidden" visually_hidden>Hidden</Atoms.label>
          """
        end)

      %{doc: doc}
    end

    test "binds to the control named by for", %{doc: doc} do
      assert text(doc, "label[for=shown]") == "Shown"
    end

    test "carries the label treatment", %{doc: doc} do
      assert present?(doc, "label[for=shown].armature-label")
    end

    test "stays visible by default", %{doc: doc} do
      refute present?(doc, "label[for=shown].armature-sr-only")
    end

    test "hides visually when asked", %{doc: doc} do
      assert present?(doc, "label[for=hidden].armature-sr-only")
    end
  end

  describe "button" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Atoms.button id="save" phx-click="save">Save</Atoms.button>
          <Atoms.button id="cancel" variant="secondary" disabled type="submit">Cancel</Atoms.button>
          <Atoms.button id="delete" tone="error">Delete</Atoms.button>
          """
        end)

      %{doc: doc}
    end

    test "defaults to type button", %{doc: doc} do
      assert text(doc, "button#save[type=button]") == "Save"
    end

    test "keeps an explicit type", %{doc: doc} do
      assert text(doc, "button#cancel[type=submit]") == "Cancel"
    end

    test "forwards rest attributes such as phx-click", %{doc: doc} do
      assert present?(doc, "button#save[phx-click=save]")
    end

    test "applies the variant class", %{doc: doc} do
      assert present?(doc, "button#cancel.armature-button-secondary")
    end

    test "marks a destructive action with the error tone", %{doc: doc} do
      assert present?(doc, "button#delete.armature-button-error")
      refute present?(doc, "button#save.armature-button-error")
    end

    test "renders disabled only when asked", %{doc: doc} do
      assert present?(doc, "button#cancel[disabled]")
      refute present?(doc, "#save[disabled]")
    end

    test "renders a native button rather than a button role", %{doc: doc} do
      refute present?(doc, "[role=button]")
    end
  end

  describe "link" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Atoms.link id="href" href="/first" target="_blank">First</Atoms.link>
          <Atoms.link id="navigate" navigate="/second" replace>Second</Atoms.link>
          <Atoms.link id="patch" patch="/third">Third</Atoms.link>
          """
        end)

      %{doc: doc}
    end

    test "href links keep their target", %{doc: doc} do
      assert text(doc, "a#href[href='/first'][target='_blank']") == "First"
    end

    test "navigate links replace the history state", %{doc: doc} do
      assert text(doc, "a#navigate[data-phx-link=redirect][data-phx-link-state=replace]") ==
               "Second"
    end

    test "patch links patch to their path", %{doc: doc} do
      assert text(doc, "a#patch[data-phx-link=patch][href='/third']") == "Third"
    end
  end

  test "icons are decorative even when their supplied SVG has a title" do
    doc =
      document(fn assigns ->
        ~H"""
        <Atoms.button id="next">Next<Atoms.icon>
          <svg focusable="false"><title>Arrow</title><path d="M0 0" /></svg>
        </Atoms.icon></Atoms.button>
        """
      end)

    assert present?(doc, "#next .armature-icon[aria-hidden=true] svg")
    refute present?(doc, ".armature-icon[aria-label]")
    assert text(doc, "#next") =~ "Next"
  end

  describe "standalone controls" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Atoms.input id="name" name="name" value="Example" aria-label="Name" required />
          <Atoms.select
            id="choice"
            name="choice"
            value="second"
            options={[{"First", "first"}, {"Second", "second"}]}
            prompt="Choose"
            aria-label="Choice"
            disabled
          />
          <Atoms.textarea id="notes" name="notes" value="Some notes" aria-label="Notes" readonly />
          <Atoms.input
            id="accepted"
            type="checkbox"
            name="accepted"
            value="yes"
            checked
            aria-label="Accept"
          />
          <Atoms.input id="disabled" disabled aria-label="Disabled" />
          <Atoms.textarea id="disabled-notes" disabled aria-label="Disabled notes" />
          <Atoms.input id="when" type="date" aria-label="When" />
          <Atoms.input id="at" type="time" aria-label="At" />
          <Atoms.input id="moment" type="datetime-local" aria-label="Moment" />
          """
        end)

      %{doc: doc}
    end

    test "input keeps its value", %{doc: doc} do
      assert present?(doc, "input#name[value=Example]")
    end

    test "date, time and date and time inputs carry the hook that mutes them while empty",
         %{doc: doc} do
      assert present?(doc, "input#when[phx-hook=ArmatureDateTime]")
      assert present?(doc, "input#at[phx-hook=ArmatureDateTime]")
      assert present?(doc, "input#moment[phx-hook=ArmatureDateTime]")
      refute present?(doc, "input#name[phx-hook]")
    end

    test "input keeps its required state", %{doc: doc} do
      assert present?(doc, "input#name[required]")
    end

    test "each control keeps its accessible name", %{doc: doc} do
      assert present?(doc, "input#name[aria-label=Name]")
      assert present?(doc, "select#choice[aria-label=Choice]")
      assert present?(doc, "textarea#notes[aria-label=Notes]")
    end

    test "select marks the current value selected", %{doc: doc} do
      assert present?(doc, "select#choice option[value=second][selected]")
    end

    test "select renders the prompt as the empty option", %{doc: doc} do
      assert text(doc, "#choice option[value='']") == "Choose"
    end

    test "select renders disabled when asked", %{doc: doc} do
      assert present?(doc, "select#choice[disabled]")
    end

    test "textarea keeps its readonly state", %{doc: doc} do
      assert present?(doc, "textarea#notes[readonly]")
    end

    test "textarea renders its content", %{doc: doc} do
      assert text(doc, "textarea#notes") == "Some notes"
    end

    test "controls add no ARIA textbox or combobox roles", %{doc: doc} do
      refute present?(doc, "[role=textbox], [role=combobox]")
    end

    test "checkbox input keeps its submitted value apart from its checked state", %{doc: doc} do
      assert present?(doc, "input#accepted[type=checkbox][value=yes][checked][aria-label=Accept]")
    end

    test "disabled text controls render disabled", %{doc: doc} do
      assert present?(doc, "input#disabled[disabled]")
      assert present?(doc, "textarea#disabled-notes[disabled]")
    end
  end

  test "all status tones convey their meaning in text without becoming live regions" do
    for tone <- ~w(neutral success warning error) do
      doc =
        document(
          fn assigns ->
            ~H"""
            <Atoms.status id="state" label="Needs review" tone={@tone} />
            """
          end,
          %{tone: tone}
        )

      assert text(doc, "span#state.armature-tone-#{tone}") == "Needs review"
      refute present?(doc, "[role], [aria-live]")
    end
  end

  describe "icon given a name" do
    setup do
      doc =
        document(fn assigns ->
          ~H|<Atoms.button id="find"><Atoms.icon name="search" /> Find</Atoms.button>|
        end)

      %{doc: doc}
    end

    test "is hidden from assistive technology", %{doc: doc} do
      assert present?(doc, "#find .armature-icon[aria-hidden=true] > svg")
    end

    test "draws in the current colour on a 24 by 24 grid", %{doc: doc} do
      assert present?(doc, "#find svg[viewBox='0 0 24 24'][stroke=currentColor][fill=none]")
    end

    test "draws the vendored glyph's own shapes", %{doc: doc} do
      assert present?(doc, "#find svg > circle[cx='11'][cy='11'][r='8']")
    end

    test "leaves the control's name in words", %{doc: doc} do
      assert text(doc, "#find") == "Find"
    end
  end

  test "an unknown icon name raises an error that lists the known names" do
    assert_raise ArgumentError, ~r/unknown icon "missing"; known icons are: .*search/, fn ->
      document(&Atoms.icon/1, %{name: "missing"})
    end
  end

  test "an icon needs a name or an inline SVG" do
    assert_raise ArgumentError, ~r/needs a name or an inline SVG/, fn ->
      document(&Atoms.icon/1, %{})
    end
  end

  test "an icon refuses both a name and an inline SVG" do
    assert_raise ArgumentError, ~r/not both/, fn ->
      document(fn assigns -> ~H|<Atoms.icon name="x"><svg /></Atoms.icon>| end)
    end
  end

  test "a literal unknown icon name warns at compile time" do
    source = """
    defmodule Example.UI.UnknownIcon do
      use Phoenix.Component

      def example(assigns), do: ~H|<Armature.Components.Atoms.icon name="missing" />|
    end
    """

    warnings = ExUnit.CaptureIO.capture_io(:stderr, fn -> Code.compile_string(source) end)

    assert warnings =~
             ~s(attribute "name" in component Armature.Components.Atoms.icon/1 must be one of)

    assert warnings =~ ~s(got: "missing")
  end

  describe "tab" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Atoms.tab id="summary" selected controls="summary-panel">Summary</Atoms.tab>
          <Atoms.tab id="memory" controls="memory-panel" phx-click="choose">Memory</Atoms.tab>
          """
        end)

      %{doc: doc}
    end

    test "is a native button with the tab role that controls its panel", %{doc: doc} do
      assert present?(doc, "button#summary[type=button][role=tab][aria-controls=summary-panel]")
      assert text(doc, "#summary") == "Summary"
    end

    test "the selected tab is selected and the Tab stop", %{doc: doc} do
      assert present?(doc, "#summary[aria-selected=true][tabindex='0']")
    end

    test "an unselected tab is reached with the arrow keys only", %{doc: doc} do
      assert present?(doc, "#memory[aria-selected=false][tabindex='-1']")
    end

    test "forwards its action", %{doc: doc} do
      assert present?(doc, "#memory[phx-click=choose]")
    end
  end

  describe "calendar_day" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <table role="grid">
            <tr>
              <Atoms.calendar_day date={~D[2027-03-18]} today tab_stop phx-click="choose" />
              <Atoms.calendar_day date={~D[2027-03-19]} selected />
              <Atoms.calendar_day date={~D[2027-03-04]} disabled />
              <Atoms.calendar_day date={~D[2027-04-01]} outside />
            </tr>
          </table>
          """
        end)

      %{doc: doc}
    end

    test "is a gridcell holding a button named by the day number", %{doc: doc} do
      assert text(doc, "td > button[type=button][data-date='2027-03-18']") == "18"
      assert present?(doc, "td[aria-selected=false] > [data-date='2027-03-18']")
    end

    test "marks today as the current date and the Tab stop", %{doc: doc} do
      assert present?(doc, "[data-date='2027-03-18'][aria-current=date][tabindex='0']")
      assert present?(doc, "[data-date='2027-03-18'][phx-click=choose]")
    end

    test "marks the selected day's gridcell selected", %{doc: doc} do
      assert present?(doc, "td[aria-selected=true] > [data-date='2027-03-19'][tabindex='-1']")
    end

    test "keeps a disabled day focusable", %{doc: doc} do
      assert present?(doc, "button[data-date='2027-03-04'][aria-disabled=true][tabindex='-1']")
      refute present?(doc, "button[data-date='2027-03-04'][disabled]")
    end

    test "shows an adjacent month's day as hidden text, not a button", %{doc: doc} do
      refute present?(doc, "[data-date='2027-04-01']")
      assert text(doc, "td > span.armature-calendar-outside[aria-hidden=true]") == "1"
    end
  end

  describe "disclosure" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Atoms.disclosure id="more" controls="more-content" phx-click="toggle">More</Atoms.disclosure>
          <Atoms.disclosure id="less" controls="less-content" expanded>Less</Atoms.disclosure>
          """
        end)

      %{doc: doc}
    end

    test "is a native button named by its words that controls its content", %{doc: doc} do
      assert present?(doc, "button#more[type=button][aria-controls=more-content]")
      assert text(doc, "#more") == "More"
    end

    test "reports collapsed and expanded", %{doc: doc} do
      assert present?(doc, "#more[aria-expanded=false]")
      assert present?(doc, "#less[aria-expanded=true]")
    end

    test "forwards its action", %{doc: doc} do
      assert present?(doc, "#more[phx-click=toggle]")
    end
  end

  describe "busy button" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Atoms.button id="export" phx-click="export" busy>Export</Atoms.button>
          <Atoms.button id="send" type="submit" variant="secondary" busy>Send</Atoms.button>
          <Atoms.button id="idle" phx-click="export">Export</Atoms.button>
          """
        end)

      %{doc: doc}
    end

    test "is busy and disabled for assistive technology, yet stays focusable", %{doc: doc} do
      assert present?(doc, "button#export[aria-busy=true][aria-disabled=true]")
      refute present?(doc, "button#export[disabled]")
    end

    test "keeps its words as its name", %{doc: doc} do
      assert text(doc, "#export .armature-button-words") == "Export"
    end

    test "sends no event and submits no form", %{doc: doc} do
      refute present?(doc, "#export[phx-click]")
      assert present?(doc, "button#send[type=button].armature-button-secondary")
    end

    test "an idle button is not busy", %{doc: doc} do
      refute present?(doc, "#idle[aria-busy], #idle[aria-disabled], #idle .armature-button-words")
    end
  end

  describe "spinner" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Atoms.spinner id="loading" />
          <Atoms.spinner id="records" label="Loading records" show_label />
          """
        end)

      %{doc: doc}
    end

    test "is a polite status named Loading in words hidden visually", %{doc: doc} do
      assert present?(doc, "#loading[role=status]")
      assert text(doc, "#loading .armature-sr-only") == "Loading"
      assert present?(doc, "#loading .armature-spinner-ring[aria-hidden=true]")
    end

    test "can show the application's own words", %{doc: doc} do
      assert text(doc, "#records") == "Loading records"
      refute present?(doc, "#records .armature-sr-only")
    end
  end

  describe "meter" do
    defp meter_doc(attrs) do
      assigns =
        Map.merge(
          %{value: 72, min: 0, max: 100, low: nil, high: nil, optimum: nil, value_label: nil},
          attrs
        )

      document(fn _ ->
        ~H"""
        <Atoms.meter
          id="disk"
          label="Disk"
          value={@value}
          min={@min}
          max={@max}
          low={@low}
          high={@high}
          optimum={@optimum}
          value_label={@value_label}
        />
        """
      end)
    end

    defp tone(attrs) do
      doc = meter_doc(attrs)

      Enum.find(~w(neutral good fair poor), &present?(doc, "#disk.armature-meter-#{&1}"))
    end

    test "is a native meter named by its visible label, with its value and range" do
      doc = meter_doc(%{value: 18, max: 64, low: 10, high: 30, optimum: 64})

      assert present?(
               doc,
               "meter#disk-bar[aria-labelledby=disk-label][value='18'][min='0'][max='64'][low='10'][high='30'][optimum='64']"
             )

      assert text(doc, "#disk-label") == "Disk"
    end

    test "says the rounded percentage of the range by default, once for sight and once as value text" do
      doc = meter_doc(%{value: 30, min: 20, max: 40})
      assert present?(doc, "#disk-bar[aria-valuetext='50%']")
      assert present?(doc, "#disk .armature-meter-value[aria-hidden=true]")
      assert text(doc, "#disk .armature-meter-value") == "50%"
      assert text(meter_doc(%{value: 140}), "#disk .armature-meter-value") == "100%"
      assert text(meter_doc(%{value: 5, min: 5, max: 5}), "#disk .armature-meter-value") == "0%"
    end

    test "uses the application's own value words" do
      doc = meter_doc(%{value_label: "18 GB free, low"})
      assert present?(doc, "#disk-bar[aria-valuetext='18 GB free, low']")
      assert text(doc, "#disk .armature-meter-value") == "18 GB free, low"
    end

    test "with no thresholds and no optimum it is neutral" do
      assert tone(%{}) == "neutral"
    end

    test "an optimum above high is good above high, fair between, poor below low" do
      thresholds = %{max: 64, low: 10, high: 30, optimum: 64}
      assert tone(Map.put(thresholds, :value, 40)) == "good"
      assert tone(Map.put(thresholds, :value, 30)) == "fair"
      assert tone(Map.put(thresholds, :value, 10)) == "fair"
      assert tone(Map.put(thresholds, :value, 9)) == "poor"
    end

    test "an optimum below low is good below low, fair between, poor above high" do
      thresholds = %{max: 1000, low: 200, high: 500, optimum: 0}
      assert tone(Map.put(thresholds, :value, 180)) == "good"
      assert tone(Map.put(thresholds, :value, 200)) == "fair"
      assert tone(Map.put(thresholds, :value, 500)) == "fair"
      assert tone(Map.put(thresholds, :value, 501)) == "poor"
    end

    test "an optimum between the thresholds is good between them and fair outside" do
      thresholds = %{low: 20, high: 80, optimum: 50}
      assert tone(Map.put(thresholds, :value, 50)) == "good"
      assert tone(Map.put(thresholds, :value, 10)) == "fair"
      assert tone(Map.put(thresholds, :value, 90)) == "fair"
    end

    test "missing thresholds default to the ends and the optimum to the middle" do
      assert tone(%{value: 90, low: 25}) == "good"
      assert tone(%{value: 10, low: 25}) == "fair"

      assert tone(%{value: 10, optimum: 100, high: 50}) == "fair"
    end
  end

  describe "progress" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Atoms.progress id="import" label="Import" value={1} max={3} />
          <Atoms.progress id="storage" label="Storage" value={3.2} max={8} value_label="3.2 of 8 GB" />
          <Atoms.progress id="export" label="Preparing export" />
          """
        end)

      %{doc: doc}
    end

    test "is a native progress named by its visible label", %{doc: doc} do
      assert present?(
               doc,
               "progress#import-bar[aria-labelledby=import-label][value='1'][max='3']"
             )

      assert text(doc, "#import-label") == "Import"
    end

    test "says the rounded percentage by default, once for sight and once as value text",
         %{doc: doc} do
      assert present?(doc, "#import-bar[aria-valuetext='33%']")
      assert present?(doc, "#import .armature-progress-value[aria-hidden=true]")
      assert text(doc, "#import .armature-progress-value") == "33%"
    end

    test "uses the application's own value words", %{doc: doc} do
      assert present?(doc, "#storage-bar[aria-valuetext='3.2 of 8 GB']")
      assert text(doc, "#storage .armature-progress-value") == "3.2 of 8 GB"
    end

    test "without a value is indeterminate and shows no value words", %{doc: doc} do
      refute present?(doc, "#export-bar[value]")
      refute present?(doc, "#export-bar[aria-valuetext]")
      refute present?(doc, "#export .armature-progress-value")
    end

    test "is not a live region", %{doc: doc} do
      refute present?(doc, "#import[aria-live], #import [aria-live], #import [role=status]")
    end
  end

  describe "menu_item" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Atoms.menu_item id="rename" phx-click="rename">Rename</Atoms.menu_item>
          <Atoms.menu_item id="download" disabled>Download</Atoms.menu_item>
          <Atoms.menu_item id="archive" tone="error">Archive</Atoms.menu_item>
          """
        end)

      %{doc: doc}
    end

    test "is a native button with the menuitem role", %{doc: doc} do
      assert present?(doc, "button#rename[type=button][role=menuitem]")
    end

    test "forwards its action", %{doc: doc} do
      assert present?(doc, "#rename[phx-click=rename]")
    end

    test "a disabled item stays focusable", %{doc: doc} do
      assert present?(doc, "#download[aria-disabled=true]")
      refute present?(doc, "#download[disabled]")
    end

    test "an enabled item is not marked disabled", %{doc: doc} do
      refute present?(doc, "#rename[aria-disabled]")
    end

    test "the error tone marks a destructive item", %{doc: doc} do
      assert present?(doc, "#archive.armature-menu-item-error")
      refute present?(doc, "#rename.armature-menu-item-error")
    end
  end

  describe "the vendored icon set" do
    test "lists its names in order" do
      assert Armature.Icons.names() == Enum.sort(Armature.Icons.names())
    end

    test "includes the glyphs Armature draws itself" do
      assert ~w(search x monitor sun moon) -- Armature.Icons.names() == []
    end

    test "every glyph is made only of plain SVG shapes" do
      for name <- Armature.Icons.names() do
        tags =
          ~r/<([a-z]+)/
          |> Regex.scan(Armature.Icons.glyph!(name), capture: :all_but_first)
          |> List.flatten()
          |> Enum.uniq()

        assert tags != [] and tags -- ~w(path circle rect line polyline polygon ellipse) == [],
               "#{name} has #{inspect(tags)}"
      end
    end

    test "ships Lucide's licence for the pinned version" do
      licence = File.read!(Path.expand("../../priv/icons/LICENSE.txt", __DIR__))
      assert "priv/icons" in Mix.Project.config()[:package][:files]
      assert licence =~ "ISC License"
      assert licence =~ "lucide-static npm package, version #{Armature.Icons.lucide_version()}"
    end
  end
end
