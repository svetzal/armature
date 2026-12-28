defmodule Armature.Components.Molecules.Fields do
  @moduledoc false
  # The labelled form fields: one control, or a group of radios.
  # `Armature.Components.Molecules` declares the contract.
  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.FieldBinding
  alias Armature.Components.FieldMessages

  def field(assigns) do
    assigns = prepare_field(assigns, "field")

    ~H"""
    <div class={["armature-field"]}>
      <Atoms.label :if={@type not in ~w(checkbox switch range)} for={@id}>{@label}</Atoms.label>
      <%= case @type do %>
        <% "select" -> %>
          <Atoms.select
            id={@id}
            name={@name}
            value={@value}
            options={@options}
            prompt={@prompt}
            multiple={@multiple}
            {@control_rest}
          />
        <% "textarea" -> %>
          <Atoms.textarea id={@id} name={@name} value={@value} {@control_rest} />
        <% "range" -> %>
          <% slider = slider(@value, @control_rest) %>
          <div class={["armature-slider-label-row"]}>
            <Atoms.label for={@id}>{@label}</Atoms.label>
            <span id={@id <> "-value"} class={["armature-slider-value"]} aria-hidden="true">
              {slider.value}{@unit}
            </span>
          </div>
          <div
            id={@id <> "-slider"}
            class={["armature-slider", "armature-slider-at-#{slider.share}"]}
            phx-hook="ArmatureSlider"
            data-unit={@unit}
          >
            <div class={["armature-slider-track"]} aria-hidden="true">
              <div class={["armature-slider-fill"]}></div>
            </div>
            <Atoms.input
              id={@id}
              name={@name}
              value={slider.value}
              type="range"
              aria-valuetext={"#{slider.value}#{@unit}"}
              {@control_rest}
            />
          </div>
        <% type when type in ~w(checkbox switch) -> %>
          <%!-- A checkbox or switch sits before its label, and the row is the touch
               target. An unchecked box submits nothing; the hidden input sends "false". --%>
          <div class={["armature-check", type == "switch" && "armature-switch"]}>
            <input
              type="hidden"
              name={@name}
              value="false"
              disabled={@control_rest[:disabled]}
              form={@control_rest[:form]}
            />
            <Atoms.input
              id={@id}
              name={@name}
              value="true"
              type="checkbox"
              role={type == "switch" && "switch"}
              checked={@checked}
              {@control_rest}
            />
            <Atoms.label for={@id}>{@label}</Atoms.label>
          </div>
        <% _ -> %>
          <Atoms.input
            :if={@trailing == []}
            id={@id}
            name={@name}
            value={@value}
            type={@type}
            {@control_rest}
          />
          <div :if={@trailing != []} class={["armature-control-row"]}>
            <Atoms.input id={@id} name={@name} value={@value} type={@type} {@control_rest} />
            {render_slot(@trailing)}
          </div>
      <% end %>
      <FieldMessages.field_messages id={@id} hint={@hint} errors={@errors} />
    </div>
    """
  end

  def radio_group(assigns) do
    assigns = prepare_field(assigns, "radio_group")

    assigns =
      assign(assigns,
        radios: radio_options(assigns.id, assigns.options, assigns.value),
        group_rest: Map.take(assigns.control_rest, [:"aria-describedby", :disabled]),
        radio_rest: Map.drop(assigns.control_rest, [:"aria-describedby", :disabled])
      )

    ~H"""
    <fieldset
      id={@id}
      class={[
        "armature-field",
        "armature-radio-group",
        @layout == "cards" && "armature-radio-cards"
      ]}
      {@group_rest}
    >
      <legend class={["armature-label"]}>{@label}</legend>
      <div
        :for={radio <- @radios}
        class={["armature-check", @layout == "cards" && "armature-radio-card"]}
      >
        <Atoms.input
          id={radio.id}
          name={@name}
          value={radio.value}
          type="radio"
          checked={radio.checked}
          disabled={radio.disabled}
          aria-describedby={radio.description && radio.id <> "-description"}
          {@radio_rest}
        />
        <Atoms.label for={radio.id}>{radio.label}</Atoms.label>
        <p
          :if={radio.description}
          id={radio.id <> "-description"}
          class={["armature-radio-description"]}
        >
          {radio.description}
        </p>
      </div>
      <FieldMessages.field_messages id={@id} hint={@hint} errors={@errors} />
    </fieldset>
    """
  end

  defp prepare_field(assigns, component) do
    assigns = FieldBinding.resolve(assigns, component)

    descriptions =
      FieldBinding.descriptions(
        assigns.id,
        assigns.hint,
        assigns.errors,
        assigns.rest[:"aria-describedby"]
      )

    rest =
      assigns.rest
      |> Map.delete(:"aria-invalid")
      |> Map.delete(:checked)
      |> Map.put(:"aria-describedby", descriptions)
      |> Map.put(:"aria-invalid", if(assigns.errors != [], do: "true", else: nil))

    # A caller's explicit `checked` wins; otherwise the bound value decides.
    checked =
      Map.get_lazy(assigns.rest, :checked, fn ->
        Phoenix.HTML.Form.normalize_value("checkbox", assigns.value)
      end)

    assign(assigns, control_rest: rest, checked: checked)
  end

  # A slider's value as the native input settles it, and the whole
  # percentage of the range it fills. With no value the native input sits in
  # the middle of the range, on a step. The browser settles the value again
  # under ArmatureSlider; Armature.HookCases, in test/support, holds both to
  # the same cases.
  defp slider(value, rest) do
    min = slider_number(rest[:min], 0)
    max = rest[:max] |> slider_number(100) |> max(min)

    value =
      value
      |> slider_number(min + (max - min) / 2)
      |> max(min)
      |> min(max)
      |> slider_snap(min, max, slider_step(rest[:step]))
      |> slider_round()

    share = if max > min, do: round((value - min) / (max - min) * 100), else: 0
    %{value: slider_words(value), share: share}
  end

  # The nearest step counted from the minimum, a tie going up, and never past
  # the last step that fits.
  defp slider_snap(value, _min, _max, :any), do: value

  defp slider_snap(value, min, max, step) do
    last = floor(slider_steps(min, max, step))
    nearest = floor(slider_steps(min, value, step) + 0.5)
    min + min(nearest, last) * step
  end

  # Rounded, so float noise in the division never costs or adds a step.
  defp slider_steps(min, value, step), do: Float.round((value - min) / step, 9)

  # step="any" allows every value. A step that is not a positive number is 1.
  defp slider_step(step) do
    if String.downcase(to_string(step)) == "any" do
      :any
    else
      number = slider_number(step, 1)
      if number > 0, do: number, else: 1
    end
  end

  defp slider_round(number), do: Float.round(number / 1, 12)

  defp slider_number(number, _default) when is_number(number), do: number

  defp slider_number(text, default) when is_binary(text) do
    case Float.parse(text) do
      {number, ""} -> number
      _ -> default
    end
  end

  defp slider_number(_value, default), do: default

  defp slider_words(number) when number == trunc(number), do: Integer.to_string(trunc(number))

  # Never in scientific notation, as Float.to_string/1 writes a tiny number.
  defp slider_words(number), do: :erlang.float_to_binary(number, [:compact, decimals: 12])

  defp radio_options(id, options, value) do
    options
    |> Enum.map(&radio_option/1)
    |> Enum.with_index(fn option, index ->
      Map.merge(option, %{
        id: "#{id}-#{index}",
        checked: value != nil and to_string(option.value) == to_string(value)
      })
    end)
  end

  defp radio_option({label, value}),
    do: %{label: label, value: value, disabled: false, description: nil}

  defp radio_option(option) when is_list(option),
    do: %{
      label: Keyword.fetch!(option, :key),
      value: Keyword.fetch!(option, :value),
      disabled: Keyword.get(option, :disabled, false),
      description: Keyword.get(option, :description)
    }
end
