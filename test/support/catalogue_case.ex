defmodule Armature.CatalogueCase do
  @moduledoc false
  # Starts the test catalogue endpoint once per test module.
  use ExUnit.CaseTemplate

  using do
    quote do
      import Phoenix.ConnTest
      import Phoenix.LiveViewTest
      @endpoint Armature.CatalogueTest.Endpoint
    end
  end

  setup_all do
    Application.put_env(:armature, Armature.CatalogueTest.Endpoint,
      secret_key_base: String.duplicate("a", 64),
      live_view: [signing_salt: "catalogue"],
      server: false,
      pubsub_server: Armature.CatalogueTest.PubSub
    )

    start_supervised!({Phoenix.PubSub, name: Armature.CatalogueTest.PubSub})
    start_supervised!(Armature.CatalogueTest.Endpoint)
    :ok
  end
end
