defmodule Armature.Components.Organisms.Dialogs do
  @moduledoc false
  # The dialog and the sheet, which share one frame.
  # `Armature.Components.Organisms` declares the contract.
  use Phoenix.Component

  alias Armature.Components.Molecules
  alias Phoenix.LiveView.JS

  def dialog(assigns) do
    ~H"""
    <.dialog_frame {assigns} sheet={false} modal={true} />
    """
  end

  def sheet(assigns) do
    ~H"""
    <.dialog_frame {assigns} sheet={true} />
    """
  end

  defp dialog_frame(assigns) do
    ~H"""
    <dialog
      id={@id}
      class={["armature-dialog", @sheet && "armature-sheet"]}
      aria-labelledby={"#{@id}-title"}
      data-armature-open={to_string(@open)}
      data-armature-modal={to_string(@modal)}
      data-armature-initial-focus={@initial_focus}
      data-armature-return-focus={@return_focus}
      phx-hook="ArmatureDialog"
      phx-mounted={JS.ignore_attributes(["open"])}
      {@rest}
    >
      <div class={["armature-dialog-header"]}>
        <h2 id={"#{@id}-title"} class={["armature-dialog-title"]}>{@title}</h2>
        <Molecules.icon_button
          id={"#{@id}-close"}
          icon="x"
          label={@close_label}
          phx-click={@on_close}
          data-armature-dismiss
        />
      </div>
      <div class={["armature-dialog-body"]}>{render_slot(@inner_block)}</div>
      <div :if={@actions != []} class={["armature-dialog-actions"]}>{render_slot(@actions)}</div>
    </dialog>
    """
  end
end
