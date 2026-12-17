defmodule Armature.Integration.CatalogueStylesheetFilesTest do
  use ExUnit.Case, async: true

  import Armature.CssGuards

  setup do
    {:ok, css: File.read!("priv/catalogue/catalogue.css")}
  end

  test "every custom property it references belongs to the token contract", %{css: css} do
    assert unknown_properties(css) == MapSet.new()
  end

  test "defines no custom properties", %{css: css} do
    refute defines_properties?(css)
  end

  test "contains no colour literals", %{css: css} do
    refute colour_literal_outside_comments?(css)
  end

  test "uses declared variables instead of literal dimensions or durations", %{css: css} do
    refute literal_dimension?(css)
  end
end
