defmodule Armature.Catalogue.BaselineExamples.FileTree do
  @moduledoc false
  # The synthetic project files and regions that the tree view and tree grid
  # demonstrations share, with the functions that read a tree.

  @regions [
    %{
      key: "north-america",
      label: "North America",
      children: [
        %{key: "canada", label: "Canada"},
        %{key: "mexico", label: "Mexico"},
        %{key: "united-states", label: "United States"}
      ]
    },
    %{
      key: "europe",
      label: "Europe",
      children: [
        %{key: "france", label: "France"},
        %{key: "germany", label: "Germany"},
        %{key: "spain", label: "Spain"}
      ]
    },
    %{
      key: "oceania",
      label: "Oceania",
      children: [
        %{key: "australia", label: "Australia"},
        %{key: "new-zealand", label: "New Zealand"}
      ]
    }
  ]

  # The archive's files are there only once it has loaded.
  def file_nodes(archive_loaded) do
    [
      %{
        key: "docs",
        label: "docs",
        children: [
          %{
            key: "guides",
            label: "guides",
            children: [
              %{key: "install", label: "install.md"},
              %{key: "usage", label: "usage.md"}
            ]
          },
          %{key: "readme", label: "README.md"}
        ]
      },
      %{
        key: "lib",
        label: "lib",
        children: [
          %{key: "armature", label: "armature.ex"},
          %{
            key: "components",
            label: "components",
            children: [
              %{key: "atoms", label: "atoms.ex"},
              %{key: "molecules", label: "molecules.ex"}
            ]
          }
        ]
      },
      %{key: "archive", label: "archive", children: archive_children(archive_loaded)},
      %{key: "scratch", label: "scratch", children: []},
      %{key: "mix", label: "mix.exs"}
    ]
  end

  def regions, do: @regions

  # Every node, each parent before its children.
  def flatten(nodes),
    do: Enum.flat_map(nodes, &[&1 | flatten(child_list(Map.get(&1, :children)))])

  # The labels of the selected nodes, in the tree's order.
  def labels(nodes, keys) do
    nodes
    |> flatten()
    |> Enum.filter(&(&1.key in keys))
    |> Enum.map_join(", ", & &1.label)
  end

  # The keys after a tree reports some as opened or selected, or as no longer so.
  def toggle_keys(keys, changed, "true"), do: Enum.uniq(keys ++ changed)
  def toggle_keys(keys, changed, "false"), do: keys -- changed

  defp archive_children(true),
    do: [%{key: "2025", label: "2025.md"}, %{key: "2026", label: "2026.md"}]

  defp archive_children(false), do: :not_loaded

  defp child_list(children) when is_list(children), do: children
  defp child_list(_children), do: []
end
