# Writes the token contract as W3C design token files, for OpenPencil to
# import into a design library. The stylesheet stays the source of truth.
# Importing updates variables by name and deletes nothing.
#
#   mix run --no-start scripts/design-tokens.exs [STYLESHEET...] > tokens.json
#
# The output is the argument object of OpenPencil's import_design_tokens tool.
# With an application's stylesheets, which follow Armature's defaults as in its
# pages, it carries that application's values. See guides/design-library.md.
defmodule DesignTokens do
  @moduledoc false
  alias Armature.Tokens
  alias Armature.Tokens.Values

  @prefix "--armature-"
  @extension "dev.openpencil"
  @rem 16

  # Values a design file cannot hold or has no use for.
  @skipped ~w(shell-height hidden-size hidden-inset iterations-reduced line-height
              chevron-stop table-cell-padding table-cell-padding-compact)

  # The stylesheet's (pointer: coarse), (max-width: 40rem) overrides.
  @coarse %{"control-height" => "44px", "target-size" => "44px"}
  @reduced %{"duration-fast" => "0s", "duration-base" => "0s"}

  # The design tool needs one installed family, not a CSS font stack.
  @mono "Roboto Mono"

  @colour_scopes %{
    "shadow" => ["EFFECT_COLOR", "ALL_FILLS"],
    "line" => ["STROKE", "ALL_FILLS"],
    "control-border" => ["STROKE", "ALL_FILLS"],
    "input-border" => ["STROKE"],
    "focus" => ["STROKE"]
  }

  def arguments(stylesheets) do
    values = Values.read(stylesheets)
    light = values.explicit_light.values
    dark = values.explicit_dark.values

    files = [
      file("Colour/Light", mode("Colour", "Light", true, "data-armature-theme"), colours(light)),
      file("Colour/Dark", mode("Colour", "Dark", false, "data-armature-theme"), colours(dark)),
      file("Size/Fine pointer", mode("Size", "Fine pointer", true), sizes(light, %{})),
      file(
        "Size/Coarse pointer",
        mode("Size", "Coarse pointer", false)
        |> Map.put(:condition, "@media (pointer: coarse), (max-width: 40rem)"),
        sizes(light, @coarse)
      ),
      file("Type/Default", mode("Type", "Default", true), type(light)),
      file("Motion/Full motion", mode("Motion", "Full motion", true), motion(light, %{})),
      file(
        "Motion/Reduced motion",
        mode("Motion", "Reduced motion", false)
        |> Map.put(:condition, "@media (prefers-reduced-motion: reduce)"),
        motion(light, @reduced)
      ),
      %{path: "styles.tokens.json", text: Jason.encode!(styles(), pretty: true)}
    ]

    %{files: files}
  end

  defp file(path, mode, tokens) do
    content = ordered(tokens.values ++ [{"$extensions", %{@extension => mode}}])
    %{path: path <> ".tokens.json", text: Jason.encode!(content, pretty: true)}
  end

  defp mode(collection, mode, default, attribute \\ nil) do
    extension = %{collection: collection, mode: mode, default: default}
    if attribute, do: Map.put(extension, :modeAttribute, attribute), else: extension
  end

  defp colours(values) do
    contract =
      for token <- tokens([:colour]) do
        name = short(token)
        scopes = Map.get(@colour_scopes, name, ["ALL_FILLS", "STROKE"])
        {name, token(token, "color", colour(values[token.name]), %{scopes: scopes})}
      end

    ordered(contract ++ [{"derived", ordered([{"hover-tint", hover_tint(values)}])}])
  end

  # The stylesheet mixes ink into a surface by hover-mix. A translucent ink
  # layer over the same surface gives the same colour.
  defp hover_tint(values) do
    {share, "%"} = measure(values["--armature-hover-mix"])

    %{
      "$type" => "color",
      "$value" => translucent(values["--armature-ink"], share),
      "$description" => "Laid over a surface on hover: ink at hover-mix.",
      "$extensions" => %{@extension => %{scopes: ["ALL_FILLS"]}}
    }
  end

  defp sizes(values, overrides) do
    contract =
      for token <- tokens([:space, :control, :shape]) do
        name = short(token)
        value = Map.get(overrides, name, values[token.name])
        {name, size(token, name, value)}
      end

    ordered(contract ++ [{"derived", derived(Map.merge(pixels(values), pixels(overrides)))}])
  end

  defp size(token, name, value) do
    {number, unit} = measure(value)

    cond do
      unit in ["px", "rem"] ->
        token(token, "dimension", px(number, unit), %{unit: unit, scopes: size_scopes(name)})

      unit == "%" ->
        token(token, "number", number, %{unit: "%"})

      unit == "deg" ->
        token(token, "number", number, %{unit: "deg"})

      true ->
        token(token, "number", number, %{unit: "none", scopes: ["OPACITY"]})
    end
  end

  # Sizes the stylesheet computes from tokens, which the components bind.
  defp derived(size) do
    ordered([
      {"control-compact",
       computed(
         max(size["control-height-compact"], size["target-size"]),
         "Compact controls: max(control-height-compact, target-size).",
         "max(var(--armature-control-height-compact), var(--armature-target-size))"
       )},
      {"dialog-width",
       computed(
         size["search-width"] * 2,
         "Dialog and sheet width: search-width × 2.",
         "calc(var(--armature-search-width) * 2)"
       )},
      {"toast-width",
       computed(
         size["search-width"] * 1.5,
         "Toast width: search-width × 1.5.",
         "calc(var(--armature-search-width) * 1.5)"
       )},
      {"switch-width",
       computed(
         size["space-4"] * 2,
         "Switch track width: space-4 × 2.",
         "calc(var(--armature-space-4) * 2)"
       )},
      {"focus-outset",
       computed(
         size["focus-offset"] + size["focus-width"],
         "How far the focus ring reaches: focus-offset + focus-width.",
         "calc(var(--armature-focus-offset) + var(--armature-focus-width))"
       )},
      {"table-cell-block",
       computed(size["table-cell-padding"], "Block inset in table-cell-padding.")},
      {"table-cell-inline",
       computed(size["table-cell-padding inline"], "Inline inset in table-cell-padding.")},
      {"table-cell-block-compact",
       computed(size["table-cell-padding-compact"], "Block inset in table-cell-padding-compact.")}
    ])
  end

  # Every length in pixels by short name. A pair, such as a cell's padding,
  # also gives its second length as "<name> inline".
  defp pixels(values) do
    for {name, value} <- values,
        {length, suffix} <- Enum.zip(String.split(value), ["", " inline"]),
        {number, unit} when unit in ["px", "rem"] <- [Float.parse(length)],
        into: %{} do
      {String.replace_prefix(name, @prefix, "") <> suffix, px(number, unit).value}
    end
  end

  defp computed(px, description, css \\ nil) do
    fields = if css, do: %{codeSyntax: %{WEB: css}}, else: %{}

    %{
      "$type" => "dimension",
      "$value" => px(px, "px"),
      "$description" => description,
      "$extensions" => %{@extension => fields}
    }
  end

  defp size_scopes(name) do
    cond do
      name =~ ~r/^space-/ -> ["GAP"]
      name =~ ~r/^radius-/ -> ["CORNER_RADIUS"]
      name in ~w(border-width focus-width cue-width) -> ["STROKE_FLOAT", "WIDTH_HEIGHT"]
      true -> ["WIDTH_HEIGHT"]
    end
  end

  defp type(values) do
    ordered(
      for token <- tokens([:typography]) do
        name = short(token)
        {name, type(token, name, values[token.name])}
      end
    )
  end

  defp type(token, "font-sans", value) do
    [family | _stack] = String.split(value, ",")
    token(token, "fontFamily", String.trim(family, "\""), %{scopes: ["FONT_FAMILY"]})
  end

  defp type(token, "font-mono", _value) do
    token
    |> Map.update!(
      :role,
      &(&1 <> " Code uses the system's monospace; the design file uses #{@mono}.")
    )
    |> token("fontFamily", @mono, %{scopes: ["FONT_FAMILY"]})
  end

  defp type(token, "weight-" <> _, value),
    do: token(token, "fontWeight", elem(measure(value), 0), %{scopes: ["FONT_STYLE"]})

  defp type(token, name, value) do
    {number, unit} = measure(value)
    scope = if name =~ "tracking", do: "LETTER_SPACING", else: "FONT_SIZE"
    token(token, "dimension", px(number, unit), %{unit: unit, scopes: [scope]})
  end

  defp motion(values, overrides) do
    ordered(
      for token <- tokens([:motion]) do
        name = short(token)
        {name, motion(token, name, Map.get(overrides, name, values[token.name]))}
      end
    )
  end

  defp motion(token, "easing", "ease-out"),
    do: token(token, "cubicBezier", [0, 0, 0.58, 1], %{})

  defp motion(token, _name, value) do
    {number, unit} = measure(value)
    token(token, "duration", %{value: number, unit: unit}, %{})
  end

  # Text styles pair the size and weight roles the components use.
  defp styles do
    ordered([
      {"Page heading", text("text-page-heading", "weight-emphasis")},
      {"Brand", text("text-brand", "weight-brand", "{tracking-brand}")},
      {"Heading", text("text-heading", "weight-emphasis")},
      {"Body", text("text-base", "weight-normal")},
      {"Body strong", text("text-base", "weight-emphasis")},
      {"Control", text("text-control", "weight-normal")},
      {"Control strong", text("text-control", "weight-emphasis")},
      {"Small", text("text-small", "weight-normal")},
      {"Small strong", text("text-small", "weight-emphasis")},
      {"Micro", text("text-micro", "weight-normal")},
      {"Micro strong", text("text-micro", "weight-emphasis")},
      {"Eyebrow", text("text-eyebrow", "weight-emphasis", "{tracking-eyebrow}")},
      {"Raised",
       %{
         "$type" => "shadow",
         "$description" => "Menus, popups, toasts and dialogs.",
         "$value" => %{
           color: "{shadow}",
           offsetX: px(0, "px"),
           offsetY: "{space-1}",
           blur: "{space-3}",
           spread: px(0, "px")
         }
       }}
    ])
  end

  defp text(size, weight, tracking \\ nil) do
    %{
      "$type" => "typography",
      "$value" => %{
        fontFamily: "{font-sans}",
        fontSize: "{#{size}}",
        fontWeight: "{#{weight}}",
        lineHeight: 1.5,
        letterSpacing: tracking || px(0, "px")
      }
    }
  end

  defp ordered(pairs), do: Jason.OrderedObject.new(pairs)

  defp token(token, type, value, fields) do
    fields = Map.put(fields, :codeSyntax, %{WEB: "var(#{token.name})"})

    %{
      "$type" => type,
      "$value" => value,
      "$description" => token.role,
      "$extensions" => %{@extension => fields}
    }
  end

  defp tokens(groups) do
    Enum.filter(Tokens.all(), &(&1.group in groups and short(&1) not in @skipped))
  end

  defp short(%{name: @prefix <> name}), do: name

  defp px(number, "rem"), do: px(number * @rem, "px")
  defp px(number, _unit), do: %{value: whole(number), unit: "px"}

  defp whole(number), do: if(trunc(number) == number, do: trunc(number), else: number)

  defp measure(value) do
    {number, unit} = Float.parse(value)
    {whole(number), if(unit == "", do: "none", else: unit)}
  end

  # The shadow is a token colour at a share of its strength.
  defp colour("color-mix(in srgb, " <> rest) do
    [_, hex, share] = Regex.run(~r/^(#[0-9a-f]{6}) (\d+)%, transparent\)$/, rest)
    translucent(hex, String.to_integer(share))
  end

  defp colour(hex), do: hex

  defp translucent(hex, share) do
    alpha = round(share * 255 / 100)
    hex <> String.downcase(String.pad_leading(Integer.to_string(alpha, 16), 2, "0"))
  end
end

IO.puts(Jason.encode!(DesignTokens.arguments(System.argv()), pretty: true))
