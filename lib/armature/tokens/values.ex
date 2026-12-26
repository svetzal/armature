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
  alias Armature.Tokens.{Cascade, Contrast, Stylesheet}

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
    stylesheet = Stylesheet.parse(css)
    unevaluated = Cascade.unevaluated(stylesheet.rules)

    Map.new(@contexts, fn {name, {system, choice}} ->
      values = Cascade.values(stylesheet, system, choice)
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
        "#{measured(pair)}, requires #{pair.minimum}:1"
    end
  end

  defp measured(%{ratio: nil, error: error}), do: error
  defp measured(%{ratio: ratio}), do: "#{ratio}:1"

  @doc "Extracts token declarations from stylesheet rules in source order, including nested rules."
  @spec rules(String.t()) :: [{String.t(), [{String.t(), String.t()}]}]
  def rules(css), do: Enum.map(Stylesheet.parse(css).rules, &{&1.selector, &1.declarations})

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
    case Contrast.ratio(foreground, background) do
      {:ok, ratio} -> %{ratio: ratio, error: nil}
      {:error, colour} -> %{ratio: nil, error: "Unsupported or unresolved colour: #{colour}"}
    end
  end
end
