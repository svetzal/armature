defmodule Armature.Compositions do
  @moduledoc """
  Reads the worked examples from the design skill and renders them.

  Each function that reads the skill has a form that takes the Markdown text
  instead. `test/design_skill_test.exs` proves how those read inline text.
  `render/1` and `render/2` compile, so only the integration suite and the
  browser server call them: `integration_test/design_skill_files_test.exs`
  checks that each real example compiles, and `test/browser/compositions.spec.js` opens them in a browser.
  """

  @source Path.expand(
            "../../usage-rules/skills/armature-design/references/compositions.md",
            __DIR__
          )

  @doc "Each example in the design skill, as `examples/1` reads it."
  def examples, do: examples(source())

  @doc "Each example's heading and HEEx source in the Markdown, in document order."
  def examples(markdown) do
    for section <- Regex.split(~r/^## /m, markdown),
        [_, heex] <- [Regex.run(~r/```heex\n(.*?)```/s, section)] do
      {section |> String.split("\n", parts: 2) |> hd(), heex}
    end
  end

  @doc "The application layouts the design skill's examples use."
  def css, do: css(source())

  @doc "The first CSS block in the Markdown: the application layouts its examples use."
  def css(markdown) do
    [_, css] = Regex.run(~r/```css\n(.*?)```/s, markdown)
    css
  end

  @doc "Compiles one design skill example as a component; see `render/2`."
  def render(title), do: render(source(), title)

  @doc "The source of a module whose `page/1` is one example in the Markdown."
  def page_source(markdown, title) do
    {^title, heex} = List.keyfind(examples(markdown), title, 0)

    """
    defmodule Armature.Compositions.Page do
      use Phoenix.Component
      import Phoenix.Component, except: [link: 1]
      use Armature.Components

      def page(assigns) do
        ~H\"\"\"
    #{heex}
    \"\"\"
      end
    end
    """
  end

  @doc "Compiles one example in the Markdown as a component and returns its HTML and any warnings."
  def render(markdown, title) do
    source = page_source(markdown, title)

    {[{module, _binary}], diagnostics} =
      Code.with_diagnostics(fn -> Code.compile_string(source, title) end)

    html =
      assigns(title) |> module.page() |> Phoenix.HTML.Safe.to_iodata() |> IO.iodata_to_binary()

    # The next example reuses the name.
    :code.delete(module)
    :code.purge(module)
    {html, diagnostics}
  end

  defp source, do: File.read!(@source)

  @current %{"Work queue" => "Requests", "Settings rows" => "Settings"}

  defp assigns(title) do
    current = Map.get(@current, title, "Equipment")

    %{
      __changed__: nil,
      shell: %{
        id: "library",
        title: "Library",
        context: "Equipment library",
        items:
          for label <- ~w(Requests Equipment People Settings) do
            %{label: label, patch: "/" <> String.downcase(label), current: label == current}
          end
      },
      requests: [
        request(1, "Morgan Ellis", "Tripod", "Asked for a second tripod", "Lent", "Dec 9"),
        request(
          2,
          "Rowan Lee",
          "Microphone kit",
          "Reported a missing cable",
          "Replaced",
          "Dec 8"
        ),
        request(3, "Pat Morrison", "Camera 2", "Wanted the weekend", "Declined", "Dec 4"),
        request(4, "Sam Okafor", "Light panel", "Asked how to mount it", "Answered", "Dec 2"),
        request(5, "Jamie Patel", "Projector 1", "Needed it a day early", "Lent", "Nov 30")
      ],
      equipment: [
        item(1, "Camera 2", "A1", nil, "", 31),
        item(2, "Field recorder", "A4", "Alex Chen", "Dec 12", 18),
        item(3, "Light panel", "C1", nil, "", 7),
        item(4, "Microphone kit", "A3", "Rowan Lee", "Dec 16", 42),
        item(5, "Projector 4", "B2", "Dana Kowalski", "Dec 10", 26, true),
        item(6, "Tripod", "C2", "Morgan Ellis", "Dec 18", 12)
      ]
    }
  end

  defp request(id, from, item, summary, outcome, closed),
    do: %{id: id, from: from, item: item, summary: summary, outcome: outcome, closed: closed}

  defp item(id, name, shelf, borrower, due, loans, late \\ false),
    do: %{id: id, name: name, shelf: shelf, with: borrower, due: due, loans: loans, late: late}
end
