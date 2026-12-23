defmodule Armature.Calendar do
  @moduledoc """
  The date arithmetic behind `Armature.Components.Organisms.calendar/1`.

  Every function is pure: the caller passes today's date and the bounds, so
  nothing here reads the clock.
  """

  @doc """
  The weeks a month grid shows: lists of seven dates, from the week that
  holds the first of the month to the week that holds its last day.

  `week_start` is the ISO day number the week starts on: 1 for Monday to 7
  for Sunday. Dates before the first or after the last of the month belong to
  the adjacent months and fill the first and last weeks.
  """
  @spec weeks(Date.t(), 1..7) :: [[Date.t()]]
  def weeks(%Date{} = month, week_start) do
    first = Date.beginning_of_month(month)
    last = Date.end_of_month(month)
    start = Date.add(first, -days_since_week_start(first, week_start))
    finish = Date.add(last, 6 - days_since_week_start(last, week_start))

    start
    |> Date.range(finish)
    |> Enum.chunk_every(7)
  end

  @doc """
  The ISO day numbers of one week, in the order the grid's columns show
  them.
  """
  @spec weekday_order(1..7) :: [1..7]
  def weekday_order(week_start), do: Enum.map(0..6, &(rem(week_start - 1 + &1, 7) + 1))

  @doc "Whether `date` lies within `min` and `max`; a nil bound does not limit."
  @spec in_range?(Date.t(), Date.t() | nil, Date.t() | nil) :: boolean()
  def in_range?(date, min, max) do
    (is_nil(min) or Date.compare(date, min) != :lt) and
      (is_nil(max) or Date.compare(date, max) != :gt)
  end

  @doc """
  The day of `month` that holds the grid's Tab stop: the selected day if the
  month shows it, else today, else the first day within the bounds, else the
  first of the month.
  """
  @spec tab_stop(Date.t(), Date.t() | nil, Date.t(), Date.t() | nil, Date.t() | nil) :: Date.t()
  def tab_stop(month, selected, today, min, max) do
    days = Date.range(Date.beginning_of_month(month), Date.end_of_month(month))

    Enum.find([selected, today], &(&1 && &1 in days)) ||
      Enum.find(days, &in_range?(&1, min, max)) ||
      Date.beginning_of_month(month)
  end

  @doc """
  The first day of the month to show for `month`, held within the months of
  `min` and `max`, so a grid never shows a month that has no day in range.
  A nil bound does not limit.
  """
  @spec bound_month(Date.t(), Date.t() | nil, Date.t() | nil) :: Date.t()
  def bound_month(month, min, max) do
    first = Date.beginning_of_month(month)

    cond do
      min && Date.compare(first, Date.beginning_of_month(min)) == :lt ->
        Date.beginning_of_month(min)

      max && Date.compare(first, Date.beginning_of_month(max)) == :gt ->
        Date.beginning_of_month(max)

      true ->
        first
    end
  end

  @doc "Whether `month` holds `bound`, or lies past it; a nil bound never does."
  @spec boundary_month?(Date.t(), Date.t() | nil, :min | :max) :: boolean()
  def boundary_month?(_month, nil, _side), do: false

  def boundary_month?(month, bound, :min),
    do: Date.compare(Date.beginning_of_month(month), Date.beginning_of_month(bound)) != :gt

  def boundary_month?(month, bound, :max),
    do: Date.compare(Date.beginning_of_month(month), Date.beginning_of_month(bound)) != :lt

  @doc "The first day of the month before or after `month`, `offset` months away."
  @spec shift_month(Date.t(), integer()) :: Date.t()
  def shift_month(%Date{year: year, month: month}, offset) do
    index = year * 12 + month - 1 + offset
    Date.new!(div(index, 12), rem(index, 12) + 1, 1)
  end

  @doc false
  # The date a date field holds: a `Date`, or an ISO 8601 date string. Anything
  # else, a date-time string included, is no date.
  @spec parse(term()) :: Date.t() | nil
  def parse(%Date{} = date), do: date

  def parse(value) when is_binary(value) do
    case Date.from_iso8601(value) do
      {:ok, date} -> date
      {:error, _reason} -> nil
    end
  end

  def parse(_value), do: nil

  defp days_since_week_start(date, week_start),
    do: rem(Date.day_of_week(date) - week_start + 7, 7)
end
