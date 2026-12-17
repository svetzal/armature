defmodule Armature.Registry.TestTracer do
  @moduledoc """
  Records compiler-resolved function/1 calls and captures for the optional test inventory.

  Install before test files compile, in `test/test_helper.exs`:

      Armature.Registry.TestTracer.install()

  Synchronous ExUnit tests run after `mix test` compiles all selected test
  files. Read the inventory only from synchronous tests; `Armature.RegistryCase`
  rejects `async: true` when the inventory is enabled. Only calls within
  successfully compiled modules in matching files count. This inventory
  does not prove that a test executes or asserts a component.
  """

  @doc "Installs the tracer for this test run, preserving other compiler tracers."
  @spec install() :: :ok
  def install do
    case Agent.start(fn -> %{pending: %{}, compiled: %{}} end, name: __MODULE__) do
      {:ok, _pid} -> :ok
      {:error, {:already_started, _pid}} -> :ok
    end

    tracers = Code.get_compiler_option(:tracers)
    Code.put_compiler_option(:tracers, Enum.uniq([__MODULE__ | tracers]))
  end

  @doc false
  def trace({kind, _, module, function, 1}, env)
      when kind in [:remote_function, :imported_function] and not is_nil(env.module) do
    key = {Path.expand(env.file), env.module}
    Agent.update(__MODULE__, &record(&1, key, {module, function}))
  end

  def trace({:on_module, _, _}, env) do
    key = {Path.expand(env.file), env.module}
    Agent.update(__MODULE__, &complete(&1, key))
  end

  def trace(_, _), do: :ok

  @typedoc false
  @type state :: %{
          pending: %{key() => MapSet.t(Armature.Registry.Snapshot.identity())},
          compiled: %{key() => MapSet.t(Armature.Registry.Snapshot.identity())}
        }
  @typedoc false
  @type key :: {Path.t(), module()}

  @doc false
  # Notes a call made while a module compiles. It counts only once the module
  # completes; see `complete/2`.
  @spec record(state(), key(), Armature.Registry.Snapshot.identity()) :: state()
  def record(state, key, call) do
    pending = Map.update(state.pending, key, MapSet.new([call]), &MapSet.put(&1, call))
    %{state | pending: pending}
  end

  @doc false
  # Credits a module's pending calls once it has compiled successfully.
  @spec complete(state(), key()) :: state()
  def complete(state, key) do
    {calls, pending} = Map.pop(state.pending, key, MapSet.new())
    %{state | pending: pending, compiled: Map.put(state.compiled, key, calls)}
  end

  @doc false
  # The calls of every completed module in the listed (expanded) files.
  @spec identities(state(), [Path.t()]) :: MapSet.t(Armature.Registry.Snapshot.identity())
  def identities(state, files) do
    Enum.reduce(state.compiled, MapSet.new(), fn {{file, _module}, calls}, identities ->
      if file in files, do: MapSet.union(identities, calls), else: identities
    end)
  end

  @doc false
  @spec inventory(Path.t()) :: MapSet.t(Armature.Registry.Snapshot.identity())
  def inventory(glob) do
    if __MODULE__ not in Code.get_compiler_option(:tracers) or
         is_nil(Process.whereis(__MODULE__)) do
      raise ArgumentError,
            "test inventory requires the compilation tracer; add " <>
              "Armature.Registry.TestTracer.install() to test/test_helper.exs before tests compile"
    end

    files = glob |> Path.wildcard() |> Enum.map(&Path.expand/1)

    Agent.get(__MODULE__, &identities(&1, files))
  end
end
