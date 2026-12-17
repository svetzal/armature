defmodule Armature.Integration.TestNamesFilesTest do
  # AGENTS.md: "A test verifies one behaviour and is named for it. If the name
  # needs "and" or a comma, split the test". These tests hold every suite's
  # names to that rule.
  use ExUnit.Case, async: true

  alias Armature.TestNames

  @root Path.expand("..", __DIR__)

  test "every ExUnit test name states one behaviour" do
    assert_one_behaviour(
      ["test/**/*_test.exs", "integration_test/**/*_test.exs"],
      TestNames.exunit_name()
    )
  end

  test "every Playwright test title states one behaviour" do
    assert_one_behaviour(["test/browser/*.spec.js"], TestNames.playwright_title())
  end

  defp assert_one_behaviour(globs, pattern) do
    names =
      for glob <- globs,
          path <- Path.wildcard(Path.join(@root, glob)),
          {line, name} <- TestNames.names(File.read!(path), pattern),
          do: {"#{Path.relative_to(path, @root)}:#{line}", name}

    assert names != [], "no test names found in #{Enum.join(globs, ", ")}"

    joined = for {place, name} <- names, TestNames.joined?(name), do: "  #{place} #{name}"

    assert joined == [], """
    A test verifies one behaviour and is named for it. If the name needs "and" \
    or a comma, split the test (AGENTS.md):

    #{Enum.join(joined, "\n")}
    """
  end
end
