defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.Dates do
  @moduledoc false
  # The calendar and the date picker, which share a fixed today.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Components.Layouts
  alias Armature.Components.Organisms

  @example_today ~D[2027-03-18]

  @impl true
  def examples do
    %{
      calendar: %{
        description:
          "Today is 18 March 2027 here. Arrows move by day and week, Home and End to the week's ends, Page Up and Page Down by month and with Shift by year; Enter or Space chooses. Days before 5 March and after 20 June are disabled but reachable, and the calendar stays within March to June: the month buttons are disabled at those months and Page Up and Page Down stop at 5 March and 20 June.",
        render: &calendar_demo/1
      },
      date_picker: %{
        description:
          "Type a date, or open the calendar with its button: focus goes to the field's date, else today (18 March 2027 here). Choosing a day fills the field; Escape or a click outside closes the calendar. Dates before 5 March and after 20 June 2027 are out of bounds.",
        render: &date_picker_demo/1
      }
    }
  end

  @impl true
  def init do
    %{
      calendar_month: ~D[2027-03-01],
      calendar_selected: nil,
      due: "",
      due_month: nil
    }
  end

  @impl true
  def events, do: ~w(example:calendar-choose example:calendar-month example:due-month example:due)

  @impl true
  def handle_event("example:calendar-choose", %{"date" => date}, state),
    do: with_date(date, state, &%{&2 | calendar_selected: &1})

  def handle_event("example:calendar-month", %{"month" => month}, state),
    do: with_date(month, state, &%{&2 | calendar_month: &1})

  def handle_event("example:due-month", %{"month" => month}, state),
    do: with_date(month, state, &%{&2 | due_month: &1})

  def handle_event("example:due", %{"due" => due}, state),
    do: %{state | due: due, due_month: nil}

  def handle_event(_event, _params, state), do: state

  defp with_date(iso, state, update) do
    case Date.from_iso8601(iso) do
      {:ok, date} -> update.(date, state)
      {:error, _reason} -> state
    end
  end

  defp calendar_demo(assigns) do
    assigns = assign(assigns, :today, @example_today)

    ~H"""
    <Layouts.stack>
      <Organisms.calendar
        id="example-calendar"
        month={@state.calendar_month}
        today={@today}
        selected={@state.calendar_selected}
        min={~D[2027-03-05]}
        max={~D[2027-06-20]}
        event="example:calendar-choose"
        navigate_event="example:calendar-month"
      />
      <p id="example-calendar-status" role="status">
        {if @state.calendar_selected,
          do: "Chosen: #{Date.to_iso8601(@state.calendar_selected)}.",
          else: "No day chosen yet."}
      </p>
    </Layouts.stack>
    """
  end

  defp date_picker_demo(assigns) do
    assigns = assign(assigns, :today, @example_today)

    ~H"""
    <.form for={%{}} id="example-due-form" phx-change="example:due">
      <Layouts.stack>
        <Organisms.date_picker
          id="example-due"
          name="due"
          value={@state.due}
          label="Due date"
          hint="Between 5 March and 20 June 2027."
          min="2027-03-05"
          max="2027-06-20"
          today={@today}
          month={@state.due_month}
          navigate_event="example:due-month"
        />
        <p id="example-due-status" role="status">
          {if @state.due == "", do: "No due date yet.", else: "Due: #{@state.due}."}
        </p>
      </Layouts.stack>
    </.form>
    """
  end
end
