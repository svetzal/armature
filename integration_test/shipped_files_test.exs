defmodule Armature.Integration.ShippedFilesTest do
  @moduledoc "What the guides and font files shipped beside the library must show."
  use ExUnit.Case, async: true

  alias Armature.Tokens

  @root Path.expand("..", __DIR__)

  test "guide table is generated from the contract" do
    guide = File.read!(Path.join(@root, "guides/tokens.md"))
    [_, generated] = String.split(guide, "<!-- tokens:start -->\n")
    [table, _] = String.split(generated, "<!-- tokens:end -->")
    assert table == Tokens.markdown_table()
  end

  describe "optional Barlow stylesheet" do
    setup do
      {:ok, fonts_css: File.read!(Path.join(@root, "priv/static/armature-fonts.css"))}
    end

    test "declares both weights with swap display", %{fonts_css: css} do
      for weight <- [400, 600] do
        assert css =~ "font-weight: #{weight}"
        assert css =~ "fonts/barlow-#{weight}.woff2"
      end

      assert length(Regex.scan(~r/font-display: swap/, css)) == 2
    end

    test "ships real WOFF2 files for both weights" do
      for weight <- [400, 600] do
        assert File.read!(Path.join(@root, "priv/static/fonts/barlow-#{weight}.woff2"))
               |> binary_part(0, 4) == "wOF2"
      end
    end

    test "ships the font licence" do
      assert File.read!(Path.join(@root, "priv/static/fonts/OFL.txt")) =~
               "SIL OPEN FONT LICENSE Version 1.1"
    end
  end

  test "the theme script ships as a file" do
    assert File.regular?(Path.join(@root, "priv/static/armature-theme.js"))
  end

  test "ships Lucide's licence for the pinned version" do
    licence = File.read!(Path.join(@root, "priv/icons/LICENSE.txt"))
    assert licence =~ "ISC License"
    assert licence =~ "lucide-static npm package, version #{Armature.Icons.lucide_version()}"
  end
end
