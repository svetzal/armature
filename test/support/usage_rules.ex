defmodule Armature.UsageRules do
  @moduledoc false
  # Reads the names usage-rules.md gives agents, from its text, and decides
  # which of them the component API lacks.

  # Backticked words that are values or HTML and CSS terms rather than
  # component, attribute or slot names.
  @values ~w(select textarea checkbox compact attr slot outline script head)

  @doc "Each distinct `Armature.*` module name in the text."
  @spec module_names(String.t()) :: [String.t()]
  def module_names(text) do
    for [module] <- ~r/\bArmature(?:\.[A-Z]\w*)+/ |> Regex.scan(text) |> Enum.uniq(), do: module
  end

  @doc "Whether a module name refers to a module that exists."
  @spec module_exists?(String.t()) :: boolean()
  def module_exists?(module) do
    Code.ensure_loaded?(Module.safe_concat([module]))
  rescue
    ArgumentError -> false
  end

  @doc "Each distinct backticked lower-case name, with any attribute value stripped."
  @spec backticked_names(String.t()) :: [String.t()]
  def backticked_names(text) do
    ~r/`([a-z][a-z0-9_]*)(?:="[^"]*"|=\{[^}]*\})?`/
    |> Regex.scan(text)
    |> Enum.map(fn [_, name | _] -> name end)
    |> Enum.uniq()
  end

  @doc "Backticked names in the text that are no component, attribute, slot, node field or known value."
  @spec unknown_names(String.t()) :: [String.t()]
  def unknown_names(text) do
    known = known_names()
    text |> backticked_names() |> Enum.reject(&(&1 in known or &1 in @values))
  end

  defp known_names do
    components = Enum.flat_map(Armature.UI.Registry.modules(), & &1.__components__())

    components
    |> Enum.flat_map(fn {name, spec} ->
      slot_attrs = Enum.flat_map(spec.slots, fn slot -> Enum.map(slot.attrs, & &1.name) end)
      [name | Enum.map(spec.attrs, & &1.name) ++ Enum.map(spec.slots, & &1.name) ++ slot_attrs]
    end)
    |> Kernel.++(
      Map.keys(%Armature.Registry.Node{
        id: :x,
        level: :atom,
        module: X,
        function: :x,
        purpose: ""
      })
    )
    |> Enum.map(&Atom.to_string/1)
    |> MapSet.new()
  end
end
