defmodule Armature.Timestamp do
  @moduledoc false
  # The words and the machine value behind
  # `Armature.Components.Atoms.timestamp/1`. Every function is pure: the
  # caller passes now, so nothing here reads the clock. `armature-timestamp.js`
  # counts relative words the same way in the browser; Armature.HookCases, in
  # test/support, holds both to the same cases.

  @minute 60
  @hour 3_600
  @day 86_400

  @typedoc "What a timestamp was given, sorted into what it can show."
  @type moment ::
          :missing
          | {:moment, DateTime.t()}
          | {:day, Date.t()}
          | {:recorded, String.t()}

  @doc """
  Sorts what a timestamp was given. A moment is shifted to UTC, and a moment
  without a zone is taken as UTC. A string is read as an ISO 8601 date and
  time, then as a date; anything else is words recorded as they were.
  """
  @spec moment(term()) :: moment()
  def moment(nil), do: :missing
  def moment(""), do: :missing
  def moment(%DateTime{} = at), do: {:moment, DateTime.shift_zone!(at, "Etc/UTC")}
  def moment(%NaiveDateTime{} = at), do: {:moment, DateTime.from_naive!(at, "Etc/UTC")}
  def moment(%Date{} = at), do: {:day, at}
  def moment(at) when is_binary(at), do: parse(at)

  @doc "The exact moment for machines: an ISO 8601 date and time in UTC, or a date."
  @spec machine(moment()) :: String.t() | nil
  def machine({:moment, at}), do: DateTime.to_iso8601(at)
  def machine({:day, at}), do: Date.to_iso8601(at)
  def machine(_moment), do: nil

  @doc """
  A moment in words, in the `date`, `datetime` or `precise` form. `words`
  holds `:month_names` and `:utc_text`. A day shows only its date.
  """
  @spec absolute(moment(), String.t(), map()) :: String.t()
  def absolute({:day, at}, _form, words), do: date_words(at, words)
  def absolute({:moment, at}, "date", words), do: date_words(at, words)

  def absolute({:moment, at}, "datetime", words),
    do: date_words(at, words) <> ", " <> Calendar.strftime(at, "%H:%M ") <> words.utc_text

  def absolute({:moment, at}, "precise", words),
    do: date_words(at, words) <> ", " <> Calendar.strftime(at, "%H:%M:%S ") <> words.utc_text

  @doc """
  How long ago `at` was from `now`, or how far ahead, in whole units with any
  part unit dropped. `words` holds the relative words, each with `%{amount}`
  or `%{count}` where the number goes.
  """
  @spec relative(DateTime.t(), DateTime.t(), map()) :: String.t()
  def relative(at, now, words) do
    # Whole seconds toward zero, before now or ahead of it. DateTime.diff/3 in
    # seconds rounds down, which takes a part second ahead for a whole one.
    seconds = now |> DateTime.diff(at, :microsecond) |> div(1_000_000)

    case amount(abs(seconds), words) do
      nil -> words.just_now_text
      amount when seconds > 0 -> String.replace(words.past_text, "%{amount}", amount)
      amount -> String.replace(words.future_text, "%{amount}", amount)
    end
  end

  defp amount(seconds, _words) when seconds < @minute, do: nil

  defp amount(seconds, words) when seconds < @hour,
    do: count(div(seconds, @minute), words.minute_text, words.minutes_text)

  defp amount(seconds, words) when seconds < @day,
    do: count(div(seconds, @hour), words.hour_text, words.hours_text)

  defp amount(seconds, words), do: count(div(seconds, @day), words.day_text, words.days_text)

  defp count(1, one, _many), do: one
  defp count(count, _one, many), do: String.replace(many, "%{count}", Integer.to_string(count))

  defp date_words(at, words) do
    Calendar.strftime(at, "%B %-d, %Y", month_names: &Enum.at(words.month_names, &1 - 1))
  end

  defp parse(at) do
    with {:error, _} <- DateTime.from_iso8601(at),
         {:error, _} <- NaiveDateTime.from_iso8601(at),
         {:error, _} <- Date.from_iso8601(at) do
      {:recorded, at}
    else
      {:ok, %DateTime{} = moment, _offset} -> {:moment, moment}
      {:ok, %NaiveDateTime{} = moment} -> moment(moment)
      {:ok, %Date{} = day} -> {:day, day}
    end
  end
end
