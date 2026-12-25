defmodule Armature.Components.Organisms.Combobox do
  @moduledoc false
  # The combobox and its suggestions.
  # `Armature.Components.Organisms` declares the contract.
  use Phoenix.Component

  alias Armature.Components.FieldBinding
  alias Armature.Components.Molecules
  alias Phoenix.LiveView.JS

  def combobox(assigns) do
    assigns = FieldBinding.resolve(assigns, "combobox")
    count = length(assigns.options)

    assigns =
      assign(assigns,
        chosen?: assigns.value not in [nil, ""],
        options: Enum.with_index(assigns.options, &combobox_option/2),
        results: combobox_results(count, assigns)
      )

    ~H"""
    <div
      id={@id <> "-combobox"}
      class={["armature-combobox"]}
      phx-hook="ArmatureCombobox"
      data-search-event={@search_event}
      data-selected-label={@selected_label}
      data-results={@results}
    >
      <Molecules.field
        id={@id}
        value={@selected_label}
        label={@label}
        hint={@hint}
        errors={@errors}
        role="combobox"
        aria-autocomplete="list"
        aria-expanded="false"
        aria-controls={@id <> "-listbox"}
        autocomplete="off"
        phx-mounted={JS.ignore_attributes(["aria-expanded", "aria-activedescendant"])}
        {@rest}
      >
        <:trailing>
          <Molecules.icon_button
            id={@id <> "-clear"}
            icon="x"
            label={@clear_label}
            tabindex="-1"
            hidden={!@chosen? && @selected_label in [nil, ""]}
            phx-mounted={JS.ignore_attributes(["hidden"])}
          />
          <input type="hidden" id={@id <> "-value"} name={@name} value={@value || ""} />
          <div
            id={@id <> "-popup"}
            class={["armature-combobox-popup"]}
            popover="manual"
            phx-mounted={JS.ignore_attributes(["style"])}
          >
            <ul id={@id <> "-listbox"} role="listbox" aria-label={@label}>
              <li
                :for={option <- @options}
                id={"#{@id}-option-#{option.index}"}
                role="option"
                aria-selected="false"
                aria-describedby={option.detail && "#{@id}-option-#{option.index}-detail"}
                data-value={option.value}
                data-label={option.label}
              >
                <span>{option.label}</span>
                <span
                  :if={option.detail}
                  id={"#{@id}-option-#{option.index}-detail"}
                  class={["armature-combobox-detail"]}
                >
                  {option.detail}
                </span>
              </li>
            </ul>
            <p :if={@options == []} class={["armature-combobox-empty"]}>{@no_matches_text}</p>
          </div>
        </:trailing>
      </Molecules.field>
      <div id={@id <> "-status"} role="status" class={["armature-sr-only"]} phx-update="ignore"></div>
    </div>
    """
  end

  defp combobox_results(0, assigns), do: assigns.no_matches_text
  defp combobox_results(1, %{results_text: nil}), do: "1 result"
  defp combobox_results(count, %{results_text: nil}), do: "#{count} results"
  defp combobox_results(count, assigns), do: assigns.results_text.(count)

  defp combobox_option({label, value}, index), do: combobox_option({label, value, nil}, index)

  defp combobox_option({label, value, detail}, index),
    do: %{label: label, value: value, detail: detail, index: index}
end
