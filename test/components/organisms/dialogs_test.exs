defmodule Armature.Components.Organisms.DialogsTest do
  use Armature.ComponentsCase, async: true
  alias Armature.Components.Atoms
  alias Armature.Components.Organisms

  describe "dialog" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.dialog
            id="rename"
            open
            title="Rename Birch"
            on_close="close_rename"
            initial_focus="rename-name"
            return_focus="trees-heading"
          >
            <p>Choose a new name.</p>
            <:actions><Atoms.button id="rename-save">Save</Atoms.button></:actions>
          </Organisms.dialog>
          <Organisms.dialog id="plain" title="About" on_close="close_about">
            <p>Version 1.</p>
          </Organisms.dialog>
          """
        end)

      %{doc: doc}
    end

    test "is a modal native dialog driven by its hook", %{doc: doc} do
      assert present?(doc, "dialog#rename[phx-hook=ArmatureDialog][data-armature-modal=true]")
      refute present?(doc, "dialog#rename.armature-sheet")
      refute present?(doc, "dialog[role]")
    end

    test "is named by its title", %{doc: doc} do
      assert text(doc, "#rename .armature-dialog-header h2#rename-title") == "Rename Birch"
      assert present?(doc, "dialog#rename[aria-labelledby=rename-title]")
    end

    test "tells the hook whether it is open", %{doc: doc} do
      assert present?(doc, "dialog#rename[data-armature-open=true]")
      assert present?(doc, "dialog#plain[data-armature-open=false]")
    end

    test "leaves out the native open attribute", %{doc: doc} do
      refute present?(doc, "dialog[open]")
    end

    test "has a named Close button in its title bar that sends on_close", %{doc: doc} do
      assert present?(
               doc,
               "#rename .armature-dialog-header button#rename-close[data-armature-dismiss][phx-click=close_rename]"
             )

      assert text(doc, "#rename-close .armature-sr-only") == "Close"
    end

    test "renders its content", %{doc: doc} do
      assert text(doc, "#rename .armature-dialog-body") == "Choose a new name."
    end

    test "renders its actions", %{doc: doc} do
      assert present?(doc, "#rename .armature-dialog-actions button#rename-save")
    end

    test "renders no actions bar without actions", %{doc: doc} do
      refute present?(doc, "#plain .armature-dialog-actions")
    end

    test "names its initial focus for the hook", %{doc: doc} do
      assert present?(doc, "dialog#rename[data-armature-initial-focus=rename-name]")
    end

    test "names no initial focus when given none", %{doc: doc} do
      refute present?(doc, "dialog#plain[data-armature-initial-focus]")
    end

    test "names its return focus for the hook", %{doc: doc} do
      assert present?(doc, "dialog#rename[data-armature-return-focus=trees-heading]")
    end
  end

  describe "sheet" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.sheet id="filters" open title="Filters" on_close="close_filters">
            <p>Choose the groups to show.</p>
          </Organisms.sheet>
          <Organisms.sheet id="photo" modal={false} title="van.jpg" on_close="close_photo">
            <p>The van outside a job.</p>
          </Organisms.sheet>
          """
        end)

      %{doc: doc}
    end

    test "is a dialog anchored to the edge", %{doc: doc} do
      assert present?(
               doc,
               "dialog#filters.armature-dialog.armature-sheet[phx-hook=ArmatureDialog]"
             )
    end

    test "is modal by default", %{doc: doc} do
      assert present?(doc, "dialog#filters[data-armature-modal=true]")
    end

    test "can be non-modal", %{doc: doc} do
      assert present?(doc, "dialog#photo.armature-sheet[data-armature-modal=false]")
    end

    test "is named by the title in its title bar", %{doc: doc} do
      assert present?(doc, "dialog#photo[aria-labelledby=photo-title]")
      assert text(doc, "#photo .armature-dialog-header h2#photo-title") == "van.jpg"
    end

    test "has a Close button that sends on_close", %{doc: doc} do
      assert present?(doc, "#photo-close[data-armature-dismiss][phx-click=close_photo]")
    end

    test "renders its content", %{doc: doc} do
      assert text(doc, "#photo .armature-dialog-body") == "The van outside a job."
    end

    test "tells the hook whether it is open", %{doc: doc} do
      assert present?(doc, "dialog#filters[data-armature-open=true]")
      assert present?(doc, "dialog#photo[data-armature-open=false]")
    end
  end

  describe "shared attributes" do
    test "sheet declares the dialog attributes as dialog does" do
      names = ~w(id open title on_close close_label initial_focus return_focus)a
      declared = declared_attrs(:dialog, names)
      assert length(declared) == length(names)
      assert declared_attrs(:sheet, names) == declared
    end
  end
end
