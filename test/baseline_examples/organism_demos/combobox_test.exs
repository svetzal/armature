defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.ComboboxTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "an empty search offers every customer", %{state: state} do
    assert length(search(state, "")) == 12
  end

  test "a search matches part of a name", %{state: state} do
    assert search(state, "Liskov") == ["Barbara Liskov"]
  end

  test "a search matches part of an email", %{state: state} do
    assert search(state, "hedy@") == ["Hedy Lamarr"]
  end

  test "a search ignores case", %{state: state} do
    assert search(state, "TURING") == ["Alan Turing"]
  end

  test "a search ignores the spaces around it", %{state: state} do
    assert search(state, " turing ") == ["Alan Turing"]
  end

  test "a search with no match offers nothing", %{state: state} do
    assert search(state, "zz") == []
  end

  test "a chosen customer is named", %{state: state} do
    chosen = event(state, "example:customer", %{"customer_id" => "8"})

    assert :combobox |> example(chosen) |> text("#example-customer-chosen") ==
             "Customer: Grace Hopper."
  end

  defp search(state, query) do
    found = event(state, "example:customer-search", %{"query" => query})
    for {name, _id, _email} <- found.customer_options, do: name
  end
end
