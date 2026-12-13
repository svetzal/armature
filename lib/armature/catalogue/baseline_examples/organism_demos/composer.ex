defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.Composer do
  @moduledoc false
  # A message box that refuses commands and empties once a message is taken.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Components.Layouts
  alias Armature.Components.Molecules
  alias Armature.Components.Organisms

  @impl true
  def examples do
    %{
      composer: %{
        description:
          "Enter sends and Shift+Enter starts a new line; Enter does nothing while the message is only spaces. A message that starts with a slash is refused and keeps its words. A reply on its way disables Send, and Enter then does nothing. Once a message is taken the box empties, ready for the next.",
        render: &composer_demo/1
      }
    }
  end

  @impl true
  def init do
    %{
      compose_form: to_form(%{"text" => ""}, as: :compose),
      composed: [],
      compose_waiting: false
    }
  end

  @impl true
  def events, do: ~w(example:compose-change example:compose-send example:compose-wait)

  @impl true
  def handle_event("example:compose-change", %{"compose" => params}, state),
    do: %{state | compose_form: to_form(params, as: :compose)}

  def handle_event("example:compose-send", %{"compose" => %{"text" => text} = params}, state) do
    cond do
      String.trim(text) == "" ->
        state

      String.starts_with?(text, "/") ->
        errors = [text: {"Commands are not available here. Write the message as words.", []}]
        %{state | compose_form: to_form(params, as: :compose, errors: errors)}

      true ->
        %{
          state
          | composed: state.composed ++ [text],
            compose_form: to_form(%{"text" => ""}, as: :compose)
        }
    end
  end

  def handle_event("example:compose-wait", _params, state),
    do: %{state | compose_waiting: !state.compose_waiting}

  def handle_event(_event, _params, state), do: state

  attr(:state, :map, required: true)

  defp composer_demo(assigns) do
    ~H"""
    <Layouts.stack>
      <Layouts.stack :if={@state.composed != []} id="example-composed">
        <Molecules.message
          :for={{text, number} <- Enum.with_index(@state.composed, 1)}
          id={"example-composed-#{number}"}
          side="end"
          from="You"
          body={text}
        />
      </Layouts.stack>
      <.form
        for={@state.compose_form}
        id="example-compose-form"
        phx-change="example:compose-change"
        phx-submit="example:compose-send"
      >
        <Organisms.composer
          field={@state.compose_form[:text]}
          label="Message to Ada Lovelace"
          send_disabled={@state.compose_waiting}
          rows="3"
        />
      </.form>
      <Molecules.field
        id="example-compose-waiting"
        name="waiting"
        type="switch"
        label="A reply is on its way"
        checked={@state.compose_waiting}
        phx-click="example:compose-wait"
      />
    </Layouts.stack>
    """
  end
end
