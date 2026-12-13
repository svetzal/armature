defmodule Armature.Catalogue.ExampleCase do
  @moduledoc false
  # Drives the baseline examples through their public contract: start from
  # `init/0`, apply events, then read the state or the rendered example.
  use ExUnit.CaseTemplate

  alias Armature.Catalogue.BaselineExamples

  using do
    quote do
      import Armature.Catalogue.ExampleCase
    end
  end

  setup do
    %{state: BaselineExamples.init()}
  end

  def event(state, name, params \\ %{}), do: BaselineExamples.handle_event(name, params, state)

  def example(id, state) do
    [%{render: render}] = BaselineExamples.examples(id)

    %{state: state, streams: %{}, __changed__: nil}
    |> render.()
    |> Phoenix.LiveViewTest.rendered_to_string()
    |> LazyHTML.from_fragment()
  end

  def text(document, selector) do
    document |> LazyHTML.query(selector) |> LazyHTML.text() |> String.split() |> Enum.join(" ")
  end
end
