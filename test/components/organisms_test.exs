defmodule Armature.Components.OrganismsTest do
  use Armature.ComponentsCase, async: true

  describe "shared attributes" do
    test "every form field component declares the same field contract" do
      names = ~w(field id name value label errors translate_error)a
      contract = MapSet.new(declared_attrs(:field, names))
      assert MapSet.size(contract) == length(names)

      for component <- ~w(radio_group combobox composer date_picker)a do
        assert MapSet.new(declared_attrs(component, names)) == contract, "in #{component}"
      end
    end
  end
end
