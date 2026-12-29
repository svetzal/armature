defmodule Armature.Integration.CataloguePageFilesTest do
  @moduledoc """
  What a component page's usage notes must hold when they come from the
  compiled module's own documentation. `test/catalogue_page_test.exs` proves
  how the notes are chosen, on literal documentation.
  """
  use ExUnit.Case, async: true

  alias Armature.Catalogue.Page
  alias Armature.Registry.Node

  @marker %Node{
    id: :marker,
    level: :atom,
    module: Example.Catalogue.Components,
    function: :marker,
    purpose: "Marks."
  }

  test "reads the component's function documentation" do
    assert Page.usage(@marker) =~ ~r/\AA synthetic extension with a visible name\./
  end

  test "reports missing documentation" do
    assert Page.usage(%{@marker | module: :no_such_module}) == "No usage documentation available."
  end
end
