defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.DropZone do
  @moduledoc false
  # A drop zone with the catalogue's own live upload.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Components.Layouts
  alias Armature.Components.Organisms

  @impl true
  def examples do
    %{
      drop_zone: %{
        description:
          "Drop files on the zone, or Tab to Choose files and press Enter or Space. Each file uploads into the attachments below it, with its progress, and its Remove button cancels it. A PDF, image or text file up to 2 MB is accepted, and up to three files; anything else says why.",
        render: &drop_zone_demo/1
      }
    }
  end

  @doc false
  def upload_size(1), do: "1 byte"
  def upload_size(bytes) when bytes < 1_000, do: "#{bytes} bytes"
  def upload_size(bytes) when bytes < 1_000_000, do: "#{round(bytes / 1_000)} KB"
  def upload_size(bytes), do: "#{Float.round(bytes / 1_000_000, 1)} MB"

  @doc false
  def upload_words(:not_accepted), do: "Only a PDF, image or text file can be attached."
  def upload_words(:too_large), do: "This file is larger than 2 MB."
  def upload_words(:too_many_files), do: "Attach up to three files."
  def upload_words(_error), do: "This file could not be attached."

  defp drop_zone_demo(assigns) do
    ~H"""
    <.form for={%{}} id="example-upload-form" phx-change="catalogue:upload-validate">
      <Layouts.stack>
        <Organisms.drop_zone
          id="example-drop-zone"
          upload={@uploads.catalogue_files}
          title="Drop files to attach"
          hint="PDF, image or text, up to 2 MB each and three files."
          errors={Enum.map(upload_errors(@uploads.catalogue_files), &upload_words/1)}
        />
        <Organisms.attachments
          id="example-uploads"
          label="Files to attach"
          remove_event="catalogue:upload-cancel"
        >
          <:file
            :for={entry <- @uploads.catalogue_files.entries}
            id={"example-upload-" <> entry.ref}
            name={entry.client_name}
            size={upload_size(entry.client_size)}
            state={upload_state(@uploads.catalogue_files, entry)}
            progress={entry.progress}
            error={
              @uploads.catalogue_files |> upload_errors(entry) |> Enum.map_join(" ", &upload_words/1)
            }
          />
        </Organisms.attachments>
      </Layouts.stack>
    </.form>
    """
  end

  defp upload_state(upload, entry) do
    cond do
      upload_errors(upload, entry) != [] -> "error"
      entry.done? -> "ready"
      true -> "uploading"
    end
  end
end
