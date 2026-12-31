defmodule Armature.Components.Molecules.ButtonsTest do
  use Armature.ComponentsCase, async: true
  alias Armature.Components.Molecules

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
