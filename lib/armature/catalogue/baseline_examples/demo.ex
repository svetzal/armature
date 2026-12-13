defmodule Armature.Catalogue.BaselineExamples.Demo do
  @moduledoc false
  # What `BaselineExamples` asks of a demonstration module.
  #
  # `examples/0` maps the registry ids a module demonstrates to their render
  # functions; a scenario that only holds state for others maps none. The rest
  # are for a module that owns state. Its keys join one flat map that every
  # demonstration can read, and only it receives the events it names.

  @type example :: %{
          required(:render) => (map() -> Phoenix.LiveView.Rendered.t()),
          optional(:description) => String.t()
        }

  @callback examples() :: %{atom() => example()}
  @callback init() :: map()
  @callback events() :: [String.t()]
  @callback handle_event(event :: String.t(), params :: map(), state :: map()) :: map()
  @callback streams(state :: map()) :: keyword(list())
  @optional_callbacks init: 0, events: 0, handle_event: 3, streams: 1
end
