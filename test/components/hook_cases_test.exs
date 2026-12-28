defmodule Armature.Components.HookCasesTest do
  # The server's side of the rules it shares with the browser hooks.
  # test/browser/hook-cases.spec.js holds the hooks to the same cases.
  use Armature.ComponentsCase, async: true

  alias Armature.Components.Atoms
  alias Armature.Components.Molecules
  alias Armature.HookCases

  describe "relative timestamp words" do
    for %{name: name, words: words} = relative <- HookCases.relative() do
      @relative relative

      test "#{name} reads #{inspect(words)}" do
        doc =
          document(
            fn assigns -> ~H|<Atoms.timestamp id="t" at={@at} relative now={@now} />| end,
            @relative
          )

        assert text(doc, "#t .armature-timestamp-relative") == @relative.words
      end
    end
  end

  describe "slider value" do
    for %{name: name, value: value} = slider <- HookCases.sliders() do
      @slider slider

      test "#{name} settles on #{value}" do
        assert settled(@slider) == %{
                 value: @slider.value,
                 words: @slider.value <> "%",
                 value_text: @slider.value <> "%",
                 class: "armature-slider armature-slider-at-#{@slider.share}"
               }
      end
    end
  end

  defp settled(slider) do
    doc =
      document(
        fn assigns ->
          ~H"""
          <Molecules.field
            id="level"
            name="level"
            type="range"
            label="Level"
            unit="%"
            value={@given}
            min={@min}
            max={@max}
            step={@step}
          />
          """
        end,
        slider
      )

    %{
      value: attribute(doc, "#level", "value"),
      words: text(doc, "#level-value"),
      value_text: attribute(doc, "#level", "aria-valuetext"),
      class: attribute(doc, "#level-slider", "class")
    }
  end
end
