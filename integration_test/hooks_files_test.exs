defmodule Armature.Integration.HooksFilesTest do
  # The shipped hook files in priv/static are the one roster of LiveView
  # hooks. The preview derives its roster from them; these tests hold the
  # browser host and the component markup to the same set.
  use ExUnit.Case, async: true

  alias Armature.HookRoster

  @root Path.expand("..", __DIR__)

  setup_all do
    shipped =
      Path.join(@root, "priv/static/armature-*.js")
      |> Path.wildcard()
      |> Enum.map(&File.read!/1)
      |> HookRoster.shipped()

    %{shipped: shipped, connect: File.read!(Path.join(@root, "test/browser/connect.js"))}
  end

  test "the browser host imports every shipped hook", %{shipped: shipped, connect: connect} do
    assert HookRoster.imported(connect) == shipped
  end

  test "the browser host registers every shipped hook", %{shipped: shipped, connect: connect} do
    assert HookRoster.registered(connect) == shipped
  end

  test "every hook the components name ships", %{shipped: shipped} do
    named =
      Path.join(@root, "lib/armature/components/**/*.ex")
      |> Path.wildcard()
      |> Enum.map(&File.read!/1)
      |> HookRoster.named()

    assert MapSet.size(named) > 0
    assert MapSet.subset?(named, shipped)
  end
end
