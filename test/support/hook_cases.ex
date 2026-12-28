defmodule Armature.HookCases do
  @moduledoc false
  # The rules that the server render and a browser hook both apply, as cases.
  # Elixir and the browser cannot share code, so each side proves itself
  # against these: test/components/hook_cases_test.exs for the server, and
  # test/browser/hook-cases.spec.js for the hooks, through the /hook-cases
  # page of test/browser/server.exs.

  @now ~U[2026-09-26 12:00:00.000Z]

  @second 1_000
  @minute 60 * @second
  @hour 60 * @minute
  @day 24 * @hour

  @typedoc "A moment, the moment it is read at, and its words."
  @type relative :: %{
          name: String.t(),
          at: DateTime.t(),
          now: DateTime.t(),
          words: String.t()
        }

  @typedoc """
  What a slider is given, the value it settles on, and the whole percentage
  of its range that it fills. A limit, step or value of nil is not set.
  """
  @type slider :: %{
          name: String.t(),
          min: String.t() | nil,
          max: String.t() | nil,
          step: String.t() | nil,
          given: String.t() | nil,
          value: String.t(),
          share: 0..100
        }

  @doc "Relative words, by how many milliseconds the moment is before now."
  @spec relative() :: [relative()]
  def relative do
    for {before, words} <- [
          {0, "just now"},
          {59 * @second, "just now"},
          {59_500, "just now"},
          {59_999, "just now"},
          {@minute, "1 minute ago"},
          {119_500, "1 minute ago"},
          {2 * @minute, "2 minutes ago"},
          {3_599 * @second, "59 minutes ago"},
          {3_599_500, "59 minutes ago"},
          {@hour, "1 hour ago"},
          {2 * @hour, "2 hours ago"},
          {86_399 * @second, "23 hours ago"},
          {86_399_500, "23 hours ago"},
          {@day, "1 day ago"},
          {400 * @day, "400 days ago"},
          {-59 * @second, "just now"},
          {-59_500, "just now"},
          {-59_999, "just now"},
          {-@minute, "in 1 minute"},
          {-119_500, "in 1 minute"},
          {-3_599_500, "in 59 minutes"},
          {-@hour, "in 1 hour"},
          {-2 * @hour, "in 2 hours"},
          {-86_399_500, "in 23 hours"},
          {-@day, "in 1 day"},
          {-2 * @day, "in 2 days"}
        ] do
      %{
        name: "#{before} ms before now",
        at: DateTime.add(@now, -before, :millisecond),
        now: @now,
        words: words
      }
    end
  end

  @doc "Slider values, as a native range input settles them."
  @spec sliders() :: [slider()]
  def sliders do
    for {name, {min, max, step, given}, {value, share}} <- [
          {"a value on a step", {"0", "100", "5", "40"}, {"40", 40}},
          {"no limits or step", {nil, nil, nil, "40"}, {"40", 40}},
          {"nearer the step below", {"0", "100", "5", "42"}, {"40", 40}},
          {"nearer the step above", {"0", "100", "5", "43"}, {"45", 45}},
          {"a decimal between whole steps", {nil, nil, nil, "33.3"}, {"33", 33}},
          {"halfway between steps", {"0", "100", "5", "42.5"}, {"45", 45}},
          {"halfway between negative steps", {"-10", "0", "5", "-7.5"}, {"-5", 50}},
          {"steps counted from the minimum", {"3", "23", "5", "10"}, {"8", 25}},
          {"halfway between steps from the minimum", {"3", "23", "5", "10.5"}, {"13", 50}},
          {"past the last step short of the maximum", {"0", "100", "40", "100"}, {"80", 80}},
          {"on the last step short of the maximum", {"0", "100", "40", "80"}, {"80", 80}},
          {"a step wider than the range", {"0", "10", "40", "10"}, {"0", 0}},
          {"a fractional step", {"0", "1", "0.1", "0.3"}, {"0.3", 30}},
          {"between fractional steps", {"0", "1", "0.1", "0.72"}, {"0.7", 70}},
          {"halfway between fractional steps", {"0", "1", "0.1", "0.35"}, {"0.4", 40}},
          {"fractional steps from a fractional minimum", {"0.5", "2.5", "0.25", "1.1"},
           {"1", 25}},
          {"a tiny step", {"0", "0.0001", "0.00001", "0.00001"}, {"0.00001", 10}},
          {"a step of zero", {"0", "100", "0", "42.4"}, {"42", 42}},
          {"a negative step", {"0", "100", "-5", "42.4"}, {"42", 42}},
          {"an unreadable step", {"0", "100", "5x", "42.4"}, {"42", 42}},
          {"any step", {"0", "100", "any", "33.3"}, {"33.3", 33}},
          {"any step with no value", {"0", "5", "any", nil}, {"2.5", 50}},
          {"an unreadable minimum", {"2x", "100", nil, "1"}, {"1", 1}},
          {"an unreadable maximum", {"0", "2x", nil, "50"}, {"50", 50}},
          {"a maximum below the minimum", {"50", "20", nil, "60"}, {"50", 0}},
          {"a minimum above the default maximum", {"120", nil, nil, "130"}, {"120", 0}},
          {"a range with no width", {"5", "5", nil, "5"}, {"5", 0}},
          {"a value past the maximum", {"0", "100", nil, "140"}, {"100", 100}},
          {"a value short of the minimum", {"0", "100", nil, "-5"}, {"0", 0}},
          {"no value", {"0", "100", nil, nil}, {"50", 50}},
          {"no value between steps", {"0", "10", "4", nil}, {"4", 40}},
          {"no value halfway between steps", {"0", "5", "1", nil}, {"3", 60}},
          {"an unreadable value", {"0", "100", nil, "loud"}, {"50", 50}}
        ] do
      %{name: name, min: min, max: max, step: step, given: given, value: value, share: share}
    end
  end
end
