defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.Conversation do
  @moduledoc false
  # A conversation that gains messages from either side, and an empty one.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.Layouts
  alias Armature.Components.Molecules
  alias Armature.Components.Organisms
  alias Phoenix.LiveView.JS

  @chat_replies [
    "The March invoice is ready.",
    "Northwind asked for the panel quote again.",
    "Thursday works for the review.",
    "I added the signed agreement to the folder.",
    "Can you check the April totals?\nThe second page looks short."
  ]

  @impl true
  def examples do
    %{
      conversation: %{
        description:
          "The log opens at the newest message and is one Tab stop; with focus on it, the arrows, Page Up, Page Down, Home and End scroll it. Receive a reply adds a message: at the newest it stays in view, and after scrolling back the jump control counts what arrived. Send a message always goes to the newest. Quiet has no messages yet.",
        render: &conversation_demo/1
      }
    }
  end

  @impl true
  def init do
    %{
      chat: Enum.map(1..12, &chat_message/1),
      chat_next: 13
    }
  end

  @impl true
  def events, do: ~w(example:chat-receive example:chat-send)

  @impl true
  def handle_event("example:chat-receive", _params, state), do: chat_add(state, :start)

  def handle_event("example:chat-send", _params, state), do: chat_add(state, :end)

  def handle_event(_event, _params, state), do: state

  defp chat_message(number) do
    side = if rem(number, 3) == 0, do: :end, else: :start
    chat_message(number, side)
  end

  defp chat_message(number, side) do
    minute = number |> rem(60) |> Integer.to_string() |> String.pad_leading(2, "0")

    %{
      key: "message-#{number}",
      number: number,
      side: Atom.to_string(side),
      from: if(side == :end, do: "You", else: "Ada Lovelace"),
      time: "10:#{minute}",
      datetime: "2026-12-08T10:#{minute}:00Z",
      body:
        if(side == :end,
          do: "Noted, thanks (message #{number}).",
          else: Enum.at(@chat_replies, rem(number, length(@chat_replies)))
        )
    }
  end

  defp chat_add(state, side),
    do: %{
      state
      | chat: state.chat ++ [chat_message(state.chat_next, side)],
        chat_next: state.chat_next + 1
    }

  attr(:state, :map, required: true)

  defp conversation_demo(assigns) do
    ~H"""
    <Layouts.stack>
      <Organisms.conversation
        :let={message}
        id="example-conversation"
        label="Messages with Ada Lovelace"
        messages={@state.chat}
        row_id={&("example-conversation-" <> &1.key)}
      >
        <Molecules.message
          id={"example-" <> message.key}
          side={message.side}
          from={message.from}
          time={message.time}
          datetime={message.datetime}
          body={message.body}
        />
      </Organisms.conversation>
      <Layouts.cluster>
        <Atoms.button
          id="example-chat-receive"
          variant="secondary"
          phx-click="example:chat-receive"
        >
          Receive a reply
        </Atoms.button>
        <Atoms.button
          id="example-chat-send"
          phx-click={JS.push("example:chat-send") |> Organisms.show_newest("example-conversation")}
        >
          Send a message
        </Atoms.button>
      </Layouts.cluster>
      <Organisms.conversation
        :let={message}
        id="example-quiet"
        label="Quiet"
        messages={[]}
      >
        {message}
      </Organisms.conversation>
    </Layouts.stack>
    """
  end
end
