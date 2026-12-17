defmodule Armature.TracerTest do
  use ExUnit.Case, async: false

  alias Armature.Registry
  alias Armature.Registry.TestTracer

  test "enabled inventory fails with the installation line when tracer is absent" do
    previous = Code.get_compiler_option(:tracers)
    Code.put_compiler_option(:tracers, List.delete(previous, TestTracer))

    try do
      assert_raise ArgumentError, ~r/Armature.Registry.TestTracer.install\(\)/, fn ->
        Registry.snapshot(Armature.Fixtures.Registry, test_source_glob: "test/**/*_test.exs")
      end
    after
      Code.put_compiler_option(:tracers, previous)
    end
  end

  test "repeated installation adds the tracer once" do
    TestTracer.install()
    TestTracer.install()
    assert Enum.count(Code.get_compiler_option(:tracers), &(&1 == TestTracer)) == 1
  end

  test "installation preserves other tracers" do
    previous = Code.get_compiler_option(:tracers)
    Code.put_compiler_option(:tracers, [OtherTracer | List.delete(previous, TestTracer)])

    try do
      TestTracer.install()
      assert OtherTracer in Code.get_compiler_option(:tracers)
    after
      Code.put_compiler_option(:tracers, previous)
    end
  end

  test "inventory registry cases reject asynchronous execution" do
    assert_raise ArgumentError, ~r/remove async: true/, fn ->
      require Armature.RegistryCase

      quoted =
        quote do
          Armature.RegistryCase.__using__(
            registry: Armature.Fixtures.Registry,
            async: true,
            test_source_glob: "test/**/*_test.exs"
          )
        end

      Macro.expand_once(quoted, __ENV__)
    end
  end

  describe "inventory bookkeeping" do
    setup do
      %{empty: %{pending: %{}, compiled: %{}}}
    end

    test "a module that never completes is credited nothing", %{empty: empty} do
      state = TestTracer.record(empty, {"/a_test.exs", Example.A}, {Example.First, :text})

      assert TestTracer.identities(state, ["/a_test.exs"]) == MapSet.new()
    end

    test "a completed module is credited its calls", %{empty: empty} do
      state =
        empty
        |> TestTracer.record({"/a_test.exs", Example.A}, {Example.First, :text})
        |> TestTracer.complete({"/a_test.exs", Example.A})

      assert TestTracer.identities(state, ["/a_test.exs"]) == MapSet.new([{Example.First, :text}])
    end

    test "only calls in listed files count", %{empty: empty} do
      state =
        empty
        |> TestTracer.record({"/a_test.exs", Example.A}, {Example.First, :text})
        |> TestTracer.complete({"/a_test.exs", Example.A})

      assert TestTracer.identities(state, ["/b_test.exs"]) == MapSet.new()
    end

    test "two modules in one file contribute the union of their calls", %{empty: empty} do
      state =
        empty
        |> TestTracer.record({"/a_test.exs", Example.A}, {Example.First, :text})
        |> TestTracer.record({"/a_test.exs", Example.B}, {Example.Second, :text})
        |> TestTracer.complete({"/a_test.exs", Example.A})
        |> TestTracer.complete({"/a_test.exs", Example.B})

      assert TestTracer.identities(state, ["/a_test.exs"]) ==
               MapSet.new([{Example.First, :text}, {Example.Second, :text}])
    end

    test "a completed module with no calls is credited nothing", %{empty: empty} do
      state = TestTracer.complete(empty, {"/a_test.exs", Example.A})

      assert TestTracer.identities(state, ["/a_test.exs"]) == MapSet.new()
    end
  end
end
