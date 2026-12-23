defmodule Armature.Tree do
  @moduledoc false
  # The tree state behind `Armature.Components.Organisms.tree_view/1` and
  # `Armature.Components.Organisms.tree_grid/1`. Every function is pure: the
  # caller passes its nodes, expanded keys and selected keys, and the
  # components turn the result into markup.

  @typedoc "A caller's node with the state and place that a tree shows for it."
  @type tree_node :: %{
          node: map(),
          key: String.t(),
          label: term(),
          level: pos_integer(),
          position: pos_integer(),
          size: pos_integer(),
          parent?: boolean(),
          expanded?: boolean(),
          busy?: boolean(),
          empty?: boolean(),
          selected?: boolean(),
          children: [tree_node()]
        }

  @doc """
  The tree for `nodes`, with the keys in `expanded` open and those in
  `selected` selected. Keys match as strings. Only an expanded parent has its
  children built.
  """
  @spec build([map()], Enumerable.t(), Enumerable.t()) :: [tree_node()]
  def build(nodes, expanded, selected) do
    state = %{
      expanded: MapSet.new(expanded, &to_string/1),
      selected: MapSet.new(selected, &to_string/1)
    }

    build_level(nodes, 1, state)
  end

  @doc "Every node a built tree shows, depth first."
  @spec visible([tree_node()]) :: [tree_node()]
  def visible(nodes), do: Enum.flat_map(nodes, &[&1 | visible(&1.children)])

  @doc """
  The key of the node that Tab reaches: the first visible selected node, else
  the first node. An empty tree has none, so its key is `""`.
  """
  @spec tab_stop([tree_node()]) :: String.t()
  def tab_stop([]), do: ""

  def tab_stop([first | _] = nodes) do
    Enum.find(visible(nodes), first, & &1.selected?).key
  end

  defp build_level(nodes, level, state) do
    size = length(nodes)

    nodes
    |> Enum.with_index(1)
    |> Enum.map(fn {node, position} -> build_node(node, level, position, size, state) end)
  end

  defp build_node(node, level, position, size, state) do
    key = to_string(node.key)
    children = Map.get(node, :children)
    parent? = children != nil
    expanded? = parent? and MapSet.member?(state.expanded, key)

    %{
      node: node,
      key: key,
      label: node[:label],
      level: level,
      position: position,
      size: size,
      parent?: parent?,
      expanded?: expanded?,
      busy?: expanded? and children == :not_loaded,
      empty?: expanded? and children == [],
      selected?: MapSet.member?(state.selected, key),
      children: build_children(expanded? and is_list(children), children, level, state)
    }
  end

  defp build_children(true, children, level, state), do: build_level(children, level + 1, state)
  defp build_children(false, _children, _level, _state), do: []
end
