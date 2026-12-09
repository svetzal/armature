defmodule Armature.Catalogue.Examples do
  @moduledoc """
  Supplies demonstrations independently of a component registry.

  Each example has a `:title`, `:description` and `:render` function component
  capture. The component receives `@state`, shared across this catalogue's
  examples. Optional `init/0` and `handle_event/3` callbacks own that ephemeral
  state; refreshing the page resets it. Event names beginning `catalogue:` are
  reserved. Examples are demonstrations, not additions to the component library.

  An example that needs a LiveView stream names it in the optional
  `streams/1` callback: a keyword list of stream names and the items each
  holds for that state. The catalogue streams them through its own socket
  after `init/0` and after each event, again with `reset: true` whenever a
  stream's items change, and the component receives them as `@streams`.
  """
  @type example :: %{
          title: String.t(),
          description: String.t(),
          render: (map() -> Phoenix.LiveView.Rendered.t())
        }
  @callback examples(atom()) :: [example()]
  @callback init() :: map()
  @callback handle_event(String.t(), map(), map()) :: map()
  @callback streams(map()) :: keyword(list())
  @optional_callbacks init: 0, handle_event: 3, streams: 1
end
