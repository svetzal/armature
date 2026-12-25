defmodule Armature.Components.Molecules.Feedback do
  @moduledoc false
  # What tells people about a result, an absence or a choice to confirm.
  # `Armature.Components.Molecules` declares the contract.
  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Phoenix.LiveView.JS

  @notice_tones %{
    "success" => {"circle-check", "Success"},
    "warning" => {"triangle-alert", "Warning"},
    "error" => {"circle-alert", "Error"}
  }

  def notice(assigns) do
    {icon, words} = Map.get(@notice_tones, assigns.tone, {nil, nil})
    assigns = assign(assigns, icon: icon, tone_text: icon && (assigns.tone_text || words))

    ~H"""
    <div
      id={@id}
      class={["armature-notice", "armature-tone-#{@tone}"]}
      role={@result && if(@tone == "error", do: "alert", else: "status")}
      aria-atomic={@result && "true"}
    >
      <Atoms.icon :if={@icon} name={@icon} />
      <div class={["armature-notice-body"]}>
        <span :if={@tone_text} class={["armature-sr-only"]}>{@tone_text}</span>
        <p :if={@title} class={["armature-notice-title"]}>{@title}</p>
        <div>{render_slot(@inner_block)}</div>
        <div :if={@actions != []} class={["armature-notice-actions"]}>{render_slot(@actions)}</div>
      </div>
    </div>
    """
  end

  def empty_state(assigns) do
    ~H"""
    <div id={@id} class={["armature-empty-state"]} {@rest}>
      <p :if={@title} class={["armature-empty-state-title"]}>{@title}</p>
      <div class={["armature-empty-state-description"]}>{render_slot(@inner_block)}</div>
      <div :if={@actions != []} class={["armature-empty-state-actions"]}>{render_slot(@actions)}</div>
    </div>
    """
  end

  def confirm_dialog(assigns) do
    ~H"""
    <dialog
      id={@id}
      class={["armature-dialog"]}
      role="alertdialog"
      aria-labelledby={"#{@id}-title"}
      aria-describedby={"#{@id}-description"}
      data-armature-open={to_string(@open)}
      data-armature-return-focus={@return_focus}
      phx-hook="ArmatureDialog"
      phx-mounted={JS.ignore_attributes(["open"])}
    >
      <h2 id={"#{@id}-title"} class={["armature-dialog-title"]}>{@title}</h2>
      <div id={"#{@id}-description"} class={["armature-dialog-description"]}>
        {render_slot(@inner_block)}
      </div>
      <div class={["armature-dialog-actions"]}>
        <Atoms.button
          id={"#{@id}-cancel"}
          variant="secondary"
          phx-click={@on_cancel}
          data-armature-dismiss
        >
          {@cancel_label}
        </Atoms.button>
        <Atoms.button id={"#{@id}-confirm"} tone={@tone} phx-click={@on_confirm}>
          {@confirm_label}
        </Atoms.button>
      </div>
    </dialog>
    """
  end
end
