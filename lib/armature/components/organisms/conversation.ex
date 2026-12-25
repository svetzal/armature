defmodule Armature.Components.Organisms.Conversation do
  @moduledoc false
  # The conversation log and its composer.
  # `Armature.Components.Organisms` declares the contract.
  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.FieldBinding
  alias Armature.Components.Molecules
  alias Phoenix.LiveView.JS

  def conversation(assigns) do
    stream? = match?(%Phoenix.LiveView.LiveStream{}, assigns.messages)

    assigns =
      assign(assigns,
        stream?: stream?,
        row_id: if(stream?, do: fn {id, _item} -> id end, else: assigns.row_id),
        row_item: if(stream?, do: fn {_id, item} -> item end, else: & &1)
      )

    ~H"""
    <div
      id={@id}
      class={["armature-conversation"]}
      phx-hook="ArmatureConversation"
      data-jump-text={@jump_text}
      data-new-message-text={@new_message_text}
      data-new-messages-text={@new_messages_text}
    >
      <div
        id={@id <> "-log"}
        class={["armature-conversation-log"]}
        role="log"
        aria-label={@label}
        tabindex="0"
        phx-update={@stream? && "stream"}
        {@rest}
      >
        <p id={@id <> "-empty"} class={["armature-conversation-empty"]}>{@empty_text}</p>
        <div
          :for={row <- @messages}
          id={@row_id && @row_id.(row)}
          class={["armature-conversation-row"]}
        >
          {render_slot(@inner_block, @row_item.(row))}
        </div>
      </div>
      <div
        id={@id <> "-jump-bar"}
        class={["armature-conversation-jump"]}
        hidden
        phx-mounted={JS.ignore_attributes(["hidden"])}
      >
        <Atoms.button id={@id <> "-jump"} variant="secondary">
          <Atoms.icon name="arrow-down" />
          <span id={@id <> "-jump-words"} phx-update="ignore">{@jump_text}</span>
        </Atoms.button>
      </div>
    </div>
    """
  end

  def composer(assigns) do
    assigns = FieldBinding.resolve(assigns, "composer")

    ~H"""
    <div class={["armature-composer"]}>
      <Molecules.field
        id={@id}
        name={@name}
        value={@value}
        type="textarea"
        label={@label}
        hint={@hint_text}
        errors={@errors}
        phx-hook="ArmatureComposer"
        {@rest}
      />
      <div class={["armature-composer-actions"]}>
        <Atoms.button id={@id <> "-send"} type="submit" disabled={@send_disabled}>
          {@send_text}
        </Atoms.button>
      </div>
    </div>
    """
  end
end
