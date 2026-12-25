defmodule Armature.Components.Molecules.Message do
  @moduledoc false
  # One message of a conversation.
  # `Armature.Components.Molecules` declares the contract.
  use Phoenix.Component

  alias Armature.Components.Atoms

  def message(%{side: "center"} = assigns) do
    ~H"""
    <%!-- phx-no-format: the words keep their own line breaks and gain none --%>
    <p class={["armature-message", "armature-message-center"]} {@rest} phx-no-format>{@body || render_slot(@inner_block)}</p>
    """
  end

  def message(assigns) do
    check_message!(assigns)

    ~H"""
    <article class={["armature-message", "armature-message-#{@side}"]} {@rest}>
      <p class={["armature-message-byline"]}>
        <span class={["armature-message-from"]}>{@from}</span>
        <Atoms.timestamp :if={@datetime} at={@datetime} class="armature-message-time">
          {@time}
        </Atoms.timestamp>
      </p>
      <%!-- phx-no-format: the words keep their own line breaks and gain none --%>
      <div class={["armature-message-words"]} phx-no-format>{@body || render_slot(@inner_block)}</div>
      <p
        :if={@status}
        class={[
          "armature-message-status",
          @status_tone == "error" && "armature-message-status-error"
        ]}
      >
        {@status}
      </p>
      <div :for={note <- @note} class={["armature-message-note"]}>{render_slot(note)}</div>
    </article>
    """
  end

  defp check_message!(%{from: from}) when from in [nil, ""],
    do: raise(ArgumentError, "a start or end message needs `from`, the speaker in words")

  defp check_message!(%{time: time, datetime: datetime})
       when is_nil(time) != is_nil(datetime),
       do: raise(ArgumentError, "message takes `time` and `datetime` together")

  defp check_message!(_assigns), do: :ok
end
