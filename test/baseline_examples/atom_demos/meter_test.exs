defmodule Armature.Catalogue.BaselineExamples.AtomDemos.MeterTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "using storage takes 8 GB", %{state: state} do
    assert event(state, "example:storage-use").storage_free == 32
  end

  test "used storage stops at none free", %{state: state} do
    assert event(%{state | storage_free: 4}, "example:storage-use").storage_free == 0
  end

  test "freeing storage gives 8 GB", %{state: state} do
    assert event(state, "example:storage-free").storage_free == 48
  end

  test "freed storage stops at all of it", %{state: state} do
    assert event(%{state | storage_free: 60}, "example:storage-free").storage_free == 64
  end

  for {free, words} <- [
        {9, "9 GB free, low"},
        {10, "10 GB free, getting low"},
        {30, "30 GB free, getting low"},
        {31, "31 GB free, plenty"}
      ] do
    test "#{free} GB free is put in words", %{state: state} do
      rendered = example(:meter, %{state | storage_free: unquote(free)})

      assert rendered |> LazyHTML.text() =~ unquote(words)
    end
  end
end
