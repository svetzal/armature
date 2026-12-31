defmodule Armature.Components.Molecules.ToolbarTest do
  use Armature.ComponentsCase, async: true
  alias Armature.Components.Atoms
  alias Armature.Components.Molecules

  describe "toolbar" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.toolbar id="tools" label="Record actions">
            <:group>
              <Molecules.icon_button id="add" icon="plus" label="Add" />
              <Molecules.icon_button id="edit" icon="pencil" label="Edit" disabled />
            </:group>
            <:group label="View">
              <Molecules.icon_button id="show" icon="eye" label="Show hidden" pressed={false} />
            </:group>
            <:group><Atoms.button id="more" variant="secondary">More</Atoms.button></:group>
          </Molecules.toolbar>
          <Molecules.toolbar id="column" label="Arrangement" orientation="vertical">
            <:group><Atoms.button id="up">Move up</Atoms.button></:group>
            <:group><Atoms.button id="down">Move down</Atoms.button></:group>
          </Molecules.toolbar>
          """
        end)

      %{doc: doc}
    end

    test "is a toolbar named by its label", %{doc: doc} do
      assert attribute(doc, "#tools[role=toolbar]", "aria-label") == "Record actions"
    end

    test "is horizontal by default", %{doc: doc} do
      assert attribute(doc, "#tools", "aria-orientation") == "horizontal"
    end

    test "takes a vertical orientation", %{doc: doc} do
      assert attribute(doc, "#column", "aria-orientation") == "vertical"
    end

    test "separates each group from the next", %{doc: doc} do
      assert doc |> LazyHTML.query("#tools > [role=separator]") |> Enum.count() == 2
    end

    test "places separators only between groups", %{doc: doc} do
      refute present?(
               doc,
               "#tools > [role=separator]:first-child, #tools > [role=separator]:last-child"
             )
    end

    test "orients separators across a horizontal toolbar", %{doc: doc} do
      assert attribute(doc, "#tools > [role=separator]:nth-child(2)", "aria-orientation") ==
               "vertical"
    end

    test "orients separators across a vertical toolbar", %{doc: doc} do
      assert attribute(doc, "#column > [role=separator]", "aria-orientation") == "horizontal"
    end

    test "names a labelled group", %{doc: doc} do
      assert attribute(doc, "#tools > [role=group]", "aria-label") == "View"
    end

    test "leaves an unlabelled group without a role", %{doc: doc} do
      assert doc |> LazyHTML.query("#tools > [role=group]") |> Enum.count() == 1
    end

    test "renders the caller's controls in order", %{doc: doc} do
      ids =
        for {"button", attributes, _} <-
              doc |> LazyHTML.query("#tools button") |> LazyHTML.to_tree(),
            do: :proplists.get_value("id", attributes)

      assert ids == ~w(add edit show more)
    end

    test "attaches the roving tabindex hook", %{doc: doc} do
      assert present?(doc, "#tools[phx-hook=ArmatureToolbar]")
    end

    test "leaves every control in the tab order without the hook", %{doc: doc} do
      refute present?(doc, "#tools [tabindex]")
    end
  end
end
