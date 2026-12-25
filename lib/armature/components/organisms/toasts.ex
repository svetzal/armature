defmodule Armature.Components.Organisms.Toasts do
  @moduledoc false
  # The toasts that show flash messages and a lost connection.
  # `Armature.Components.Organisms` declares the contract.
  use Phoenix.Component

  alias Armature.Components.Molecules
  alias Phoenix.LiveView.JS

  def toast_group(assigns) do
    ~H"""
    <div
      id={@id}
      class={["armature-toasts"]}
      phx-hook="ArmatureToasts"
      data-armature-timeout={@timeout}
      data-armature-clear-event={@clear_event}
    >
      <div id={"#{@id}-alerts"} class={["armature-toast-region"]} role="alert">
        <div
          id={"#{@id}-connection"}
          class={["armature-toast"]}
          hidden
          phx-disconnected={
            JS.remove_attribute("hidden",
              to: ".phx-client-error ##{@id}-connection, .phx-server-error ##{@id}-connection"
            )
          }
          phx-connected={JS.set_attribute({"hidden", ""}, to: "##{@id}-connection")}
        >
          <Molecules.notice id={"#{@id}-connection-notice"} tone="warning" title={@connection_title}>
            {@connection_label}
          </Molecules.notice>
        </div>
        <.toast
          :for={kind <- ~w(error)}
          :if={message = Phoenix.Flash.get(@flash, kind)}
          group={@id}
          kind={kind}
          message={message}
          clear_event={@clear_event}
          dismiss_label={@dismiss_label}
        />
      </div>
      <div id={"#{@id}-statuses"} class={["armature-toast-region"]} role="status">
        <.toast
          :for={kind <- ~w(warning success info)}
          :if={message = Phoenix.Flash.get(@flash, kind)}
          group={@id}
          kind={kind}
          message={message}
          clear_event={@clear_event}
          dismiss_label={@dismiss_label}
        />
      </div>
    </div>
    """
  end

  attr(:group, :string, required: true)
  attr(:kind, :string, required: true)
  attr(:message, :string, required: true)
  attr(:clear_event, :string, required: true)
  attr(:dismiss_label, :string, required: true)

  defp toast(assigns) do
    assigns = assign(assigns, :toast_id, "#{assigns.group}-#{assigns.kind}")

    ~H"""
    <div
      id={@toast_id}
      class={["armature-toast"]}
      data-armature-toast={@kind}
      data-armature-sticky={@kind == "error"}
    >
      <Molecules.notice id={"#{@toast_id}-notice"} tone={toast_tone(@kind)}>
        {@message}
      </Molecules.notice>
      <Molecules.icon_button
        id={"#{@toast_id}-dismiss"}
        icon="x"
        label={@dismiss_label}
        phx-click={JS.push(@clear_event, value: %{key: @kind}) |> JS.hide(to: "##{@toast_id}")}
      />
    </div>
    """
  end

  defp toast_tone("info"), do: "neutral"
  defp toast_tone(kind), do: kind
end
