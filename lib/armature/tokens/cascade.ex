defmodule Armature.Tokens.Cascade do
  @moduledoc false
  # Resolves the custom property values of a parsed stylesheet, and names the
  # properties whose declarations it cannot evaluate.

  alias Armature.Tokens.Stylesheet

  @type system :: :light | :dark
  @type choice :: :auto | :light | :dark

  # Resolves the values under a system colour preference and a container theme;
  # `:auto` sets no container theme. A container inherits computed values, so
  # the root is resolved before the container's declarations cascade over it.
  @spec values(Stylesheet.t(), system(), choice()) :: %{String.t() => String.t()}
  def values(%{rules: rules, layers: layers}, system, choice) do
    root = cascade(rules, layers, system, :auto, :root, %{}) |> resolve_values()

    values =
      if choice == :auto,
        do: root,
        else: cascade(rules, layers, system, choice, :container, root)

    resolve_values(values)
  end

  # Maps each custom property declared where the evaluator cannot follow it to
  # the selector or at-rule responsible, including properties that reference
  # one through var(). Rules under an excluded media query are out of scope.
  @spec unevaluated([Stylesheet.rule()]) :: %{String.t() => String.t()}
  def unevaluated(rules) do
    rules = Enum.reject(rules, &excluded?/1)

    rules
    |> Enum.flat_map(fn rule ->
      case unsupported(rule) do
        nil -> []
        reason -> Enum.map(rule.declarations, fn {name, _value} -> {name, reason} end)
      end
    end)
    |> Map.new()
    |> follow_references(rules)
  end

  defp cascade(rules, layers, system, choice, target, inherited) do
    rules
    |> Enum.with_index()
    |> Enum.reduce(%{}, fn {rule, index}, acc ->
      specificity = specificity(rule.selector, system, choice, target)

      if specificity && active?(rule.context, system) do
        Enum.reduce(Enum.with_index(rule.declarations), acc, fn {{name, raw}, declaration_index},
                                                                values ->
          important? = String.ends_with?(raw, "!important")
          value = raw |> String.replace(~r/\s*!important$/, "") |> String.trim()

          rank =
            {important?, layer_rank(rule.context, layers, important?), specificity, index,
             declaration_index}

          Map.update(values, name, {rank, value}, fn previous ->
            if elem(previous, 0) > rank, do: previous, else: {rank, value}
          end)
        end)
      else
        acc
      end
    end)
    |> Map.new(fn {name, {_rank, value}} -> {name, value} end)
    |> then(&Map.merge(inherited, &1))
  end

  defp layer_rank(context, layers, important?) do
    index =
      case Enum.find(context, &match?({:layer, _}, &1)) do
        {:layer, name} -> Enum.find_index(layers, &(&1 == name))
        nil -> length(layers)
      end

    if important?, do: -index, else: index
  end

  defp active?(context, system) do
    Enum.all?(context, fn
      {:layer, _name} -> true
      {:media, :always} -> true
      {:media, scheme} -> scheme == system
      _unsupported_or_style -> false
    end)
  end

  defp specificity(selectors, system, choice, target) do
    selectors
    |> selector_parts()
    |> Enum.map(&selector_specificity(&1, system, choice, target))
    |> Enum.reject(&is_nil/1)
    |> Enum.max(fn -> nil end)
  end

  defp selector_parts(selectors) do
    selectors
    |> String.split(",")
    |> Enum.map(fn selector ->
      selector
      |> String.trim()
      |> String.replace("'", "\"")
      |> String.replace(
        ~r/\[data-armature-theme=(light|dark)\]/,
        "[data-armature-theme=\"\\1\"]"
      )
    end)
  end

  defp selector_specificity(":root", _system, _choice, :root), do: 1

  defp selector_specificity(
         ":root:not([data-armature-theme=\"light\"])",
         _system,
         _choice,
         :root
       ),
       do: 2

  defp selector_specificity(
         ":root:where(:not([data-armature-theme=\"light\"]))",
         :dark,
         _choice,
         :root
       ),
       do: 1

  defp selector_specificity("[data-armature-theme]", _system, _choice, :container), do: 1

  defp selector_specificity(selector, _system, theme, :container) do
    if selector == ~s([data-armature-theme="#{theme}"]), do: 1
  end

  defp selector_specificity(_selector, _system, _choice, _target), do: nil

  defp excluded?(rule), do: {:media, :excluded} in rule.context

  defp unsupported(rule) do
    case unsupported_context(rule.context) do
      nil ->
        if Enum.all?(selector_parts(rule.selector), &recognised?/1), do: nil, else: rule.selector

      {:layer, name} ->
        "@layer #{name}"

      {:unsupported, at_rule} ->
        at_rule

      {:style, parent} ->
        "#{rule.selector} nested in #{parent}"
    end
  end

  # At most one named cascade layer, plus media queries the evaluator reads.
  # Returns the innermost scope that breaks either rule.
  defp unsupported_context(context) do
    case Enum.split_with(context, &match?({:layer, _}, &1)) do
      {[_, _ | _] = layers, _others} -> hd(layers)
      {_layers, others} -> Enum.find(others, &(not match?({:media, _}, &1)))
    end
  end

  defp recognised?(selector) do
    for system <- [:light, :dark],
        choice <- [:auto, :light, :dark],
        target <- [:root, :container] do
      selector_specificity(selector, system, choice, target)
    end
    |> Enum.any?()
  end

  defp follow_references(unevaluated, rules) do
    additions =
      for rule <- rules,
          {name, value} <- rule.declarations,
          not Map.has_key?(unevaluated, name),
          [_, reference] <- Regex.scan(~r/var\(\s*(--[\w-]+)/, value),
          Map.has_key?(unevaluated, reference),
          into: %{},
          do: {name, Map.fetch!(unevaluated, reference)}

    if additions == %{},
      do: unevaluated,
      else: follow_references(Map.merge(unevaluated, additions), rules)
  end

  defp resolve_values(values) do
    Map.new(values, fn {name, value} -> {name, resolve(value, values, [name])} end)
  end

  defp resolve(value, values, seen) do
    Regex.replace(~r/var\(\s*(--[\w-]+)\s*(?:,\s*([^()]+))?\)/, value, fn _, name, fallback ->
      if name in seen do
        "unresolved cycle: #{name}"
      else
        resolve(Map.get(values, name, String.trim(fallback)), values, [name | seen])
      end
    end)
  end
end
