defmodule Armature.Integration.CatalogueFilesTest do
  @moduledoc """
  What the catalogue must show when it serves real font files and reads a
  configured consumer stylesheet from disk.
  """
  use Armature.CatalogueCase

  describe "fonts for previews" do
    test "serves the font stylesheet below the catalogue's path" do
      css = get(build_conn(), "/ui/armature-fonts/armature-fonts.css")
      assert response(css, 200) =~ "fonts/barlow-600.woff2"
      assert Plug.Conn.get_resp_header(css, "content-type") == ["text/css"]
    end

    for weight <- [400, 600] do
      test "serves the Barlow #{weight} face below the catalogue's path" do
        font = get(build_conn(), "/ui/armature-fonts/fonts/barlow-#{unquote(weight)}.woff2")

        assert response(font, 200) ==
                 File.read!("priv/static/fonts/barlow-#{unquote(weight)}.woff2")

        assert Plug.Conn.get_resp_header(font, "content-type") == ["font/woff2"]
      end
    end

    test "serves nothing else" do
      for path <- ~w(armature.css fonts/OFL.txt ../mix.exs) do
        assert response(get(build_conn(), "/ui/armature-fonts/" <> path), 404) == "Not found"
      end
    end
  end

  test "configured consumer stylesheet changes server contrast results" do
    {:ok, view, _html} = live(build_conn(), "/overrides?section=tokens")
    ink_on_paper = "#catalogue-token-contrast-table-armature-ink-on-armature-paper"

    assert has_element?(
             view,
             "#{ink_on_paper} td:nth-child(#{contrast_column(:light)})",
             "1.00:1"
           )

    assert has_element?(view, "#{ink_on_paper} td:nth-child(#{contrast_column(:light)})", "Fail")

    assert has_element?(
             view,
             "#{ink_on_paper} td:nth-child(#{contrast_column(:explicit_light)})",
             "Fail"
           )

    assert has_element?(view, "#{ink_on_paper} td:nth-child(#{contrast_column(:dark)})", "Pass")
  end

  defp contrast_column(context) do
    index =
      Armature.Tokens.Values.contexts() |> Keyword.keys() |> Enum.find_index(&(&1 == context))

    index + 3
  end
end
