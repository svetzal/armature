defmodule Armature.Registry.CompiledCalls do
  @moduledoc false

  alias Armature.Registry.Snapshot

  # Function components that are never registry nodes: Phoenix's own, and the
  # markup the baseline levels share. Excluding the shared markup here, rather
  # than through `:extra_builtins`, keeps the check passing for a consumer
  # whose registry includes the baseline nodes.
  @unregistered_modules [Phoenix.Component, Armature.Components.FieldMessages]

  # The baseline levels that declare each component's contract and delegate its
  # body to a module nested beneath the level. The check reads through that
  # delegation. Every other direct call is ignored, in any module, because only
  # markup and captures compose components.
  @delegating_modules [Armature.Components.Molecules, Armature.Components.Organisms]

  @spec calls(module(), keyword()) :: %{String.t() => [Snapshot.identity()]}
  def calls(module, options \\ []) do
    definitions = definitions!(module)
    scope = %{level: module, module: module, definitions: definitions}

    definitions
    |> Map.keys()
    |> Enum.filter(fn {_, arity} -> arity == 1 end)
    |> Map.new(fn {function, 1} = name ->
      calls =
        name
        |> collect(scope, [])
        |> Enum.reject(fn {target, function} ->
          target in @unregistered_modules or
            Atom.to_string(function) in Keyword.get(options, :extra_builtins, [])
        end)
        |> Enum.uniq()
        |> Enum.sort()

      {Atom.to_string(function), calls}
    end)
  end

  defp definitions!(module) do
    with {^module, binary, _} <- :code.get_object_code(module),
         {:ok, {^module, [debug_info: {:debug_info_v1, backend, data}]}} <-
           :beam_lib.chunks(binary, [:debug_info]),
         {:ok, %{definitions: definitions}} <- backend.debug_info(:elixir_v1, module, data, []) do
      Map.new(definitions, fn {name, kind, _, clauses} -> {name, {kind, clauses}} end)
    else
      _ ->
        raise ArgumentError,
              "debug info is required for #{inspect(module)} registry checks; " <>
                "enable debug_info (on by default in dev and test) and recompile"
    end
  end

  # `scope` holds the level whose calls are read, the module being walked (the
  # level itself or one nested beneath it) and that module's definitions.
  defp collect(name, scope, visited) do
    if {scope.module, name} in visited do
      []
    else
      visited = [{scope.module, name} | visited]
      {_, clauses} = Map.fetch!(scope.definitions, name)

      {_, calls} =
        Macro.prewalk(Enum.map(clauses, fn {_, _, _, body} -> body end), [], fn
          {:&, _, [{:/, _, [{{:., _, [target, function]}, _, []}, 1]}]} = ast, calls
          when is_atom(target) and is_atom(function) ->
            {ast, [{target, function} | calls]}

          {:&, _, [{:/, _, [{function, _, context}, 1]}]} = ast, calls
          when is_atom(function) and is_atom(context) ->
            {ast, local_calls({function, 1}, scope, visited) ++ calls}

          {{:., _, [target, function]}, _, [_argument]} = ast, calls
          when is_atom(target) and is_atom(function) ->
            {ast, delegated_calls({function, 1}, target, scope, visited) ++ calls}

          {:super, metadata, arguments} = ast, calls ->
            {_, function} = Keyword.fetch!(metadata, :super)
            name = {function, length(arguments)}
            {ast, collect(name, scope, visited) ++ calls}

          ast, calls ->
            {ast, calls}
        end)

      calls
    end
  end

  # A public component is a node of the level, also when a nested module holds
  # its body.
  defp local_calls({function, 1} = name, scope, visited) do
    case Map.get(scope.definitions, name) do
      {:defp, _} -> collect(name, scope, visited)
      _ -> [{scope.level, function}]
    end
  end

  defp delegated_calls(name, target, %{level: level} = scope, visited) do
    if level in @delegating_modules and nested?(target, level) do
      collect(name, %{scope | module: target, definitions: definitions!(target)}, visited)
    else
      []
    end
  end

  defp nested?(module, level),
    do: String.starts_with?(Atom.to_string(module), Atom.to_string(level) <> ".")
end
