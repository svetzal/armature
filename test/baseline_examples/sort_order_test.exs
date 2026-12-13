defmodule Armature.Catalogue.BaselineExamples.SortOrderTest do
  use ExUnit.Case, async: true

  alias Armature.Catalogue.BaselineExamples.SortOrder

  test "the sorted column turns from ascending to descending" do
    assert SortOrder.next_direction("name", "asc", "name") == "desc"
  end

  test "the sorted column turns from descending to ascending" do
    assert SortOrder.next_direction("name", "desc", "name") == "asc"
  end

  test "a different column starts ascending" do
    assert SortOrder.next_direction("name", "asc", "score") == "asc"
  end
end
