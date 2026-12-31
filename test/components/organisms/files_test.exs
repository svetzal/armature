defmodule Armature.Components.Organisms.FilesTest do
  use Armature.ComponentsCase, async: true
  alias Armature.Components.Organisms

  describe "drop_zone" do
    setup do
      upload =
        %Phoenix.LiveView.Socket{}
        |> Phoenix.LiveView.allow_upload(:documents, accept: ~w(.pdf), max_entries: 2)
        |> then(& &1.assigns.uploads.documents)

      doc =
        document(
          fn assigns ->
            ~H"""
            <Organisms.drop_zone id="documents" upload={@upload} hint="PDF, up to 2 MB." />
            <Organisms.drop_zone
              id="refused"
              upload={@upload}
              title="Drop the signed copy"
              or_text="ou"
              choose_text="Choose a file"
              errors={["Attach up to two files."]}
            />
            """
          end,
          %{upload: upload}
        )

      %{doc: doc, upload: upload}
    end

    test "is a group named by its title", %{doc: doc} do
      assert present?(doc, "#documents[role=group][aria-labelledby=documents-title]")
      assert text(doc, "#documents-title") == "Drop files here"
    end

    test "is described by its hint", %{doc: doc} do
      assert attribute(doc, "#documents", "aria-describedby") == "documents-hint"
      assert text(doc, "#documents-hint") == "PDF, up to 2 MB."
    end

    test "is the upload's drop target", %{doc: doc, upload: upload} do
      assert attribute(doc, "#documents", "phx-drop-target") == upload.ref
    end

    test "takes its behaviour from the drop zone hook", %{doc: doc} do
      assert attribute(doc, "#documents", "phx-hook") == "ArmatureDropZone"
    end

    test "the control is the upload's file input inside a label named Choose files", %{
      doc: doc,
      upload: upload
    } do
      selector = "#documents label.armature-button.armature-button-secondary"
      assert text(doc, selector) == "Choose files"

      assert present?(
               doc,
               "#{selector} > input[type=file][id='#{upload.ref}'].armature-sr-only[accept='.pdf'][multiple]"
             )

      assert attribute(doc, "#documents input[type=file]", "aria-describedby") == "documents-hint"
      refute present?(doc, "#documents input[aria-invalid]")
    end

    test "its hint uses the shared hint style", %{doc: doc} do
      assert text(doc, "p#documents-hint.armature-hint") == "PDF, up to 2 MB."
    end

    test "its errors use the shared error style", %{doc: doc} do
      assert text(doc, "#refused-errors.armature-errors > p") == "Attach up to two files."
    end

    test "errors describe the group", %{doc: doc} do
      assert attribute(doc, "#refused", "aria-describedby") == "refused-errors"
      assert text(doc, "#refused-errors") == "Attach up to two files."
    end

    test "errors describe the control", %{doc: doc} do
      assert attribute(doc, "#refused input[type=file]", "aria-describedby") == "refused-errors"
    end

    test "errors make the control invalid", %{doc: doc} do
      assert present?(doc, "#refused input[aria-invalid=true]")
    end

    test "every word is a parameter", %{doc: doc} do
      assert text(doc, "#refused-title") == "Drop the signed copy"
      assert text(doc, "#refused .armature-drop-zone-or") == "ou"
      assert text(doc, "#refused label") == "Choose a file"
    end

    test "the upload icon is decorative", %{doc: doc} do
      assert present?(doc, "#documents > .armature-icon[aria-hidden=true]")
    end
  end

  describe "attachments with ready files" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.attachments id="files" label="Files">
            <:file id="f1" name="a.pdf" kind="PDF" size="2 MB" href="/files/a.pdf" />
            <:file id="f2" name="b.pdf" />
          </Organisms.attachments>
          """
        end)

      %{doc: doc}
    end

    test "is a focusable group named by its label", %{doc: doc} do
      assert attribute(doc, "#files[role=group][tabindex='-1']", "aria-label") == "Files"
    end

    test "takes its behaviour from the attachments hook", %{doc: doc} do
      assert attribute(doc, "#files", "phx-hook") == "ArmatureAttachments"
    end

    test "holds its files in a list", %{doc: doc} do
      assert present?(doc, "#files > ul > li#f1")
    end

    test "a file with an href is named by a link", %{doc: doc} do
      assert attribute(doc, "#files > ul > li#f1 a#f1-name", "href") == "/files/a.pdf"
    end

    test "a file without an href is named by plain text", %{doc: doc} do
      assert text(doc, "#f2 span#f2-name") == "b.pdf"
      refute present?(doc, "#f2 a")
    end

    test "a file's details give its kind before its size", %{doc: doc} do
      assert text(doc, "#f1 .armature-attachment-details") =~ ~r/PDF\s+2 MB/
    end

    test "a file given no kind or size has no details", %{doc: doc} do
      refute present?(doc, "#f2 .armature-attachment-details")
    end

    test "a file has no button without a remove event", %{doc: doc} do
      refute present?(doc, "#f1 button")
    end

    test "a group with files shows no empty words", %{doc: doc} do
      refute present?(doc, "#files-empty")
    end

    test "a ready file shows an icon", %{doc: doc} do
      assert present?(doc, "#f1.armature-attachment-ready > .armature-icon")
    end
  end

  describe "attachments with unfinished files" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.attachments id="files" label="Files" uploading_text="Envoi de %{name}">
            <:file id="up" name="photo.jpg" state="uploading" progress={40} href="/never" />
            <:file id="busy" name="scan.pdf" state="uploading" />
            <:file id="bad" name="big.xlsx" state="error" error="Too large." href="/never" />
          </Organisms.attachments>
          """
        end)

      %{doc: doc}
    end

    test "an upload's progress is named by the uploading words", %{doc: doc} do
      assert text(doc, "#up-progress-label") == "Envoi de photo.jpg"
    end

    test "an upload's progress bar has its value", %{doc: doc} do
      assert attribute(doc, "#up-progress-bar", "value") == "40"
    end

    test "an upload without a known progress has no value", %{doc: doc} do
      refute present?(doc, "#busy-progress-bar[value]")
    end

    test "an upload has no link", %{doc: doc} do
      refute present?(doc, "#up a")
    end

    test "an upload has no name element beside its progress", %{doc: doc} do
      refute present?(doc, "#up-name")
    end

    test "a failed file has no link", %{doc: doc} do
      refute present?(doc, "#bad a")
    end

    test "a failed file keeps its name", %{doc: doc} do
      assert text(doc, "#bad-name") == "big.xlsx"
    end

    test "a failed file shows its error words", %{doc: doc} do
      assert text(doc, "#bad .armature-attachment-error-words") == "Too large."
    end

    test "a failed file has the error style", %{doc: doc} do
      assert present?(doc, "#bad.armature-attachment-error")
    end
  end

  describe "attachments without files" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.attachments id="files" label="Files" empty_text="Aucun fichier." />
          """
        end)

      %{doc: doc}
    end

    test "renders no list", %{doc: doc} do
      refute present?(doc, "#files ul")
    end

    test "shows its empty words", %{doc: doc} do
      assert text(doc, "#files > #files-empty") == "Aucun fichier."
    end
  end

  describe "attachments" do
    test "a remove event gives every file a remove button named by its words" do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.attachments
            id="files"
            label="Files"
            remove_event="drop"
            remove_text="Retirer %{name}"
          >
            <:file id="f1" name="a.pdf" href="/a" />
          </Organisms.attachments>
          """
        end)

      assert attribute(doc, "#f1-remove", "phx-click") == "drop"
      assert attribute(doc, "#f1-remove", "phx-value-id") == "f1"
      assert attribute(doc, "#f1-remove", "data-armature-attachment-control") == "remove"
      assert attribute(doc, "#f1-name", "data-armature-attachment-control") == "open"
      assert text(doc, "#f1-remove .armature-sr-only") == "Retirer a.pdf"
    end
  end
end
