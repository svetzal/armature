defmodule Armature.CataloguePageCase do
  @moduledoc false
  # Drives the catalogue page through its own callbacks on a plain socket, with
  # no endpoint, process or file read. The two things the live page reads, a
  # component's usage notes and the token values, are given as data instead.
  # What needs a connected LiveView is in
  # integration_test/catalogue_journeys_test.exs.
  use ExUnit.CaseTemplate

  alias Armature.Catalogue.CatalogueLive
  alias Armature.Catalogue.Page
  alias Armature.Tokens.Values

  defmodule Examples do
    @moduledoc false
    # The baseline examples without `streams/1`: a stream needs state that only
    # a running LiveView has. The data table takes the same rows as a list.
    @behaviour Armature.Catalogue.Examples

    alias Armature.Catalogue.BaselineExamples

    @impl true
    defdelegate examples(id), to: BaselineExamples
    @impl true
    defdelegate init, to: BaselineExamples
    @impl true
    defdelegate handle_event(event, params, state), to: BaselineExamples
  end

  using do
    quote do
      import Armature.CataloguePageCase
      import Armature.Catalogue.ExampleCase, only: [text: 2]
      import Armature.MarkupHelpers, only: [present?: 2]
    end
  end

  @doc """
  The socket of a catalogue opened with the query parameters.

  Options: `:registry`, `:examples`, `:title`, `:path` and `:usage`, the usage
  notes to show for a component.
  """
  def open(params, options \\ []) do
    registry = Keyword.get(options, :registry, Armature.UI.Registry)
    examples = Keyword.get(options, :examples, Examples)
    title = Keyword.get(options, :title, "Armature")

    {:cont, socket} =
      CatalogueLive.on_mount(
        {registry, examples, [], title},
        params,
        %{},
        %Phoenix.LiveView.Socket{}
      )

    visit(socket, params, options)
  end

  @doc "The socket after going to another page of the same catalogue."
  def visit(socket, params, options \\ []) do
    page = Page.resolve(socket.assigns.nodes, params)

    CatalogueLive.show_page(socket, page, Keyword.get(options, :path, "/ui"), %{
      usage: Keyword.get(options, :usage, "Example usage notes."),
      token_values: if(page.tokens?, do: Values.evaluate(Values.defaults()))
    })
  end

  @doc "The socket after an event from the page."
  def event(socket, name, params) do
    {:noreply, socket} = CatalogueLive.handle_event(name, params, socket)
    socket
  end

  @doc "The page the socket shows."
  def document(socket) do
    socket.assigns
    |> CatalogueLive.render()
    |> Phoenix.LiveViewTest.rendered_to_string()
    |> LazyHTML.from_fragment()
  end

  @doc "How many elements match the selector."
  def count(document, selector), do: document |> LazyHTML.query(selector) |> Enum.count()
end
