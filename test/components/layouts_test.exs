defmodule Armature.Components.LayoutsTest do
  use Armature.ComponentsCase, async: true
  alias Armature.Components.Layouts

  describe "layouts" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Layouts.stack id="stack">
            <p>First</p><p>Second</p>
          </Layouts.stack>
          <Layouts.cluster id="cluster">
            <p>First</p><p>Second</p>
          </Layouts.cluster>
          <Layouts.grid id="grid">
            <p>First</p><p>Second</p>
          </Layouts.grid>
          <Layouts.split id="split">
            <p>First</p><:secondary>
              <p>Second</p>
            </:secondary>
          </Layouts.split>
          """
        end)

      %{doc: doc}
    end

    test "every layout preserves content order", %{doc: doc} do
      for name <- ~w(stack cluster grid split) do
        assert present?(doc, "div##{name}.armature-#{name}")

        assert doc
               |> LazyHTML.query("##{name} p")
               |> LazyHTML.to_tree()
               |> Enum.map(fn {_, _, [content]} -> content end) == ["First", "Second"]
      end
    end

    test "layouts add no semantic roles", %{doc: doc} do
      refute present?(doc, "[role], aside, section, main")
    end
  end

  describe "split with a separator" do
    defp resizable(assigns) do
      document(fn _ ->
        ~H"""
        <Layouts.split
          id="panes"
          resize_event={@resize_event}
          separator_label={@separator_label}
          value={@value}
          min={@min}
          max={@max}
        >
          <p>First</p><:secondary>
            <p>Second</p>
          </:secondary>
        </Layouts.split>
        """
      end)
    end

    defp resizable_attrs(overrides),
      do:
        Map.merge(
          %{
            resize_event: "resize",
            separator_label: "Resize the list",
            value: 40,
            min: 20,
            max: 80
          },
          overrides
        )

    test "a split has no separator unless it reports a resize event" do
      doc =
        document(fn assigns ->
          ~H"""
          <Layouts.split id="plain">
            <p>First</p><:secondary>
              <p>Second</p>
            </:secondary>
          </Layouts.split>
          """
        end)

      refute present?(doc, "[role=separator]")
      refute present?(doc, "#plain[phx-hook]")
    end

    test "the separator sits between the regions and names its value, range and primary region" do
      doc = resizable(resizable_attrs(%{}))

      assert present?(
               doc,
               "#panes.armature-split.armature-split-resizable.armature-split-at-40[phx-hook=ArmatureSplitter][data-resize-event=resize][data-step='5']"
             )

      assert present?(
               doc,
               "#panes > #panes-primary + #panes-separator[role=separator][tabindex='0'][aria-orientation=vertical][aria-label='Resize the list'][aria-controls=panes-primary][aria-valuenow='40'][aria-valuemin='20'][aria-valuemax='80'] + div"
             )

      assert text(doc, "#panes-primary") == "First"
    end

    test "a value outside the range renders at the nearest end" do
      assert present?(
               resizable(resizable_attrs(%{value: 95})),
               "#panes.armature-split-at-80 [aria-valuenow='80']"
             )

      assert present?(
               resizable(resizable_attrs(%{value: 5})),
               "#panes.armature-split-at-20 [aria-valuenow='20']"
             )
    end

    test "a separator needs an id" do
      assert_raise ArgumentError, ~r/needs an id/, fn ->
        document(fn assigns ->
          ~H"""
          <Layouts.split resize_event="resize" separator_label="Resize the list">
            <p>First</p><:secondary>
              <p>Second</p>
            </:secondary>
          </Layouts.split>
          """
        end)
      end
    end

    test "a separator needs a label and a range within 0 to 100" do
      assert_raise ArgumentError, ~r/separator_label/, fn ->
        resizable(resizable_attrs(%{separator_label: nil}))
      end

      assert_raise ArgumentError, ~r/min <= max/, fn ->
        resizable(resizable_attrs(%{min: 60, max: 40}))
      end
    end
  end
end
