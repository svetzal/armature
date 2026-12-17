defmodule Armature.TestNames do
  @moduledoc false
  # Reads test names out of source text and decides whether a name joins two
  # behaviours. AGENTS.md: "A test verifies one behaviour and is named for it.
  # If the name needs "and" or a comma, split the test".

  @doc "Matches an ExUnit `test` name."
  def exunit_name, do: ~r/^[ \t]*test[ \t]*\(?\s*"((?:\\.|[^"\\])*)"/m

  @doc "Matches a Playwright `test(...)` title in any quote style."
  def playwright_title,
    do: ~r/\btest\(\s*(?|'((?:\\.|[^'\\])*)'|"((?:\\.|[^"\\])*)"|`((?:\\.|[^`\\])*)`)/

  @doc "Each name the pattern finds in the source, with its line number."
  @spec names(String.t(), Regex.t()) :: [{pos_integer(), String.t()}]
  def names(source, pattern) do
    for [{start, _}, {name_start, length}] <- Regex.scan(pattern, source, return: :index) do
      line = source |> binary_part(0, start) |> String.split("\n") |> length()
      {line, binary_part(source, name_start, length)}
    end
  end

  @doc "Whether a name joins behaviours with a comma or \"and\". Interpolated code does not count."
  @spec joined?(String.t()) :: boolean()
  def joined?(name),
    do: name |> String.replace(~r/[$#]\{[^}]*\}/, "") |> String.match?(~r/,|\band\b/i)
end
