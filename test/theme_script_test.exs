defmodule Armature.ThemeScriptTest do
  # armature-theme.js enhances theme switches on pages without a LiveView
  # socket. These tests hold the contract between the script, the markup it
  # looks for and the package that ships it.
  use ExUnit.Case, async: true
  use Phoenix.Component
  import Armature.MarkupHelpers
  alias Armature.Components.Molecules

  @script_path Path.expand("../priv/static/armature-theme.js", __DIR__)

  test "the script ships in the Hex package" do
    files = Mix.Project.config()[:package][:files]
    assert "priv/static" in files
    assert File.regular?(@script_path)
  end

  describe "a controller-rendered switch" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.theme_switch id="theme" value="dark" />
          """
        end)

      %{doc: doc}
    end

    test "is a form the script can find", %{doc: doc} do
      assert present?(doc, "form#theme.armature-theme-switch[data-armature-theme-switch]")
    end

    test "checks the radio for its value", %{doc: doc} do
      assert present?(doc, "#theme input[type=radio][name=theme][value=dark][checked]")
    end

    test "groups its choices under a legend", %{doc: doc} do
      assert present?(doc, "#theme fieldset > legend")
    end

    test "has no LiveView bindings", %{doc: doc} do
      refute present?(doc, "#theme[phx-change], #theme[phx-submit]")
    end
  end

  describe "a LiveView switch" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.theme_switch id="theme" event="theme" />
          """
        end)

      %{doc: doc}
    end

    test "is a form the script can find", %{doc: doc} do
      assert present?(doc, "form#theme[data-armature-theme-switch]")
    end

    test "keeps its event bindings", %{doc: doc} do
      assert present?(doc, "form#theme[phx-change=theme][phx-submit=theme]")
    end
  end
end
