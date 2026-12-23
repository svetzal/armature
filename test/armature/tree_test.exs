defmodule Armature.TreeTest do
  use ExUnit.Case, async: true

  alias Armature.Tree

  @nodes [
    %{
      key: "docs",
      label: "Documents",
      children: [
        %{key: "guide", label: "Guide"},
        %{key: "notes", label: "Notes", children: [%{key: "draft", label: "Draft"}]}
      ]
    },
    %{key: "readme", label: "Readme"}
  ]

  defp keys(nodes), do: Enum.map(nodes, & &1.key)

  defp places(nodes), do: Enum.map(nodes, &{&1.key, &1.level, &1.position, &1.size})

  describe "build/3" do
    test "places each node by its level among its siblings" do
      nodes = @nodes |> Tree.build(["docs", "notes"], []) |> Tree.visible()

      assert places(nodes) == [
               {"docs", 1, 1, 2},
               {"guide", 2, 1, 2},
               {"notes", 2, 2, 2},
               {"draft", 3, 1, 1},
               {"readme", 1, 2, 2}
             ]
    end

    test "keeps the caller's node for its columns" do
      node = %{key: "readme", label: "Readme", size: 12}

      assert [%{node: ^node, label: "Readme"}] = Tree.build([node], [], [])
    end

    test "gives a node without a label no label" do
      assert [%{label: nil}] = Tree.build([%{key: "readme"}], [], [])
    end

    test "gives every node a string key" do
      assert keys(Tree.build([%{key: :docs}, %{key: 1}], [], [])) == ["docs", "1"]
    end

    test "matches expanded keys as strings" do
      nodes = [%{key: :docs, children: []}, %{key: "1", children: []}]

      assert [%{expanded?: true}, %{expanded?: true}] = Tree.build(nodes, ["docs", 1], [])
    end

    test "matches selected keys as strings" do
      nodes = [%{key: "docs"}, %{key: 1}]

      assert [%{selected?: true}, %{selected?: true}] = Tree.build(nodes, [], [:docs, "1"])
    end

    test "marks an expanded parent busy while its children are not loaded" do
      nodes = [%{key: "docs", children: :not_loaded}]

      assert [%{busy?: true, empty?: false, children: []}] = Tree.build(nodes, ["docs"], [])
    end

    test "leaves a collapsed parent idle while its children are not loaded" do
      nodes = [%{key: "docs", children: :not_loaded}]

      assert [%{parent?: true, busy?: false}] = Tree.build(nodes, [], [])
    end

    test "marks an expanded parent without children empty" do
      nodes = [%{key: "docs", children: []}]

      assert [%{empty?: true, busy?: false}] = Tree.build(nodes, ["docs"], [])
    end

    test "does not mark a collapsed parent without children empty" do
      nodes = [%{key: "docs", children: []}]

      assert [%{parent?: true, empty?: false}] = Tree.build(nodes, [], [])
    end

    test "never makes an end node a parent" do
      assert [%{parent?: false, expanded?: false}] =
               Tree.build([%{key: "readme"}], ["readme"], [])
    end

    test "builds no children for a collapsed parent" do
      assert [%{key: "docs", children: []}, _readme] = Tree.build(@nodes, ["notes"], [])
    end
  end

  test "visible/1 returns the nodes depth first" do
    nodes = Tree.build(@nodes, ["docs", "notes"], [])

    assert keys(Tree.visible(nodes)) == ["docs", "guide", "notes", "draft", "readme"]
  end

  describe "tab_stop/1" do
    test "is the first visible selected node" do
      assert Tree.tab_stop(Tree.build(@nodes, ["docs"], ["readme", "notes"])) == "notes"
    end

    test "is the first node when a collapsed parent hides the selection" do
      assert Tree.tab_stop(Tree.build(@nodes, [], ["guide"])) == "docs"
    end

    test "is the first node when nothing is selected" do
      assert Tree.tab_stop(Tree.build(@nodes, [], [])) == "docs"
    end

    test "is an empty string for a tree without nodes" do
      assert Tree.tab_stop([]) == ""
    end
  end
end
