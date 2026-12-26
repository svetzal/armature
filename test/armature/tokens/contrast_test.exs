defmodule Armature.Tokens.ContrastTest do
  use ExUnit.Case, async: true

  alias Armature.Tokens.Contrast

  for {foreground, background, expected} <- [
        {"#000000", "#ffffff", 21.0},
        {"#ffffff", "#000000", 21.0},
        {"#777777", "#777777", 1.0},
        {"#777777", "#ffffff", 4.478}
      ] do
    test "#{foreground} on #{background} has the WCAG ratio #{expected}" do
      assert {:ok, ratio} = Contrast.ratio(unquote(foreground), unquote(background))
      assert_in_delta ratio, unquote(expected), 0.001
    end
  end

  for {spelling, colour, hex} <- [
        {"three-digit hex", "#1a9", "#11aa99"},
        {"upper-case hex", "#11AA99", "#11aa99"},
        {"space-separated RGB", "rgb(17 170 153)", "#11aa99"},
        {"percentage RGB", "rgb(20%, 40%, 60%)", "#336699"}
      ] do
    test "#{spelling} reads as its six-digit hex colour" do
      assert {:ok, ratio} = Contrast.ratio(unquote(colour), unquote(hex))
      assert_in_delta ratio, 1.0, 1.0e-9
    end
  end

  for colour <- ["oklch(0 0 0)", "", "#12345g", "#1234", "rgb(0 0)", "rgb(256 0 0)", "Canvas"] do
    test "an unsupported foreground #{inspect(colour)} is returned as the error" do
      assert Contrast.ratio(unquote(colour), "#ffffff") == {:error, unquote(colour)}
    end
  end

  test "an unsupported background is returned as the error" do
    assert Contrast.ratio("#ffffff", "Canvas") == {:error, "Canvas"}
  end
end
