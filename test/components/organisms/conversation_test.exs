defmodule Armature.Components.Organisms.ConversationTest do
  use Armature.ComponentsCase, async: true
  alias Armature.Components.Molecules
  alias Armature.Components.Organisms

  describe "composer on a form field" do
    setup do
      form = Phoenix.Component.to_form(%{"text" => "Hello"}, as: :compose)

      doc =
        document(fn assigns ->
          assigns = assign(assigns, :form, form)

          ~H"""
          <Organisms.composer field={@form[:text]} label="Message to Ada" maxlength="8000" />
          """
        end)

      %{doc: doc}
    end

    test "the text area is labelled by its label", %{doc: doc} do
      assert text(doc, ".armature-composer label[for=compose_text]") == "Message to Ada"
    end

    test "the text area takes its keyboard model from the composer hook", %{doc: doc} do
      assert attribute(doc, "textarea#compose_text", "phx-hook") == "ArmatureComposer"
    end

    test "the text area takes its name from the field", %{doc: doc} do
      assert attribute(doc, "textarea#compose_text", "name") == "compose[text]"
    end

    test "the text area shows the field's value", %{doc: doc} do
      assert text(doc, "textarea#compose_text") == "Hello"
    end

    test "the text area takes a maxlength", %{doc: doc} do
      assert attribute(doc, "textarea#compose_text", "maxlength") == "8000"
    end

    test "the text area is described by the keyboard hint", %{doc: doc} do
      assert attribute(doc, "textarea#compose_text", "aria-describedby") == "compose_text-hint"
      assert text(doc, "#compose_text-hint") == "Enter sends. Shift+Enter starts a new line."
    end

    test "the send button submits the form", %{doc: doc} do
      assert present?(
               doc,
               ".armature-composer-actions > button#compose_text-send[type=submit]:not([disabled])"
             )
    end

    test "the send button reads Send", %{doc: doc} do
      assert text(doc, "#compose_text-send") == "Send"
    end
  end

  describe "composer given its options" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.composer
            id="box"
            name="text"
            label="Message"
            hint_text="Entrée envoie."
            send_text="Envoyer"
            send_disabled
            errors={["Too long."]}
          />
          """
        end)

      %{doc: doc}
    end

    test "reads a supplied hint_text", %{doc: doc} do
      assert text(doc, "#box-hint") == "Entrée envoie."
    end

    test "the send button reads a supplied send_text", %{doc: doc} do
      assert text(doc, "#box-send") == "Envoyer"
    end

    test "send_disabled disables the send button", %{doc: doc} do
      assert present?(doc, "#box-send[disabled]")
    end

    test "is described by its hint before its errors", %{doc: doc} do
      assert attribute(doc, "#box", "aria-describedby") == "box-hint box-errors"
    end

    test "is invalid when it has errors", %{doc: doc} do
      assert attribute(doc, "#box", "aria-invalid") == "true"
    end
  end

  describe "composer" do
    test "needs an id when no form field is given" do
      assert_raise ArgumentError, ~r/composer requires an id/, fn ->
        document(fn assigns ->
          ~H"""
          <Organisms.composer name="text" label="Message" />
          """
        end)
      end
    end
  end

  describe "conversation with messages" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.conversation
            :let={message}
            id="chat"
            label="Messages"
            messages={[%{key: "a", text: "Hello"}, %{key: "b", text: "Hi"}]}
            row_id={&("chat-" <> &1.key)}
          >
            <Molecules.message from="Ada" body={message.text} />
          </Organisms.conversation>
          """
        end)

      %{doc: doc}
    end

    test "takes its behaviour from the conversation hook", %{doc: doc} do
      assert attribute(doc, "#chat", "phx-hook") == "ArmatureConversation"
    end

    test "is a focusable log named by its label", %{doc: doc} do
      assert attribute(doc, "#chat-log[role=log][tabindex='0']", "aria-label") == "Messages"
    end

    test "a list of messages needs no phx-update", %{doc: doc} do
      refute present?(doc, "#chat-log[phx-update]")
    end

    test "each message is in a row carrying its id", %{doc: doc} do
      assert present?(doc, "#chat-log > #chat-a.armature-conversation-row > article")
    end

    test "each row renders its message", %{doc: doc} do
      assert text(doc, "#chat-b article .armature-message-words") == "Hi"
    end

    test "the log carries its empty words while it has messages", %{doc: doc} do
      assert text(doc, "#chat-log > #chat-empty") == "Nothing has been said yet."
    end
  end

  describe "conversation given its own words" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.conversation
            :let={message}
            id="chat"
            label="Messages"
            messages={[]}
            empty_text="Rien encore."
            jump_text="Aller au plus récent"
            new_message_text="1 nouveau message"
            new_messages_text="%{count} nouveaux messages"
          >
            {message}
          </Organisms.conversation>
          """
        end)

      %{doc: doc}
    end

    test "the jump control is a hidden button", %{doc: doc} do
      assert present?(doc, "#chat > #chat-jump-bar[hidden] > button#chat-jump[type=button]")
    end

    test "the jump control is outside the log", %{doc: doc} do
      refute present?(doc, "#chat-log #chat-jump")
    end

    test "the jump control reads a supplied jump_text", %{doc: doc} do
      assert text(doc, "#chat-jump-words") == "Aller au plus récent"
    end

    test "carries a supplied jump_text to the hook", %{doc: doc} do
      assert attribute(doc, "#chat", "data-jump-text") == "Aller au plus récent"
    end

    test "carries a supplied new_message_text to the hook", %{doc: doc} do
      assert attribute(doc, "#chat", "data-new-message-text") == "1 nouveau message"
    end

    test "carries a supplied new_messages_text to the hook", %{doc: doc} do
      assert attribute(doc, "#chat", "data-new-messages-text") == "%{count} nouveaux messages"
    end

    test "an empty log reads a supplied empty_text", %{doc: doc} do
      assert text(doc, "#chat-empty") == "Rien encore."
    end
  end

  describe "conversation" do
    test "a stream fills the log through phx-update with the stream's ids" do
      socket =
        Phoenix.LiveView.stream(
          %Phoenix.LiveView.Socket{private: %{lifecycle: %Phoenix.LiveView.Lifecycle{}}},
          :messages,
          [%{id: 1, text: "Hello"}]
        )

      doc =
        document(fn assigns ->
          assigns = assign(assigns, :messages, socket.assigns.streams.messages)

          ~H"""
          <Organisms.conversation :let={message} id="chat" label="Messages" messages={@messages}>
            <Molecules.message from="Ada" body={message.text} />
          </Organisms.conversation>
          """
        end)

      assert attribute(doc, "#chat-log", "phx-update") == "stream"
      assert text(doc, "#chat-log > #messages-1 .armature-message-words") == "Hello"
    end

    test "show_newest dispatches the event the hook listens for to the conversation" do
      assert %Phoenix.LiveView.JS{
               ops: [["dispatch", %{event: "armature:show-newest", to: "#chat"}]]
             } =
               Organisms.show_newest("chat")

      assert %Phoenix.LiveView.JS{ops: [["push", _], ["dispatch", _]]} =
               "send" |> Phoenix.LiveView.JS.push() |> Organisms.show_newest("chat")
    end
  end
end
