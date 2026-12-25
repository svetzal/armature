defmodule Armature.FieldBindingTest do
  use ExUnit.Case, async: true

  alias Armature.Components.FieldBinding

  defp field(options \\ []) do
    form = Phoenix.Component.to_form(%{"title" => "Draft"}, [as: :note] ++ options)
    form[:title]
  end

  defp assigns(overrides) do
    Map.merge(
      %{
        __changed__: nil,
        field: nil,
        id: nil,
        name: nil,
        value: nil,
        errors: [],
        translate_error: nil
      },
      Map.new(overrides)
    )
  end

  describe "resolve/2" do
    test "takes what the caller left out from the FormField" do
      resolved = FieldBinding.resolve(assigns(field: field()), "field")

      assert %{field: nil, id: "note_title", name: "note[title]", value: "Draft"} = resolved
    end

    test "keeps the caller's explicit values over the FormField's" do
      explicit = [id: "own", name: "own_name", value: "Own"]
      resolved = FieldBinding.resolve(assigns([field: field()] ++ explicit), "field")

      assert %{id: "own", name: "own_name", value: "Own"} = resolved
    end

    test "keeps an explicit false value" do
      assert %{value: false} =
               FieldBinding.resolve(assigns(field: field(), value: false), "field")
    end

    test "ends a multiple control's name in brackets" do
      assert %{name: "note[title][]"} =
               FieldBinding.resolve(assigns(field: field(), multiple: true), "field")
    end

    test "shows a used field's error messages" do
      field = field(errors: [title: {"is too short", []}])

      assert %{errors: ["is too short"]} = FieldBinding.resolve(assigns(field: field), "field")
    end

    test "translates errors with the caller's function" do
      field = field(errors: [title: {"min %{count}", [count: 3]}])

      translate = fn {message, options} ->
        String.replace(message, "%{count}", "#{options[:count]}")
      end

      assert %{errors: ["min 3"]} =
               FieldBinding.resolve(assigns(field: field, translate_error: translate), "field")
    end

    test "leaves assigns without a FormField as they are" do
      assigns = assigns(id: "own", errors: ["is wrong"])

      assert FieldBinding.resolve(assigns, "field") == assigns
    end

    test "names the component when there is no id" do
      assert_raise ArgumentError,
                   "combobox requires an id when no FormField is supplied",
                   fn -> FieldBinding.resolve(assigns([]), "combobox") end
    end
  end

  describe "descriptions/4" do
    test "starts with the caller's ids" do
      assert FieldBinding.descriptions("note", "A hint", ["is wrong"], "other") ==
               "other note-hint note-errors"
    end

    test "names each id once" do
      assert FieldBinding.descriptions("note", "A hint", [], "other note-hint other") ==
               "other note-hint"
    end

    test "is nil when nothing describes the control" do
      assert FieldBinding.descriptions("note", nil, []) == nil
    end
  end
end
