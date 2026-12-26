defmodule Armature.Tokens.CascadeTest do
  use ExUnit.Case, async: true

  alias Armature.Tokens.{Cascade, Stylesheet}

  describe "values/3" do
    @layers """
    @layer first { :root { --normal: first; --important: first !important; } }
    @layer second { :root { --normal: second; --important: second !important; } }
    """

    test "a normal declaration in the latest layer wins" do
      assert values(@layers)["--normal"] == "second"
    end

    test "an important declaration in the earliest layer wins" do
      assert values(@layers)["--important"] == "first"
    end

    test "a preference media query applies only under that preference" do
      css = ":root { --a: 1; } @media (prefers-color-scheme: dark) { :root { --a: 2; } }"

      assert {values(css, :light)["--a"], values(css, :dark)["--a"]} == {"1", "2"}
    end

    test "a container inherits values computed at the root" do
      css = """
      :root { --base: root; --derived: var(--base); }
      [data-armature-theme="dark"] { --base: container; }
      """

      assert values(css, :light, :dark) == %{"--base" => "container", "--derived" => "root"}
    end

    test "a var() cycle resolves to a value that names the cycle" do
      css = ":root { --a: var(--b); --b: var(--a); }"

      assert values(css)["--a"] == "unresolved cycle: --a"
    end
  end

  describe "unevaluated/1" do
    test "a property on a supported selector is not reported" do
      assert unevaluated(":root { --a: 1; }") == %{}
    end

    test "a property under an excluded media query is not reported" do
      assert unevaluated("@media print { html { --a: 1; } }") == %{}
    end

    test "an unsupported selector is followed through var() references" do
      css = """
      html { --brand: #fff; }
      :root { --accent: var(--brand); --link: var(--accent, #000); --other: 1; }
      """

      assert unevaluated(css) == %{"--brand" => "html", "--accent" => "html", "--link" => "html"}
    end
  end

  defp values(css, system \\ :light, choice \\ :auto),
    do: css |> Stylesheet.parse() |> Cascade.values(system, choice)

  defp unevaluated(css), do: Cascade.unevaluated(Stylesheet.parse(css).rules)
end
