defmodule Armature.Catalogue.BaselineExamples.MoleculeDemos.Identifier do
  @moduledoc false
  # Identifiers, with a record that is replaced by the next.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.Layouts
  alias Armature.Components.Molecules

  @impl true
  def examples do
    %{
      identifier: %{
        description:
          "A record ID inline, a commit SHA and a long address with copy buttons, each named for what it copies. A copy says Copied, or says it could not copy and selects the text; Next record redraws the example without clearing those words. The narrow column shows the address wrapping beside its button.",
        render: &identifier_demo/1
      }
    }
  end

  @impl true
  def init, do: %{identifier_record: 142}

  @impl true
  def events, do: ~w(example:next-record)

  @impl true
  def handle_event("example:next-record", _params, state),
    do: %{state | identifier_record: state.identifier_record + 1}

  def handle_event(_event, _params, state), do: state

  defp identifier_demo(assigns) do
    ~H"""
    <Layouts.stack>
      <div>
        Record
        <Molecules.identifier id="example-identifier-record" value={"R-#{@state.identifier_record}"} />
        was updated.
      </div>
      <div>
        Commit
        <Molecules.identifier
          id="example-identifier-sha"
          value="9f2c4e1a7b3d5f60812a4c6e8b0d2f4a6c8e0b1d"
          copy
          label="commit SHA"
        />
      </div>
      <div style="max-inline-size: var(--armature-search-width);">
        <Molecules.identifier
          id="example-identifier-address"
          value="storage-account-7f3a.region-north.example.com/archive/2026/09/26"
          copy
          label="archive address"
        />
      </div>
      <Layouts.cluster>
        <Atoms.button id="example-identifier-next" variant="secondary" phx-click="example:next-record">
          Next record
        </Atoms.button>
      </Layouts.cluster>
    </Layouts.stack>
    """
  end
end
