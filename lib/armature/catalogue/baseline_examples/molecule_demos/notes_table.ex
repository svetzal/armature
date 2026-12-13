defmodule Armature.Catalogue.BaselineExamples.MoleculeDemos.NotesTable do
  @moduledoc false
  # A table of field notes with a form in each editable row, shared by the table
  # heading and table detail demonstrations.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.Layouts
  alias Armature.Components.Molecules

  @editable ~w(Alder Birch)

  @impl true
  def examples do
    %{
      table_heading: %{
        description: "Sort by name without changing the Tab order inside a row.",
        render: &editable_table/1
      },
      table_detail: %{
        description: "Open several notes. Each form belongs to its own row. Cedar is read-only.",
        render: &editable_table/1
      }
    }
  end

  @impl true
  def init do
    %{
      note_rows: ~w(Alder Birch Cedar),
      open_notes: MapSet.new(),
      notes: %{},
      drafts: %{},
      note_order: "asc"
    }
  end

  @impl true
  def events, do: ~w(example:order-notes example:toggle-note example:draft-note example:save-note)

  @impl true
  def handle_event("example:order-notes", %{"key" => "name"}, state) do
    order = if state.note_order == "asc", do: "desc", else: "asc"
    %{state | note_order: order, note_rows: Enum.reverse(state.note_rows)}
  end

  def handle_event("example:toggle-note", %{"id" => id}, state) when id in @editable do
    open = state.open_notes
    next = if MapSet.member?(open, id), do: MapSet.delete(open, id), else: MapSet.put(open, id)
    %{state | open_notes: next}
  end

  def handle_event("example:draft-note", %{"record" => id, "note" => note}, state)
      when id in @editable do
    %{state | drafts: Map.put(state.drafts, id, note)}
  end

  def handle_event("example:save-note", %{"record" => id, "note" => note}, state)
      when id in @editable do
    %{state | notes: Map.put(state.notes, id, note), drafts: Map.delete(state.drafts, id)}
  end

  def handle_event(_event, _params, state), do: state

  defp editable_table(assigns) do
    assigns = assign(assigns, :editable, @editable)

    ~H"""
    <Molecules.table_frame id="example-notes" caption="Field notes">
      <:head>
        <Molecules.table_heading
          label="Name"
          sort_key="name"
          sort_event="example:order-notes"
          sort_by="name"
          sort_direction={@state.note_order}
        />
        <Molecules.table_heading label="Access" class="armature-note-access" />
        <Molecules.table_heading label="Actions" />
      </:head>
      <tbody :for={name <- @state.note_rows} :key={name} id={"notes-#{name}"}>
        <% expanded = MapSet.member?(@state.open_notes, name) %>
        <tr>
          <th scope="row"><Atoms.link href={"#notes-#{name}"}>{name}</Atoms.link></th>
          <td class="armature-note-access">{if name in @editable, do: "Editor", else: "Reader"}</td>
          <td>
            <Atoms.disclosure
              :if={name in @editable}
              controls={"note-#{name}"}
              expanded={expanded}
              phx-click="example:toggle-note"
              phx-value-id={name}
            >
              Notes for {name}
            </Atoms.disclosure>
          </td>
        </tr>
        <Molecules.table_detail
          :if={name in @editable}
          id={"note-#{name}"}
          colspan={3}
          expanded={expanded}
        >
          <form id={"edit-#{name}"} phx-change="example:draft-note" phx-submit="example:save-note">
            <input type="hidden" name="record" value={name} />
            <Layouts.cluster>
              <Atoms.label for={"text-#{name}"}>Note for {name}</Atoms.label>
              <Atoms.input
                id={"text-#{name}"}
                name="note"
                value={@state.drafts[name] || @state.notes[name]}
              />
              <Atoms.button type="submit">Save note</Atoms.button>
            </Layouts.cluster>
            <p :if={Map.has_key?(@state.notes, name)} role="status">
              Saved for {name}: {@state.notes[name]}
            </p>
          </form>
        </Molecules.table_detail>
      </tbody>
    </Molecules.table_frame>
    """
  end
end
