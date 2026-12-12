defmodule Armature.TestNamesTest do
  # AGENTS.md: "A test verifies one behaviour and is named for it. If the name
  # needs "and" or a comma, split the test". These tests hold both suites'
  # names to that rule. They read names, not bodies, so whether a test asserts
  # one behaviour still rests on review.
  use ExUnit.Case, async: true

  @root Path.expand("..", __DIR__)

  @exunit_name ~r/^[ \t]*test[ \t]*\(?\s*"((?:\\.|[^"\\])*)"/m
  @playwright_title ~r/\btest\(\s*(?|'((?:\\.|[^'\\])*)'|"((?:\\.|[^"\\])*)"|`((?:\\.|[^`\\])*)`)/

  test "every ExUnit test name states one behaviour" do
    assert_one_behaviour("test/**/*_test.exs", @exunit_name)
  end

  test "every Playwright test title states one behaviour" do
    assert_one_behaviour("test/browser/*.spec.js", @playwright_title)
  end

  defp assert_one_behaviour(glob, pattern) do
    names =
      for path <- Path.wildcard(Path.join(@root, glob)), name <- names(path, pattern), do: name

    assert names != [], "no test names found in #{glob}"

    joined = for {place, name} <- names, joined?(name), do: "  #{place} #{name}"

    assert joined == [], """
    A test verifies one behaviour and is named for it. If the name needs "and" \
    or a comma, split the test (AGENTS.md):

    #{Enum.join(joined, "\n")}
    """
  end

  defp names(path, pattern) do
    source = File.read!(path)

    for [{start, _}, {name_start, length}] <- Regex.scan(pattern, source, return: :index) do
      line = source |> binary_part(0, start) |> String.split("\n") |> length()
      {"#{Path.relative_to(path, @root)}:#{line}", binary_part(source, name_start, length)}
    end
  end

  # An interpolation's code is not part of the name.
  defp joined?(name),
    do: name |> String.replace(~r/[$#]\{[^}]*\}/, "") |> String.match?(~r/,|\band\b/i)
end
