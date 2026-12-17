defmodule Armature.HookRoster do
  @moduledoc false
  # Reads LiveView hook names out of source text. The shipped hook files in
  # priv/static are the one roster; the browser host and the component markup
  # are held to it. Each function takes file contents, never paths.

  @doc "Hooks shipped by these files: each module ending in `export default ArmatureX;`."
  @spec shipped([String.t()]) :: MapSet.t(String.t())
  def shipped(sources), do: scan_all(sources, ~r/^export default (Armature\w+);$/m)

  @doc "Hooks the browser host imports from `/assets/armature-*.js`."
  @spec imported(String.t()) :: MapSet.t(String.t())
  def imported(connect),
    do: scan_all([connect], ~r{^import (Armature\w+) from '/assets/armature-[\w-]+\.js';$}m)

  @doc "Hooks the browser host registers with its LiveSocket."
  @spec registered(String.t()) :: MapSet.t(String.t())
  def registered(connect) do
    case Regex.run(~r/hooks: \{([^}]*)\}/, connect, capture: :all_but_first) do
      [hooks] -> hooks |> String.split(",", trim: true) |> MapSet.new(&String.trim/1)
      nil -> MapSet.new()
    end
  end

  @doc "Hooks named by `phx-hook` attributes in component source."
  @spec named([String.t()]) :: MapSet.t(String.t())
  def named(sources), do: scan_all(sources, ~r/phx-hook=[^\n]*?"(Armature\w+)"/)

  defp scan_all(sources, pattern) do
    sources
    |> Enum.flat_map(&Regex.scan(pattern, &1, capture: :all_but_first))
    |> MapSet.new(fn [hook] -> hook end)
  end
end
