defmodule Armature.Components.Organisms.Files do
  @moduledoc false
  # The file regions: attachments and the drop zone.
  # `Armature.Components.Organisms` declares the contract.
  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.FieldBinding
  alias Armature.Components.FieldMessages
  alias Armature.Components.Molecules

  def attachments(assigns) do
    ~H"""
    <div
      id={@id}
      class={["armature-attachments"]}
      role="group"
      aria-label={@label}
      tabindex="-1"
      phx-hook="ArmatureAttachments"
      {@rest}
    >
      <ul :if={@file != []} class={["armature-attachment-list"]} role="list">
        <li
          :for={file <- @file}
          id={file.id}
          class={["armature-attachment", "armature-attachment-#{attachment_state(file)}"]}
        >
          <Atoms.icon name={if attachment_state(file) == "error", do: "circle-alert", else: "file"} />
          <div class={["armature-attachment-words"]}>
            <Atoms.progress
              :if={attachment_state(file) == "uploading"}
              id={file.id <> "-progress"}
              label={fill_name(@uploading_text, file.name)}
              value={file[:progress]}
            />
            <Atoms.link
              :if={attachment_state(file) == "ready" && file[:href]}
              id={file.id <> "-name"}
              href={file.href}
              class="armature-attachment-name"
              data-armature-attachment-control="open"
            >
              {file.name}
            </Atoms.link>
            <span
              :if={
                attachment_state(file) != "uploading" &&
                  !(attachment_state(file) == "ready" && file[:href])
              }
              id={file.id <> "-name"}
              class={["armature-attachment-name"]}
            >
              {file.name}
            </span>
            <span :if={file[:kind] || file[:size]} class={["armature-attachment-details"]}>
              <span :if={file[:kind]}>{file.kind}</span>
              <span :if={file[:size]}>{file.size}</span>
            </span>
            <span
              :if={attachment_state(file) == "error" && file[:error]}
              class={["armature-attachment-error-words"]}
            >
              {file.error}
            </span>
          </div>
          <Molecules.icon_button
            :if={@remove_event}
            id={file.id <> "-remove"}
            label={fill_name(@remove_text, file.name)}
            icon="x"
            phx-click={@remove_event}
            phx-value-id={file.id}
            data-armature-attachment-control="remove"
          />
        </li>
      </ul>
      <p :if={@file == []} id={@id <> "-empty"} class={["armature-attachments-empty"]}>
        {@empty_text}
      </p>
    </div>
    """
  end

  def drop_zone(assigns) do
    assigns =
      assign(assigns,
        describedby: FieldBinding.descriptions(assigns.id, assigns.hint, assigns.errors),
        invalid: if(assigns.errors != [], do: "true", else: nil)
      )

    ~H"""
    <div
      id={@id}
      class={["armature-drop-zone"]}
      role="group"
      aria-labelledby={@id <> "-title"}
      aria-describedby={@describedby}
      phx-drop-target={@upload.ref}
      phx-hook="ArmatureDropZone"
      {@rest}
    >
      <Atoms.icon name="upload" />
      <p id={@id <> "-title"} class={["armature-drop-zone-title"]}>{@title}</p>
      <p class={["armature-drop-zone-or"]}>{@or_text}</p>
      <label class={["armature-button", "armature-button-secondary", "armature-drop-zone-choose"]}>
        {@choose_text}
        <.live_file_input
          upload={@upload}
          class="armature-sr-only"
          aria-describedby={@describedby}
          aria-invalid={@invalid}
        />
      </label>
      <FieldMessages.field_messages id={@id} hint={@hint} errors={@errors} />
    </div>
    """
  end

  defp attachment_state(file), do: file[:state] || "ready"

  defp fill_name(text, name), do: String.replace(text, "%{name}", name)
end
