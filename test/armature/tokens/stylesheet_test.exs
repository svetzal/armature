defmodule Armature.Tokens.StylesheetTest do
  use ExUnit.Case, async: true

  alias Armature.Tokens.Stylesheet

  test "a rule is parsed with its enclosing scopes" do
    css = "@layer base { :root { --a: 1; color: red; --b: var(--a) } }"

    assert Stylesheet.parse(css).rules == [
             %{
               selector: ":root",
               declarations: [{"--a", "1"}, {"--b", "var(--a)"}],
               context: [{:layer, "base"}]
             }
           ]
  end

  test "rules keep the order in which their blocks open" do
    css = ".outer { --a: 1; .inner { --b: 2; } --c: 3; } .last { --d: 4; }"

    assert Enum.map(Stylesheet.parse(css).rules, & &1.selector) == [".outer", ".inner", ".last"]
  end

  test "a rule without declarations is omitted" do
    assert Stylesheet.parse(":root {}").rules == []
  end

  test "layers keep the order of their first occurrence" do
    css = "@layer early {} @media screen { @layer late, early; } @layer last {}"

    assert Stylesheet.parse(css).layers == ["early", "late", "last"]
  end

  for {condition, scope} <- [
        {"(prefers-color-scheme: dark)", {:media, :dark}},
        {"only screen and ( PREFERS-COLOR-SCHEME : LIGHT )", {:media, :light}},
        {"screen", {:media, :always}},
        {"(forced-colors: active)", {:media, :excluded}},
        {"not (prefers-color-scheme: dark)",
         {:unsupported, "@media not (prefers-color-scheme: dark)"}}
      ] do
    test "@media #{condition} is classified as #{inspect(scope)}" do
      css = "@media #{unquote(condition)} { :root { --a: 1; } }"

      assert [%{context: [unquote(Macro.escape(scope))]}] = Stylesheet.parse(css).rules
    end
  end

  test "an unclosed block raises an unbalanced braces error" do
    assert_raise ArgumentError, ~r/ends inside an open block/, fn ->
      Stylesheet.parse(":root { --a: 1;")
    end
  end

  test "a stray closing brace raises an unbalanced braces error" do
    assert_raise ArgumentError, ~r/has no open block/, fn ->
      Stylesheet.parse("} :root { --a: 1; }")
    end
  end
end
