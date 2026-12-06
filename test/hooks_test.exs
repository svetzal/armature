defmodule Armature.HooksTest do
  # The shipped hook files in priv/static are the one roster of LiveView
  # hooks. The preview derives its roster from them; these tests hold the
  # browser host, the component markup and the Hex package to the same set.
  use ExUnit.Case, async: true

  @static Path.expand("../priv/static", __DIR__)
  @connect Path.expand("browser/connect.js", __DIR__)
  @components Path.expand("../lib/armature/components", __DIR__)

  setup_all do
    %{shipped: shipped_hooks(), connect: File.read!(@connect)}
  end

  test "the browser host imports every shipped hook", %{shipped: shipped, connect: connect} do
    imported =
      ~r{^import (Armature\w+) from '/assets/armature-[\w-]+\.js';$}m
      |> Regex.scan(connect, capture: :all_but_first)
      |> MapSet.new(fn [hook] -> hook end)

    assert imported == shipped
  end

  test "the browser host registers every shipped hook", %{shipped: shipped, connect: connect} do
    [registered] = Regex.run(~r/hooks: \{([^}]*)\}/, connect, capture: :all_but_first)
    registered = registered |> String.split(",", trim: true) |> MapSet.new(&String.trim/1)

    assert registered == shipped
  end

  test "every hook the components name ships", %{shipped: shipped} do
    named =
      Path.wildcard(Path.join(@components, "**/*.ex"))
      |> Enum.flat_map(fn path ->
        Regex.scan(~r/phx-hook=[^\n]*?"(Armature\w+)"/, File.read!(path), capture: :all_but_first)
      end)
      |> MapSet.new(fn [hook] -> hook end)

    assert MapSet.size(named) > 0
    assert MapSet.subset?(named, shipped)
  end

  test "the hooks ship in the Hex package" do
    assert "priv/static" in Mix.Project.config()[:package][:files]
  end

  # A hook is a shipped file whose module ends in `export default ArmatureX;`,
  # the same rule examples/preview.exs uses to build its roster.
  defp shipped_hooks do
    Path.wildcard(Path.join(@static, "armature-*.js"))
    |> Enum.flat_map(fn path ->
      Regex.scan(~r/^export default (Armature\w+);$/m, File.read!(path), capture: :all_but_first)
    end)
    |> MapSet.new(fn [hook] -> hook end)
  end
end
