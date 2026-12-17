defmodule Armature.HooksTest do
  # The shipped hook files in priv/static are the one roster of LiveView
  # hooks. These tests prove how each roster is read, on inline text;
  # integration_test/hooks_files_test.exs holds the real browser host,
  # component markup and hook files to the same set.
  use ExUnit.Case, async: true

  alias Armature.HookRoster

  @connect """
  import { Socket } from '/assets/phoenix.js';
  import ArmatureExampleOne from '/assets/armature-example-one.js';
  import ArmatureExampleTwo from '/assets/armature-example-two.js';
  const liveSocket = new LiveSocket('/live', Socket, {
    hooks: { ArmatureExampleOne, ArmatureExampleTwo }
  });
  """

  test "a hook file ships the module it exports by default" do
    sources = ["const ArmatureExampleOne = {};\nexport default ArmatureExampleOne;\n", "// none"]

    assert HookRoster.shipped(sources) == MapSet.new(["ArmatureExampleOne"])
  end

  test "the browser host's imports are read from its asset imports" do
    assert HookRoster.imported(@connect) ==
             MapSet.new(["ArmatureExampleOne", "ArmatureExampleTwo"])
  end

  test "the browser host's registrations are read from its hooks option" do
    assert HookRoster.registered(@connect) ==
             MapSet.new(["ArmatureExampleOne", "ArmatureExampleTwo"])
  end

  test "a browser host without a hooks option registers nothing" do
    assert HookRoster.registered("const liveSocket = new LiveSocket('/live', Socket);") ==
             MapSet.new()
  end

  test "component markup names hooks through phx-hook attributes" do
    source = ~S(<div id="example" phx-hook="ArmatureExampleOne" phx-update="ignore"></div>)

    assert HookRoster.named([source]) == MapSet.new(["ArmatureExampleOne"])
  end

  test "the hooks ship in the Hex package" do
    assert "priv/static" in Mix.Project.config()[:package][:files]
  end
end
