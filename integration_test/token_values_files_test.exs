defmodule Armature.Integration.TokenValuesFilesTest do
  @moduledoc """
  What real stylesheet files must show. The evaluator itself is proven on
  plain text in `test/token_values_test.exs`.
  """
  use ExUnit.Case, async: true
  alias Armature.Tokens.Values

  test "read joins stylesheet paths in the order given" do
    first = tmp_stylesheet(":root { --armature-space-4: 2rem; }")
    second = tmp_stylesheet(":root { --armature-space-4: 3rem; }")
    assert Values.read([first, second]).light.values["--armature-space-4"] == "3rem"
  end

  test "stylesheets are re-read on every call" do
    path = tmp_stylesheet(":root { --armature-space-4: 2rem; }")
    assert Values.read([path]).light.values["--armature-space-4"] == "2rem"
    File.write!(path, ":root { --armature-space-4: 4rem; }")
    assert Values.read([path]).light.values["--armature-space-4"] == "4rem"
  end

  test "check! raises for a failing stylesheet file" do
    path = tmp_stylesheet(":root { --armature-ink: #fff; --armature-paper: #ffffff; }")

    assert_raise ArgumentError,
                 ~r/light: --armature-ink on --armature-paper: 1.0:1, requires 4.5:1/,
                 fn -> Values.check!([path]) end
  end

  test "the compiled-in defaults match the shipped stylesheet file" do
    assert Values.defaults() ==
             File.read!(Application.app_dir(:armature, "priv/static/armature.css"))
  end

  defp tmp_stylesheet(css) do
    path =
      Path.join(System.tmp_dir!(), "armature-tokens-#{System.unique_integer([:positive])}.css")

    File.write!(path, css)
    on_exit(fn -> File.rm(path) end)
    path
  end
end
