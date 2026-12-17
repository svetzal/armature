defmodule Armature.Tokens.Values do
  @moduledoc """
  Resolves the token stylesheet contract and checks its WCAG contrast pairs.

  `evaluate/1` is the pure evaluator over stylesheet text. `defaults/0` is
  Armature's shipped stylesheet (`priv/static/armature.css`), compiled into
  the library. `read/1` is the file-reading wrapper: it joins the defaults
  with consumer stylesheet paths, read on every call, and passes the joined
  text to `evaluate/1`. The evaluator handles `:root`, theme attribute selectors,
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
  `@container`, anonymous or nested `@layer` blocks, `@layer` blocks with a
  name list (such as `@layer a, b { ... }`), and any other use of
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

  # What a block's prelude means, decided once when the block opens: a named
  # cascade layer, a media query the evaluator classifies, an at-rule it cannot
  # evaluate (kept verbatim for error messages), or a style rule's selector.
  @typep scope ::
           {:layer, String.t()}
           | {:media, :dark | :light | :always | :excluded}
           | {:unsupported, String.t()}
           | {:style, String.t()}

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

  @external_resource "priv/static/armature.css"
  @defaults File.read!("priv/static/armature.css")

  @doc "Every evaluated context, in display order, with a readable label."
  @spec contexts() :: [{context(), String.t()}]
  def contexts, do: Enum.map(@contexts, fn {name, _} -> {name, Map.fetch!(@labels, name)} end)

  @doc """
  Returns Armature's shipped token stylesheet (`priv/static/armature.css`) as
  text, compiled into the library. Prepend it to consumer overrides before
  calling `evaluate/1`.
  """
  @spec defaults() :: String.t()
  def defaults, do: @defaults

  @doc """
  Reads stylesheet paths after the shipped defaults and returns values and pair
  results by context. The consumer files are read on every call; see
  `evaluate/1`.
  """
  @spec read([Path.t()]) :: results()
  def read(paths \\ []) do
    [defaults() | Enum.map(paths, &File.read!/1)]
    |> Enum.join("\n")
    |> evaluate()
  end

  @doc """
  Evaluates complete stylesheet text and returns values and pair results by
  context, without touching the filesystem.

  The text must include the defaults (`defaults/0`) followed by any
  overrides, in load order, as `read/1` would join them.

      Armature.Tokens.Values.evaluate(
        Armature.Tokens.Values.defaults() <> ":root { --armature-ink: #000; }"
      )
  """
  @spec evaluate(String.t()) :: results()
  def evaluate(css) do
    %{rules: rules, layers: layers} = parse(css)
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
    case paths |> read() |> failures() do
      [] -> :ok
      failures -> raise ArgumentError, Enum.join(failures, "\n")
    end
  end

  @doc false
  # One line per failing pair, naming its context, ratio (or error) and
  # requirement. `check!/1` raises with these lines.
  @spec failures(results()) :: [String.t()]
  def failures(results) do
    for {theme, result} <- results, pair <- result.pairs, not pair.pass? do
      "#{theme}: #{pair.foreground} on #{pair.background}: " <>
        "#{pair.ratio || pair.error}:1, requires #{pair.minimum}:1"
    end
  end

  @doc "Extracts token declarations from stylesheet rules in source order, including nested rules."
  @spec rules(String.t()) :: [{String.t(), [{String.t(), String.t()}]}]
  def rules(css), do: Enum.map(parse(css).rules, &{&1.selector, &1.declarations})

  defp parse(css) do
    css
    |> String.replace(~r{/\*.*?\*/}s, "")
    |> String.split(~r/([{}])/, include_captures: true, trim: true)
    |> walk("", [], [], [], 0)
  end

  # Walks the brace tokens with a stack of open blocks, innermost first. Each
  # `{` opens a block named by the text before it; each `}` closes the
  # innermost one. Text directly inside a style rule, before or after a nested
  # block, is that rule's body. Layer names are collected in source order, from
  # `@layer a, b;` statements and from the `@layer` blocks themselves.
  defp walk([], text, [], rules, layers, _opened) do
    %{
      rules: rules |> Enum.sort_by(& &1.order) |> Enum.map(&Map.delete(&1, :order)),
      layers: text |> add_layer_statements(layers) |> Enum.reverse() |> Enum.uniq()
    }
  end

  defp walk([], _text, [_ | _], _rules, _layers, _opened),
    do: raise(ArgumentError, "Unbalanced braces: the stylesheet ends inside an open block")

  defp walk(["}" | _], _text, [], _rules, _layers, _opened),
    do: raise(ArgumentError, "Unbalanced braces: a closing brace has no open block")

  defp walk(["}" | rest], text, [block | stack], rules, layers, opened) do
    layers = add_layer_statements(text, layers)
    walk(rest, "", stack, close(add_body(block, text), rules), layers, opened)
  end

  defp walk(["{" | rest], text, stack, rules, layers, opened) do
    {body, prelude} = split_prelude(text)
    stack = add_body(stack, body)
    scope = classify_prelude(prelude)
    block = %{scope: scope, context: Enum.map(stack, & &1.scope), body: [], order: opened}
    layers = body |> add_layer_statements(layers) |> add_layer_block(scope)
    walk(rest, "", [block | stack], rules, layers, opened + 1)
  end

  defp walk([text | rest], _text, stack, rules, layers, opened),
    do: walk(rest, text, stack, rules, layers, opened)

  defp split_prelude(text) do
    {body, [prelude]} = text |> String.split(";") |> Enum.split(-1)
    {Enum.join(body, ";"), String.trim(prelude)}
  end

  @spec classify_prelude(String.t()) :: scope()
  defp classify_prelude("@media" <> condition = prelude) do
    case media(condition) do
      :unsupported -> {:unsupported, prelude}
      scheme -> {:media, scheme}
    end
  end

  # A block layer takes exactly one name; an anonymous layer or a name list
  # cannot be evaluated.
  defp classify_prelude("@" <> _ = prelude) do
    case Regex.run(~r/\A@layer\s+([^,]+)\z/, prelude, capture: :all_but_first) do
      [name] -> {:layer, String.trim(name)}
      nil -> {:unsupported, prelude}
    end
  end

  defp classify_prelude(selector), do: {:style, selector}

  # Layer names are prepended; `walk/6` reverses them once at the end. Only
  # statements terminated by `;` declare layers.
  defp add_layer_statements(text, layers) do
    statements = text |> String.split(";") |> Enum.drop(-1)

    names =
      for statement <- statements,
          [_, list] <- Regex.scan(~r/@layer\s+(.+)/s, statement),
          name <- String.split(list, ",", trim: true),
          do: String.trim(name)

    Enum.reverse(names, layers)
  end

  defp add_layer_block(layers, {:layer, name}), do: [name | layers]
  defp add_layer_block(layers, _scope), do: layers

  defp add_body([], _text), do: []
  defp add_body([block | stack], text), do: [add_body(block, text) | stack]
  defp add_body(block, ""), do: block
  defp add_body(block, text), do: %{block | body: [text | block.body]}

  # Only style rules declare properties; at-rules group other rules. An empty
  # rule body, such as `:root {}`, declares nothing.
  defp close(%{scope: {:style, selector}, body: [_ | _]} = block, rules) do
    body = block.body |> Enum.reverse() |> Enum.join(";")

    rule = %{
      selector: selector,
      declarations: declarations(body),
      context: block.context,
      order: block.order
    }

    [rule | rules]
  end

  defp close(_block, rules), do: rules

  defp declarations(body) do
    Regex.scan(~r/(--[\w-]+)\s*:\s*([^;{}]+)(?:;|$)/, body)
    |> Enum.map(fn [_, name, value] -> {name, String.trim(value)} end)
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
