defmodule Armature.Components.Molecules.ChoicesTest do
  use Armature.ComponentsCase, async: true
  alias Armature.Components.Molecules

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
end
