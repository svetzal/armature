defmodule Armature.Catalogue.BaselineExamples.FileTreeTest do
  use ExUnit.Case, async: true

  alias Armature.Catalogue.BaselineExamples.FileTree

  test "the archive holds nothing known until it loads" do
    assert archive(false).children == :not_loaded
  end

  test "the loaded archive holds its files" do
    assert Enum.map(archive(true).children, & &1.key) == ["2025", "2026"]
  end

  test "flattening puts each parent before its children" do
    assert FileTree.regions() |> FileTree.flatten() |> Enum.take(4) |> Enum.map(& &1.key) ==
             ~w(north-america canada mexico united-states)
  end

  test "flattening takes a folder that has not loaded as one node" do
    assert FileTree.flatten([archive(false)]) == [archive(false)]
  end

  test "labels follow the order of the tree" do
    assert FileTree.labels(FileTree.regions(), ~w(spain canada)) == "Canada, Spain"
  end

  test "labels are empty when no key is in the tree" do
    assert FileTree.labels(FileTree.regions(), ["atlantis"]) == ""
  end

  test "turning keys on adds each once" do
    assert FileTree.toggle_keys(~w(docs), ~w(docs lib), "true") == ~w(docs lib)
  end

  test "turning keys off leaves the others" do
    assert FileTree.toggle_keys(~w(docs lib), ~w(docs), "false") == ~w(lib)
  end

  defp archive(loaded), do: loaded |> FileTree.file_nodes() |> Enum.find(&(&1.key == "archive"))
end
