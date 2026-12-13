defmodule Armature.Compositions do
  @moduledoc """
  Reads the worked examples from the design skill and renders them.

  `test/design_skill_test.exs` checks that each one compiles, and
  `test/browser/compositions.spec.js` opens them in a browser.
  """

  @source Path.expand(
            "../../usage-rules/skills/armature-design/references/compositions.md",
            __DIR__
          )

  @doc "Each example's heading and HEEx source, in document order."
  def examples do
    for section <- Regex.split(~r/^## /m, File.read!(@source)),
        [_, heex] <- [Regex.run(~r/```heex\n(.*?)```/s, section)] do
      {section |> String.split("\n", parts: 2) |> hd(), heex}
    end
  end

  @doc "The application layouts the examples use."
  def css do
    [_, css] = Regex.run(~r/```css\n(.*?)```/s, File.read!(@source))
    css
  end

  @doc "Compiles one example as a component and returns its HTML and any warnings."
  def render(title) do
    {^title, heex} = List.keyfind(examples(), title, 0)

    source = """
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

    {[{module, _binary}], diagnostics} =
      Code.with_diagnostics(fn -> Code.compile_string(source, title) end)

    html =
      assigns(title) |> module.page() |> Phoenix.HTML.Safe.to_iodata() |> IO.iodata_to_binary()

    # The next example reuses the name.
    :code.delete(module)
    :code.purge(module)
    {html, diagnostics}
  end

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
