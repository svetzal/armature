defmodule Armature.Tokens.Values do
  @moduledoc """
  Resolves the token stylesheet contract and checks its WCAG contrast pairs.

  `evaluate/1` is the pure evaluator over stylesheet text. `read/1` is the
  file-reading wrapper: it reads Armature's shipped defaults followed by
  consumer stylesheet paths on every call and passes the joined text to
  `evaluate/1`. The evaluator handles `:root`, theme attribute selectors,
  cascade layers, specificity, source order and `!important` in six contexts:
  the system colour preference (light or dark) crossed with the container's
  theme (none, explicit light or explicit dark). See `contexts/0`. Other media
  conditions are excluded: these results describe the ordinary colour schemes, not forced
  colours, reduced motion or viewport-specific target sizes.

  This is a deliberately scoped token evaluator, not a browser CSS engine.
  Use literal opaque hex or RGB colours (or `var()` references with optional
  fallbacks) in these selectors. Unsupported colours and unresolved references
  fail the check rather than silently passing. Imports must be supplied as
  separate paths, in load order. Load the same files in the browser layout.

  The evaluator reads custom properties declared on `:root`,
  `:root:where(:not([data-armature-theme="light"]))`,
  `:root:not([data-armature-theme="light"])`, `[data-armature-theme]` and
  `[data-armature-theme="light"]` or `"dark"` (single, double or no quotes),
  inside at most one named `@layer` and media queries that are exactly
  `(prefers-color-scheme: dark)` or `(prefers-color-scheme: light)`,
  optionally preceded by `screen`, `all` or `only` and `and`, in any case and
  spacing. A bare `@media screen` or `@media all` always applies.

  A declaration it cannot evaluate fails the check when a required pair
  depends on it, directly or through `var()`: the pair gets no ratio and an
  error naming the selector or at-rule, in every context. This covers other
  selectors (such as `html` or `.card`), nested style rules, `@supports`,
  `@container`, anonymous or nested `@layer` blocks, and any other use of
  `prefers-color-scheme`. Unbalanced braces raise `ArgumentError`.
  Declarations under other media conditions are excluded, as above.
  """

  alias Armature.Tokens

  @type context ::
          :light
          | :dark
          | :explicit_light
          | :explicit_dark
          | :explicit_light_on_dark_system
          | :explicit_dark_on_light_system
  @type pair :: %{
          foreground: String.t(),
          background: String.t(),
          minimum: number(),
          ratio: float() | nil,
          error: String.t() | nil,
          pass?: boolean()
        }
  @type result :: %{values: %{String.t() => String.t()}, pairs: [pair()]}
  @type results :: %{context() => result()}

  # The system colour preference and the container's explicit theme are
  # independent: an explicit theme can be shown while the system prefers the
  # other scheme, and preference media queries still apply inside it. Each
  # context is {system preference, container theme}; :auto sets no attribute.
  @contexts [
    light: {:light, :auto},
    dark: {:dark, :auto},
    explicit_light: {:light, :light},
    explicit_dark: {:dark, :dark},
    explicit_light_on_dark_system: {:dark, :light},
    explicit_dark_on_light_system: {:light, :dark}
  ]

  @labels %{
    light: "Light (Auto)",
    dark: "Dark (Auto)",
    explicit_light: "Light (explicit)",
    explicit_dark: "Dark (explicit)",
    explicit_light_on_dark_system: "Light (explicit, system dark)",
    explicit_dark_on_light_system: "Dark (explicit, system light)"
  }

  @doc "Every evaluated context, in display order, with a readable label."
  @spec contexts() :: [{context(), String.t()}]
  def contexts, do: Enum.map(@contexts, fn {name, _} -> {name, Map.fetch!(@labels, name)} end)

  @doc """
  Reads stylesheet paths after the shipped defaults and returns values and pair
  results by context. The files are read on every call; see `evaluate/1`.
  """
  @spec read([Path.t()]) :: results()
  def read(paths \\ []) do
    [default_path() | paths]
    |> Enum.map_join("\n", &File.read!/1)
    |> evaluate()
  end

  @doc """
  Evaluates complete stylesheet text and returns values and pair results by
  context, without touching the filesystem.

  The text must include the defaults (`priv/static/armature.css`) followed by
  any overrides, in load order, as `read/1` would join them.

      Armature.Tokens.Values.evaluate(defaults <> ":root { --armature-ink: #000; }")
  """
  @spec evaluate(String.t()) :: results()
  def evaluate(css) do
    rules = parse(css)
    layers = layer_order(css)
    unevaluated = unevaluated(rules)

    Map.new(@contexts, fn {name, {system, choice}} ->
      root = cascade(rules, layers, system, :auto, :root, %{}) |> resolve_values()

      values =
        if choice == :auto,
          do: root,
          else: cascade(rules, layers, system, choice, :container, root)

      values = resolve_values(values)
      {name, %{values: values, pairs: pairs(values, unevaluated)}}
    end)
  end

  @doc """
  Checks all required pairs in every context (automatic themes, explicit
  themes, and explicit themes under the opposite system preference), raising
  `ArgumentError` with each failing context and pair. Returns `:ok` on success.

      assert :ok = Armature.Tokens.Values.check!(["assets/css/tokens.css"])
  """
  @spec check!([Path.t()]) :: :ok
  def check!(paths \\ []) do
    failures =
      for {theme, result} <- read(paths), pair <- result.pairs, not pair.pass? do
        "#{theme}: #{pair.foreground} on #{pair.background}: " <>
          "#{pair.ratio || pair.error}:1, requires #{pair.minimum}:1"
      end

    if failures != [], do: raise(ArgumentError, Enum.join(failures, "\n"))
    :ok
  end

  @doc "Extracts token declarations from stylesheet rules in source order, including nested rules."
  @spec rules(String.t()) :: [{String.t(), [{String.t(), String.t()}]}]
  def rules(css), do: Enum.map(parse(css), &{&1.selector, &1.declarations})

  defp default_path, do: Application.app_dir(:armature, "priv/static/armature.css")

  defp parse(css) do
    css
    |> String.replace(~r{/\*.*?\*/}s, "")
    |> String.split(~r/([{}])/, include_captures: true, trim: true)
    |> walk("", [], [], 0)
  end

  # Walks the brace tokens with a stack of open blocks, innermost first. Each
  # `{` opens a block named by the text before it; each `}` closes the
  # innermost one. Text directly inside a style rule, before or after a nested
  # block, is that rule's body.
  defp walk([], _text, [], rules, _opened) do
    rules |> Enum.sort_by(& &1.order) |> Enum.map(&Map.delete(&1, :order))
  end

  defp walk([], _text, [_ | _], _rules, _opened),
    do: raise(ArgumentError, "Unbalanced braces: the stylesheet ends inside an open block")

  defp walk(["}" | _], _text, [], _rules, _opened),
    do: raise(ArgumentError, "Unbalanced braces: a closing brace has no open block")

  defp walk(["}" | rest], text, [block | stack], rules, opened) do
    walk(rest, "", stack, close(add_body(block, text), rules), opened)
  end

  defp walk(["{" | rest], text, stack, rules, opened) do
    {body, prelude} = split_prelude(text)
    stack = add_body(stack, body)
    block = %{prelude: prelude, context: Enum.map(stack, & &1.prelude), body: [], order: opened}
    walk(rest, "", [block | stack], rules, opened + 1)
  end

  defp walk([text | rest], _text, stack, rules, opened),
    do: walk(rest, text, stack, rules, opened)

  defp split_prelude(text) do
    {body, [prelude]} = text |> String.split(";") |> Enum.split(-1)
    {Enum.join(body, ";"), String.trim(prelude)}
  end

  defp add_body([], _text), do: []
  defp add_body([block | stack], text), do: [add_body(block, text) | stack]
  defp add_body(block, ""), do: block
  defp add_body(block, text), do: %{block | body: [text | block.body]}

  # At-rules group other rules and declare nothing themselves. An empty rule
  # body, such as `:root {}`, declares nothing.
  defp close(%{prelude: "@" <> _}, rules), do: rules
  defp close(%{body: []}, rules), do: rules

  defp close(block, rules) do
    body = block.body |> Enum.reverse() |> Enum.join(";")

    rule = %{
      selector: block.prelude,
      declarations: declarations(body),
      context: block.context,
      order: block.order
    }

    [rule | rules]
  end

  defp declarations(body) do
    Regex.scan(~r/(--[\w-]+)\s*:\s*([^;{}]+)(?:;|$)/, body)
    |> Enum.map(fn [_, name, value] -> {name, String.trim(value)} end)
  end

  defp layer_order(css) do
    css
    |> String.replace(~r{/\*.*?\*/}s, "")
    |> then(&Regex.scan(~r/@layer\s+([^;{}]+)[;{]/, &1))
    |> Enum.flat_map(fn [_, names] -> String.split(names, ",", trim: true) end)
    |> Enum.map(&String.trim/1)
    |> Enum.uniq()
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
    layer = Enum.find(context, &String.starts_with?(&1, "@layer "))

    index =
      if layer,
        do: Enum.find_index(layers, &(&1 == String.replace_prefix(layer, "@layer ", ""))),
        else: length(layers)

    if important?, do: -index, else: index
  end

  defp active?(context, system) do
    Enum.all?(context, fn
      "@layer " <> _ ->
        true

      "@media" <> condition ->
        case media(condition) do
          :always -> true
          scheme when scheme in [:dark, :light] -> scheme == system
          _ -> false
        end

      _ ->
        false
    end)
  end

  # Classifies a media query: :dark or :light for an exact colour-scheme
  # preference, :always for a bare `screen` or `all`, :unsupported for any
  # other use of prefers-color-scheme, and :excluded for any other condition.
  defp media(condition) do
    normalised =
      condition
      |> String.downcase()
      |> String.replace(~r/\s+/, " ")
      |> String.replace(~r/\s*:\s*/, ":")
      |> String.replace(~r/\(\s*/, "(")
      |> String.replace(~r/\s*\)/, ")")
      |> String.trim()
      |> String.replace(~r/^(?:only )?(?:screen|all)(?: and |$)/, "")

    cond do
      normalised == "(prefers-color-scheme:dark)" -> :dark
      normalised == "(prefers-color-scheme:light)" -> :light
      normalised == "" -> :always
      String.contains?(normalised, "prefers-color-scheme") -> :unsupported
      true -> :excluded
    end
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

  # Maps each custom property declared where the evaluator cannot follow it to
  # the selector or at-rule responsible, including properties that reference
  # one through var(). Rules under an excluded media query are out of scope.
  defp unevaluated(rules) do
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

  defp excluded?(rule) do
    Enum.any?(rule.context, &match?({:media, :excluded}, classify_context(&1)))
  end

  defp unsupported(rule) do
    case unsupported_context(rule.context) do
      nil ->
        if Enum.all?(selector_parts(rule.selector), &recognised?/1), do: nil, else: rule.selector

      "@" <> _ = at_rule ->
        at_rule

      parent ->
        "#{rule.selector} nested in #{parent}"
    end
  end

  @evaluated_media [{:media, :dark}, {:media, :light}, {:media, :always}]

  # At most one named cascade layer, plus media queries the evaluator reads.
  defp unsupported_context(context) do
    case Enum.split_with(context, &match?(:layer, classify_context(&1))) do
      {[_, _ | _] = layers, _others} -> hd(layers)
      {_layers, others} -> Enum.find(others, &(classify_context(&1) not in @evaluated_media))
    end
  end

  defp classify_context("@layer " <> name) when name != "", do: :layer
  defp classify_context("@media" <> condition), do: {:media, media(condition)}
  defp classify_context(_entry), do: :unsupported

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

  defp pairs(values, unevaluated) do
    for %{group: :colour} = token <- Tokens.all(), pair <- token.contrast do
      result =
        case Enum.find([token.name, pair.background], &Map.has_key?(unevaluated, &1)) do
          nil ->
            contrast(Map.get(values, token.name, ""), Map.get(values, pair.background, ""))

          name ->
            reason = Map.fetch!(unevaluated, name)
            %{ratio: nil, error: "Not evaluated: #{name} is declared in #{reason}"}
        end

      Map.merge(
        %{foreground: token.name, background: pair.background, minimum: pair.ratio},
        result
      )
      |> Map.put(:pass?, is_number(result.ratio) and result.ratio >= pair.ratio)
    end
  end

  defp contrast(foreground, background) do
    with {:ok, first} <- luminance(foreground), {:ok, second} <- luminance(background) do
      %{ratio: (max(first, second) + 0.05) / (min(first, second) + 0.05), error: nil}
    else
      {:error, value} -> %{ratio: nil, error: "Unsupported or unresolved colour: #{value}"}
    end
  end

  defp luminance(colour) do
    case channels(String.downcase(colour)) do
      {:ok, channels} ->
        value =
          channels
          |> Enum.map(&linearise/1)
          |> Enum.zip([0.2126, 0.7152, 0.0722])
          |> Enum.map(fn {channel, weight} -> channel * weight end)
          |> Enum.sum()

        {:ok, value}

      :error ->
        {:error, colour}
    end
  end

  defp channels("#" <> hex) when byte_size(hex) in [3, 6] do
    hex = if byte_size(hex) == 3, do: String.replace(hex, ~r/./, "\\0\\0"), else: hex

    if Regex.match?(~r/^[0-9a-f]{6}$/, hex) do
      {:ok, for(<<channel::binary-size(2) <- hex>>, do: String.to_integer(channel, 16) / 255)}
    else
      :error
    end
  end

  defp channels("rgb(" <> body) do
    parts = body |> String.trim_trailing(")") |> String.split(~r/[\s,]+/, trim: true)
    channels = Enum.map(parts, &rgb_channel/1)

    if length(channels) == 3 and Enum.all?(channels, &is_number/1),
      do: {:ok, channels},
      else: :error
  end

  defp channels(_), do: :error

  defp rgb_channel(value) do
    case Float.parse(value) do
      {number, ""} when number >= 0 and number <= 255 -> number / 255
      {number, "%"} when number >= 0 and number <= 100 -> number / 100
      _ -> :error
    end
  end

  defp linearise(channel) when channel <= 0.04045, do: channel / 12.92
  defp linearise(channel), do: :math.pow((channel + 0.055) / 1.055, 2.4)
end
