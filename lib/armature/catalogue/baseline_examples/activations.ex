defmodule Armature.Catalogue.BaselineExamples.Activations do
  @moduledoc false
  # The shared count of activations, which demonstrations at several levels show.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  @impl true
  def examples, do: %{}

  @impl true
  def init, do: %{count: 0}

  @impl true
  def events, do: ~w(example:action)

  @impl true
  def handle_event("example:action", _params, state), do: %{state | count: state.count + 1}

  def handle_event(_event, _params, state), do: state
end
