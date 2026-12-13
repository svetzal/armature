defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.Attachments do
  @moduledoc false
  # Files on a message, and files to send whose uploads move on step by step.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.Layouts
  alias Armature.Components.Molecules
  alias Armature.Components.Organisms

  @attached [
    %{
      id: "example-attached-invoice",
      name: "march-invoice.pdf",
      kind: "PDF",
      size: "2.4 MB",
      state: "ready",
      href: "https://example.com/files/march-invoice.pdf"
    },
    %{
      id: "example-attached-photos",
      name: "north-wall-before-the-panel-upgrade-site-photos-batch-one.jpg",
      kind: "JPEG",
      size: "4.1 MB",
      state: "uploading",
      progress: 40
    },
    %{
      id: "example-attached-schedule",
      name: "panel-schedule.xlsx",
      kind: "Spreadsheet",
      size: "18 MB",
      state: "error",
      error: "Not uploaded. A file can be up to 10 MB."
    }
  ]

  @impl true
  def examples do
    %{
      attachments: %{
        description:
          "A message carries its files in its note; each name opens the file. In the form's list, each name and Remove button is a Tab stop. Remove a file and focus moves to the same button on the file in its place, then to the group when none is left. Add a file starts an upload with no known amount; Continue uploads moves each upload on until it is ready. One file failed and says why.",
        render: &attachments_demo/1
      }
    }
  end

  @impl true
  def init do
    %{
      attached: @attached,
      attached_next: 1
    }
  end

  @impl true
  def events, do: ~w(example:attachment-remove example:attachment-add example:attachment-continue)

  @impl true
  def handle_event("example:attachment-remove", %{"id" => id}, state),
    do: %{state | attached: Enum.reject(state.attached, &(&1.id == id))}

  def handle_event("example:attachment-add", _params, state) do
    file = %{
      id: "example-attached-new-#{state.attached_next}",
      name: "scan-#{state.attached_next}.pdf",
      kind: "PDF",
      size: "1.2 MB",
      state: "uploading",
      progress: nil
    }

    %{state | attached: state.attached ++ [file], attached_next: state.attached_next + 1}
  end

  def handle_event("example:attachment-continue", _params, state),
    do: %{state | attached: Enum.map(state.attached, &continue_upload/1)}

  def handle_event(_event, _params, state), do: state

  # An upload with no known amount learns it on the next step; a finished
  # upload becomes a ready file that opens.
  defp continue_upload(%{state: "uploading"} = file) do
    case (file.progress || 0) + 30 do
      done when done >= 100 ->
        file
        |> Map.merge(%{state: "ready", href: "https://example.com/files/" <> file.name})
        |> Map.delete(:progress)

      progress ->
        %{file | progress: progress}
    end
  end

  defp continue_upload(file), do: file

  defp attachments_demo(assigns) do
    ~H"""
    <Layouts.stack>
      <Molecules.message
        id="example-attachments-message"
        side="start"
        from="Ada Lovelace"
        time="10:42"
        datetime="2027-03-04T10:42:00Z"
        body="Here are the signed agreement and the quote."
      >
        <:note>
          <Organisms.attachments id="example-message-files" label="Files from Ada Lovelace">
            <:file
              id="example-message-file-agreement"
              name="signed-agreement.pdf"
              kind="PDF"
              size="310 KB"
              href="https://example.com/files/signed-agreement.pdf"
            />
            <:file
              id="example-message-file-quote"
              name="panel-quote.pdf"
              kind="PDF"
              size="96 KB"
              href="https://example.com/files/panel-quote.pdf"
            />
          </Organisms.attachments>
        </:note>
      </Molecules.message>
      <Organisms.attachments
        id="example-attachments"
        label="Files to send"
        remove_event="example:attachment-remove"
      >
        <:file
          :for={file <- @state.attached}
          id={file.id}
          name={file.name}
          kind={file.kind}
          size={file.size}
          state={file.state}
          href={file[:href]}
          progress={file[:progress]}
          error={file[:error]}
        />
      </Organisms.attachments>
      <Layouts.cluster>
        <Atoms.button
          id="example-attachment-add"
          variant="secondary"
          phx-click="example:attachment-add"
        >
          Add a file
        </Atoms.button>
        <Atoms.button
          id="example-attachment-continue"
          variant="secondary"
          phx-click="example:attachment-continue"
        >
          Continue uploads
        </Atoms.button>
      </Layouts.cluster>
    </Layouts.stack>
    """
  end
end
