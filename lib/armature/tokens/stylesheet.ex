defmodule Armature.Tokens.Stylesheet do
  @moduledoc false
  # Parses stylesheet text into the custom properties each style rule declares
  # and the scopes that enclose it. It decides what a block means, not whether
  # the block applies: `Armature.Tokens.Cascade` does that.

  # What a block's prelude means, decided once when the block opens: a named
  # cascade layer, a media query the evaluator classifies, an at-rule it cannot
  # evaluate (kept verbatim for error messages), or a style rule's selector.
  @type scope ::
          {:layer, String.t()}
          | {:media, :dark | :light | :always | :excluded}
          | {:unsupported, String.t()}
          | {:style, String.t()}

  @type rule :: %{
          selector: String.t(),
          declarations: [{String.t(), String.t()}],
          context: [scope()]
        }
  @type t :: %{rules: [rule()], layers: [String.t()]}

  @doc """
  Parses stylesheet text into its rules, in source order, and its cascade layer
  names, in order of first occurrence. Raises `ArgumentError` when braces are
  unbalanced.
  """
  @spec parse(String.t()) :: t()
  def parse(css) do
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
end
