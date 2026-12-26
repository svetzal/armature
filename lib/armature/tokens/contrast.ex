defmodule Armature.Tokens.Contrast do
  @moduledoc false
  # The WCAG contrast ratio between two opaque hex or RGB colours.

  # Returns the ratio, or the first colour that cannot be read.
  @spec ratio(String.t(), String.t()) :: {:ok, float()} | {:error, String.t()}
  def ratio(foreground, background) do
    with {:ok, first} <- luminance(foreground), {:ok, second} <- luminance(background) do
      {:ok, (max(first, second) + 0.05) / (min(first, second) + 0.05)}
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
