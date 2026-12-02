defmodule Armature.Registry.Snapshot do
  @moduledoc """
  An immutable capture of a registry, returned by `Armature.Registry.snapshot/2`
  and read by the pure checks in `Armature.Registry.Checks`.

  `metadata` and `calls` are keyed by every inspected module. `docs` and
  `test_source` are `nil` when their optional check is disabled. Code
  identities are `{module, function}` pairs.
  """
  alias Armature.Registry.Node

  @enforce_keys [:nodes]
  defstruct nodes: [], modules: [], metadata: %{}, calls: %{}, docs: nil, test_source: nil

  @type identity :: {module(), atom()}
  @type metadata :: %{exports: keyword(arity()), components: [atom()]}
  @type t :: %__MODULE__{
          nodes: [Node.t()],
          modules: [module()],
          metadata: %{module() => metadata()},
          calls: %{module() => %{String.t() => [identity()]}},
          docs: String.t() | nil,
          test_source: MapSet.t(identity()) | nil
        }
end
