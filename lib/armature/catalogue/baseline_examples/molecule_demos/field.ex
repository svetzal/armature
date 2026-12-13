defmodule Armature.Catalogue.BaselineExamples.MoleculeDemos.Field do
  @moduledoc false
  # Every kind of field: a form that validates, a switch that applies at once and
  # sliders.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.Layouts
  alias Armature.Components.Molecules

  @impl true
  def examples do
    %{
      field: %{
        description:
          "Hint, validation, select, textarea, checkbox and disabled controls. Submit an empty name to see an error. The switch applies at once. The sliders move with Right and Up, Left and Down, Page Up and Page Down by a tenth, and Home and End; a distance past 40 km shows an error.",
        render: &field_demo/1
      }
    }
  end

  @impl true
  def init do
    %{
      form: to_form(%{"name" => "", "accepted" => false}, as: :sample),
      saved: false,
      updates: false,
      brightness: "40",
      distance: "12"
    }
  end

  @impl true
  def events, do: ~w(example:validate example:save example:updates example:sliders)

  @impl true
  def handle_event(event, %{"sample" => params}, state)
      when event in ~w(example:validate example:save) do
    errors =
      if String.trim(params["name"] || "") == "", do: [name: {"Enter a name.", []}], else: []

    %{
      state
      | form: to_form(params, as: :sample, errors: errors),
        saved: event == "example:save" && errors == []
    }
  end

  def handle_event("example:updates", %{"updates" => updates}, state),
    do: %{state | updates: updates == "true"}

  def handle_event(
        "example:sliders",
        %{"brightness" => brightness, "distance" => distance},
        state
      ),
      do: %{state | brightness: brightness, distance: distance}

  def handle_event(_event, _params, state), do: state

  attr(:state, :map, required: true)

  defp field_demo(assigns) do
    ~H"""
    <.form
      for={@state.form}
      id="sample-form"
      phx-change="example:validate"
      phx-submit="example:save"
    >
      <Layouts.stack>
        <Molecules.field field={@state.form[:name]} label="Name" hint="The name people will see." />
        <Molecules.field
          field={@state.form[:size]}
          type="select"
          label="Size"
          prompt="Choose a size"
          options={[{"Small", "s"}, {"Large", "l"}]}
        />
        <Molecules.field field={@state.form[:notes]} type="textarea" label="Notes" />
        <Molecules.field field={@state.form[:accepted]} type="checkbox" label="Accept terms" />
        <Molecules.field
          id="example-error"
          label="Invalid example"
          value=""
          errors={["Enter a value."]}
        />
        <Molecules.field id="example-disabled" label="Disabled example" value="Fixed" disabled />
        <Molecules.field
          id="example-checkbox-disabled"
          name="remembered"
          type="checkbox"
          label="Remember this device"
          checked
          disabled
        />
        <Atoms.button type="submit">Save</Atoms.button>
        <Molecules.notice :if={@state.saved} id="example-saved" tone="success" result>
          Saved for this preview.
        </Molecules.notice>
      </Layouts.stack>
    </.form>
    <.form for={%{}} id="example-settings" phx-change="example:updates">
      <Layouts.stack>
        <Molecules.field
          id="example-updates"
          name="updates"
          type="switch"
          label="Email me updates"
          hint="Applies at once."
          checked={@state.updates}
        />
        <Molecules.field
          id="example-switch-disabled"
          name="locked"
          type="switch"
          label="Locked setting"
          checked
          disabled
        />
        <p role="status">Email updates are {if @state.updates, do: "on", else: "off"}.</p>
      </Layouts.stack>
    </.form>
    <.form for={%{}} id="example-sliders" phx-change="example:sliders">
      <Layouts.stack>
        <Molecules.field
          id="example-brightness"
          name="brightness"
          type="range"
          label="Brightness"
          unit="%"
          step="5"
          hint="Applies to every screen."
          value={@state.brightness}
        />
        <Molecules.field
          id="example-distance"
          name="distance"
          type="range"
          label="Search distance"
          unit=" km"
          min="0"
          max="50"
          value={@state.distance}
          errors={distance_errors(@state.distance)}
        />
        <Molecules.field
          id="example-volume"
          name="volume"
          type="range"
          label="Volume"
          unit="%"
          value="70"
          disabled
        />
        <p id="example-sliders-received">
          The server has brightness {@state.brightness}% and distance {@state.distance} km.
        </p>
      </Layouts.stack>
    </.form>
    """
  end

  defp distance_errors(distance) do
    case Integer.parse(distance) do
      {km, ""} when km > 40 -> ["Choose 40 km or less."]
      _ -> []
    end
  end
end
