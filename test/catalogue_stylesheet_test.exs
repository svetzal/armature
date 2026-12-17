defmodule Armature.CatalogueStylesheetTest do
  # Proves the catalogue stylesheet guards on inline CSS. The guards run
  # against priv/catalogue/catalogue.css in
  # integration_test/catalogue_stylesheet_files_test.exs.
  use ExUnit.Case, async: true

  import Armature.CssGuards

  test "a contract token reference is known" do
    assert unknown_properties(".example { color: var(--armature-ink); }") == MapSet.new()
  end

  test "a reference outside the token contract is reported" do
    assert unknown_properties(".example { color: var(--example-ink); }") ==
             MapSet.new(["--example-ink"])
  end

  test "a custom property declaration is detected" do
    assert defines_properties?(".example { --example-gap: 1rem; }")
  end

  test "a custom property reference is not a declaration" do
    refute defines_properties?(".example { gap: var(--armature-space-4); }")
  end

  test "a colour literal in a declaration is detected" do
    assert colour_literal_outside_comments?(".example { color: #123456; }")
  end

  test "a colour literal in a comment is ignored" do
    refute colour_literal_outside_comments?(
             "/* #123456 */ .example { color: var(--armature-ink); }"
           )
  end

  test "a literal dimension in a declaration is detected" do
    assert literal_dimension?(".example { gap: 12px; }")
  end

  test "a literal duration in a declaration is detected" do
    assert literal_dimension?(".example { transition-duration: 150ms; }")
  end

  test "a breakpoint dimension is allowed" do
    refute literal_dimension?(
             "@media (max-width: 600px) { .example { gap: var(--armature-space-4); } }"
           )
  end
end
