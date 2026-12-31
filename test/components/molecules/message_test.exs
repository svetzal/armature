defmodule Armature.Components.Molecules.MessageTest do
  use Armature.ComponentsCase, async: true
  alias Armature.Components.Molecules

  describe "message" do
    test "a marker is a paragraph with no speaker" do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.message id="m" side="center" body="Today" />
          """
        end)

      assert present?(doc, "p#m.armature-message.armature-message-center")
      assert text(doc, "#m") == "Today"
      refute present?(doc, "article")
    end

    test "a start or end message without a speaker is an error" do
      for side <- ~w(start end), from <- [nil, ""] do
        assert_raise ArgumentError, ~r/needs `from`/, fn ->
          document(fn assigns ->
            assigns = assign(assigns, side: side, from: from)

            ~H"""
            <Molecules.message side={@side} from={@from} body="Hello" />
            """
          end)
        end
      end
    end

    for {given, missing, time, datetime} <- [
          {"time", "datetime", "10:42", nil},
          {"datetime", "time", nil, "2026-12-08T10:42:00Z"}
        ] do
      test "a #{given} without a #{missing} is an error" do
        assert_raise ArgumentError, ~r/together/, fn ->
          document(fn assigns ->
            assigns = assign(assigns, time: unquote(time), datetime: unquote(datetime))

            ~H"""
            <Molecules.message from="Ada" time={@time} datetime={@datetime} body="Hello" />
            """
          end)
        end
      end
    end
  end

  describe "a start message" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.message
            id="m"
            from="Ada"
            time="10:42"
            datetime="2026-12-08T10:42:00Z"
            body={Enum.join(["one", "two"], "\n")}
            status="Not sent"
            status_tone="error"
          >
            <:note><a href="#retry">Retry</a></:note>
          </Molecules.message>
          """
        end)

      %{doc: doc}
    end

    test "is an article", %{doc: doc} do
      assert present?(doc, "article#m.armature-message")
    end

    test "sits at the start", %{doc: doc} do
      assert present?(doc, "#m.armature-message-start")
    end

    test "reads its parts in order", %{doc: doc} do
      assert Enum.map(children(doc, "#m"), fn {_tag, attrs, _} ->
               attrs |> List.keyfind("class", 0) |> elem(1)
             end) == [
               "armature-message-byline",
               "armature-message-words",
               "armature-message-status armature-message-status-error",
               "armature-message-note"
             ]
    end

    test "names its speaker", %{doc: doc} do
      assert text(doc, "#m .armature-message-from") == "Ada"
    end

    test "shows its time", %{doc: doc} do
      assert text(doc, "#m time") == "10:42"
    end

    test "carries its moment in datetime", %{doc: doc} do
      assert attribute(doc, "#m time", "datetime") == "2026-12-08T10:42:00Z"
    end

    test "keeps the line breaks in its words", %{doc: doc} do
      assert text(doc, "#m .armature-message-words") == "one\ntwo"
    end

    test "shows its status", %{doc: doc} do
      assert text(doc, "#m .armature-message-status") == "Not sent"
    end

    test "gives its status the status tone", %{doc: doc} do
      assert present?(doc, "#m .armature-message-status.armature-message-status-error")
    end

    test "is not a live region", %{doc: doc} do
      refute present?(doc, "#m [aria-live], #m[aria-live], #m [role]")
    end
  end

  describe "an end message of words alone" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.message id="m" side="end" from="You">Thanks.</Molecules.message>
          """
        end)

      %{doc: doc}
    end

    test "is an article at the end", %{doc: doc} do
      assert present?(doc, "article#m.armature-message-end")
    end

    test "shows its words", %{doc: doc} do
      assert text(doc, "#m .armature-message-words") == "Thanks."
    end

    test "leaves out every part it was not given", %{doc: doc} do
      refute present?(doc, "#m time, #m .armature-message-status, #m .armature-message-note")
    end
  end
end
