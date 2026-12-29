defmodule Armature.CatalogueCase do
  @moduledoc false
  # Starts the test catalogue endpoint once per test module. Only integration
  # tests may use it: the build suite starts no endpoint or LiveView process
  # and drives the catalogue with Armature.CataloguePageCase instead.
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
