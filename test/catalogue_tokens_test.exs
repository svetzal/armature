defmodule Armature.Catalogue.TokensTest do
  use Armature.CataloguePageCase, async: true

  alias Armature.Catalogue.TokenPage
  alias Armature.Tokens
  alias Armature.Tokens.Values

  # One rendering of the page serves every test: it holds hundreds of rows.
  setup_all do
    values = Values.evaluate(Values.defaults())
    doc = render_page(values)

    %{
      values: values,
      doc: doc,
      reference: rows(doc, "#catalogue-token-reference"),
      contrast: rows(doc, "#catalogue-token-contrast")
    }
  end

  describe "with consumer overrides" do
    setup do
      css = """
      :root, [data-armature-theme="light"] {
        --armature-ink: #ffffff;
        --armature-paper: #ffffff;
      }
      @media (prefers-color-scheme: dark) {
        :root { --armature-ink: #e1eadf; --armature-paper: #20382f; }
      }
      """

      contrast =
        (Values.defaults() <> "\n" <> css)
        |> Values.evaluate()
        |> render_page()
        |> rows("#catalogue-token-contrast")

      %{cells: contrast["catalogue-token-contrast-table-armature-ink-on-armature-paper"]}
    end

    test "a failing light override reports its ratio", %{cells: cells} do
      assert contrast_cell(cells, :light) =~ "1.00:1"
    end

    test "a failing light override fails the light context", %{cells: cells} do
      assert contrast_cell(cells, :light) =~ "Fail"
    end

    test "a failing light override fails the explicit light context", %{cells: cells} do
      assert contrast_cell(cells, :explicit_light) =~ "Fail"
    end

    test "a light override leaves the dark context passing", %{cells: cells} do
      assert contrast_cell(cells, :dark) =~ "Pass"
    end
  end

  describe "in the catalogue" do
    setup do
      socket = open(%{"section" => "tokens"})
      %{socket: socket, page: document(socket)}
    end

    test "tokens link is first in the section nav", %{page: page} do
      assert present?(page, "nav > a:first-child#catalogue-tokens")
    end

    test "tokens link is marked current", %{page: page} do
      assert present?(page, "#catalogue-tokens[aria-current='page']")
    end

    test "tokens page is headed Tokens", %{page: page} do
      assert text(page, "#armature-catalogue-heading-tokens") == "Tokens"
    end

    test "tokens page shows the token contract", %{page: page} do
      assert present?(page, "#catalogue-token-contract")
    end

    test "theme control applies to the token page", %{socket: socket} do
      dark = socket |> event("catalogue:theme", %{"theme" => "dark"}) |> document()

      assert present?(dark, "#armature-catalogue[data-armature-theme='dark']")
    end

    test "returning from a component restores the token page", %{socket: socket} do
      returned =
        socket |> visit(%{"node" => "button"}) |> visit(%{"section" => "tokens"}) |> document()

      assert present?(returned, "#catalogue-token-contract")
    end
  end

  describe "tables" do
    test "reference table has one row per token", %{doc: doc} do
      assert count(doc, "#catalogue-token-reference tbody tr") == length(Tokens.all())
    end

    test "reference table names every token", %{reference: reference} do
      for token <- Tokens.all() do
        assert Enum.at(reference_cells(reference, token), 0) == token.name
      end
    end

    test "reference table states every token role", %{reference: reference} do
      for token <- Tokens.all() do
        assert Enum.at(reference_cells(reference, token), 2) == squish(token.role)
      end
    end

    # Token, Group and Role precede the context columns.
    test "reference table gives every token value per context", ctx do
      for token <- Tokens.all() do
        expected =
          for {context, _label} <- Values.contexts(),
              do: squish(ctx.values[context].values[token.name])

        assert ctx.reference |> reference_cells(token) |> Enum.drop(3) == expected
      end
    end

    test "contrast panel holds a single table", %{doc: doc} do
      assert count(doc, "#catalogue-token-contrast table") == 1
    end

    test "contrast table has one row per pair", %{doc: doc, values: values} do
      assert count(doc, "#catalogue-token-contrast tbody tr") == length(values.light.pairs)
    end

    test "contrast table reports the minimum ratio per pair", ctx do
      for pair <- ctx.values.light.pairs do
        assert Enum.at(pair_cells(ctx.contrast, pair), 1) == "#{pair.minimum}:1"
      end
    end

    test "contrast table reports the measured ratio per theme", ctx do
      for {context, _label} <- Values.contexts(), pair <- ctx.values[context].pairs do
        expected = :erlang.float_to_binary(pair.ratio, decimals: 2) <> ":1"

        assert ctx.contrast
               |> pair_cells(pair)
               |> contrast_cell(context)
               |> String.starts_with?(expected)
      end
    end

    test "contrast table reports the verdict per theme", ctx do
      for {context, _label} <- Values.contexts(), pair <- ctx.values[context].pairs do
        assert ctx.contrast
               |> pair_cells(pair)
               |> contrast_cell(context)
               |> String.ends_with?(if(pair.pass?, do: "Pass", else: "Fail"))
      end
    end
  end

  # Each themed panel must show its tokens at work, not only label a group:
  # removing a demonstration fails here.
  describe "demonstrations" do
    test "renders the token statement", %{doc: doc} do
      assert text(doc, "#catalogue-token-statement") ==
               "Tokens give every component a shared language."
    end

    test "renders a heading for every themed panel", %{doc: doc} do
      for {id, heading} <- [
            {"surfaces", "Surfaces and text"},
            {"accents", "Accents, focus and selection"},
            {"status", "Status tones"},
            {"rail", "Rail"},
            {"typography", "Typography"},
            {"space", "Space and rhythm"},
            {"shape", "Shape"},
            {"density", "Density and targets"},
            {"motion", "Motion"},
            {"contrast", "Contrast"}
          ] do
        assert text(doc, "#catalogue-token-#{id}.armature-panel h2") =~ heading
      end
    end

    test "surfaces panel paints every surface token", %{doc: doc} do
      for surface <- ~w(paper canvas stripe hover selected) do
        assert present?(
                 doc,
                 "#catalogue-token-surfaces .armature-token-surface[style*='var(--armature-#{surface})']"
               )
      end

      assert present?(doc, "#catalogue-token-surfaces [role=img][aria-label]")
    end

    test "accents panel applies accent tokens to live controls", %{doc: doc} do
      assert present?(doc, "#catalogue-token-accents #catalogue-focus-sample")
      assert present?(doc, "#catalogue-token-accents .armature-notice")
      assert present?(doc, "#catalogue-token-accents .armature-select-wrap select")
      assert present?(doc, "#catalogue-token-selection tr[aria-selected=true]")
      assert present?(doc, "#catalogue-token-select.armature-select")
    end

    test "status panel shows every tone as status text or notice", %{doc: doc} do
      for tone <- ~w(success warning error) do
        assert present?(doc, "#catalogue-token-status .armature-status.armature-tone-#{tone}")
        assert present?(doc, "#catalogue-token-status .armature-notice.armature-tone-#{tone}")
      end
    end

    test "rail panel shows the rail at every width", %{doc: doc} do
      for width <- ~w(wide narrow) do
        assert present?(
                 doc,
                 "#catalogue-token-rail .armature-token-rail-#{width} [aria-current=page]"
               )
      end

      assert present?(doc, "#catalogue-token-rail .armature-grouped-nav")
    end

    test "typography panel sets every text size at every weight", %{doc: doc} do
      text_tokens = Enum.filter(Tokens.all(), &String.starts_with?(&1.name, "--armature-text-"))

      for token <- text_tokens, weight <- ~w(normal emphasis) do
        assert present?(
                 doc,
                 "#catalogue-token-typography [style*='font-size: var(#{token.name})'][style*='--armature-weight-#{weight}']"
               )
      end

      assert present?(doc, "#catalogue-token-typography #catalogue-tabular-sample")
    end

    test "space panel measures every space step", %{doc: doc} do
      for token <- Tokens.all(), token.name =~ ~r/--armature-space-(zero|half|\d+)$/ do
        assert present?(
                 doc,
                 "#catalogue-token-space .armature-token-space[style*='var(#{token.name})']"
               )
      end

      assert present?(doc, "#catalogue-token-space .armature-stack .armature-cluster")
      assert count(doc, "#catalogue-token-wrap .armature-token-surface") == 3
    end

    test "shape panel shows a sample for every shape state", %{doc: doc} do
      assert present?(doc, "#catalogue-token-shape #catalogue-token-pressed")
      assert present?(doc, "#catalogue-token-shape #catalogue-token-hover")
      assert present?(doc, "#catalogue-token-shape .armature-sr-only#catalogue-token-hidden")
    end

    test "density panel shows controls at every density", %{doc: doc} do
      for density <- ~w(default compact) do
        assert present?(doc, "#catalogue-density-#{density} th button")
      end

      assert present?(doc, "#catalogue-token-density .armature-search input[type=search]")
      assert present?(doc, "#catalogue-token-search-search[type=search]")
      assert present?(doc, "#catalogue-token-density #catalogue-token-inspector .armature-facts")
    end

    test "motion panel animates at every speed", %{doc: doc} do
      for speed <- ~w(fast base) do
        assert present?(doc, "#catalogue-motion-demo .armature-token-motion-#{speed}")
      end
    end
  end

  defp render_page(values),
    do: Armature.MarkupHelpers.document(&TokenPage.page/1, values: values, theme: "auto")

  # Each table row's cells as text, by the row's id.
  defp rows(doc, panel) do
    for row <- LazyHTML.query(doc, panel <> " tbody tr"), into: %{} do
      [id] = LazyHTML.attribute(row, "id")
      {id, for(cell <- LazyHTML.query(row, "td"), do: cell |> LazyHTML.text() |> squish())}
    end
  end

  defp reference_cells(reference, token) do
    Map.fetch!(
      reference,
      "catalogue-token-reference-table-" <> String.trim_leading(token.name, "--")
    )
  end

  defp pair_cells(contrast, pair) do
    Map.fetch!(
      contrast,
      "catalogue-token-contrast-table-" <>
        String.trim_leading(pair.foreground, "--") <>
        "-on-" <> String.trim_leading(pair.background, "--")
    )
  end

  # Pair and Minimum precede the context columns.
  defp contrast_cell(cells, context) do
    index = Values.contexts() |> Keyword.keys() |> Enum.find_index(&(&1 == context))
    Enum.at(cells, index + 2)
  end

  defp squish(text), do: text |> String.split() |> Enum.join(" ")
end
