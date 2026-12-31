defmodule Armature.Components.Organisms.DatesTest do
  use Armature.ComponentsCase, async: true
  alias Armature.Components.Organisms

  describe "calendar" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.calendar
            id="cal"
            month={~D[2027-03-18]}
            today={~D[2027-03-18]}
            selected={~D[2027-03-09]}
            min={~D[2027-03-05]}
            max={~D[2027-06-20]}
            event="choose"
            navigate_event="month"
          />
          <Organisms.calendar
            id="plain"
            month={~D[2027-04-01]}
            today={~D[2027-03-18]}
            week_start={1}
            navigate_event="month"
            previous_label="Mois précédent"
          />
          <Organisms.calendar
            id="late"
            month={~D[2027-09-01]}
            today={~D[2027-03-18]}
            min={~D[2027-03-05]}
            max={~D[2027-06-20]}
            navigate_event="month"
          />
          """
        end)

      %{doc: doc}
    end

    test "carries its navigate event to the calendar hook", %{doc: doc} do
      assert present?(doc, "#cal[phx-hook=ArmatureCalendar][data-navigate-event=month]")
    end

    test "is a grid named by the month heading", %{doc: doc} do
      assert present?(doc, "table#cal-grid[role=grid][aria-labelledby=cal-heading]")
    end

    test "shows the month in a heading that is a polite live region", %{doc: doc} do
      assert text(doc, "h2#cal-heading[aria-live=polite]") == "March 2027"
    end

    test "a weekday's column header carries its full name", %{doc: doc} do
      assert present?(doc, "#cal-grid thead th:first-child[scope=col][abbr=Sunday]")
    end

    test "the week starts on Sunday by default", %{doc: doc} do
      assert text(doc, "#cal-grid thead th:first-child") == "Su"
    end

    test "the week starts on the day week_start names", %{doc: doc} do
      assert text(doc, "#plain-grid thead th:first-child") == "Mo"
    end

    test "makes the selected day the Tab stop", %{doc: doc} do
      assert present?(
               doc,
               "#cal-grid [aria-selected=true] > [data-date='2027-03-09'][tabindex='0']"
             )
    end

    test "marks today as the current date without making it the Tab stop", %{doc: doc} do
      assert present?(doc, "#cal-grid [data-date='2027-03-18'][aria-current=date][tabindex='-1']")
    end

    test "disables a day before min", %{doc: doc} do
      assert present?(doc, "#cal-grid [data-date='2027-03-04'][aria-disabled=true]")
    end

    test "gives a disabled day no action", %{doc: doc} do
      refute present?(doc, "#cal-grid [data-date='2027-03-04'][phx-click]")
    end

    test "the day of min sends the event with its date", %{doc: doc} do
      assert present?(
               doc,
               "#cal-grid [data-date='2027-03-05'][phx-click=choose][phx-value-id=cal][phx-value-date='2027-03-05']"
             )
    end

    test "shows the adjacent months' days without buttons", %{doc: doc} do
      refute present?(doc, "#cal-grid [data-date='2027-02-28']")
      assert text(doc, "#cal-grid tbody tr:first-child td:first-child") == "28"
    end

    test "the previous-month button sends the month before", %{doc: doc} do
      assert present?(
               doc,
               "button#plain-previous[phx-click=month][phx-value-id=plain][phx-value-month='2027-03-01']"
             )
    end

    test "the next-month button sends the month after", %{doc: doc} do
      assert present?(doc, "button#cal-next[phx-click=month][phx-value-month='2027-04-01']")
    end

    test "the previous-month button reads a supplied previous_label", %{doc: doc} do
      assert present?(doc, "button#plain-previous[title='Mois précédent']")
    end

    test "the month buttons are enabled when the calendar has no bounds", %{doc: doc} do
      refute present?(doc, "#plain-previous[aria-disabled], #plain-next[aria-disabled]")
    end

    test "the previous-month button is disabled in the month of min", %{doc: doc} do
      assert present?(doc, "button#cal-previous[aria-disabled=true]")
    end

    test "a disabled previous-month button sends nothing", %{doc: doc} do
      refute present?(doc, "#cal-previous[phx-click], #cal-previous[phx-value-month]")
    end

    test "the next-month button stays enabled in the month of min", %{doc: doc} do
      refute present?(doc, "#cal-next[aria-disabled]")
    end

    test "a month past max shows the month of max", %{doc: doc} do
      assert text(doc, "#late-heading") == "June 2027"
    end

    test "carries its bounds to the hook", %{doc: doc} do
      assert present?(doc, "#late[data-min='2027-03-05'][data-max='2027-06-20']")
    end

    test "the next-month button is disabled in the month of max", %{doc: doc} do
      assert present?(doc, "button#late-next[aria-disabled=true]")
    end

    test "a disabled next-month button sends nothing", %{doc: doc} do
      refute present?(doc, "#late-next[phx-click]")
    end

    test "the previous-month button steps back from the month of max", %{doc: doc} do
      assert present?(doc, "button#late-previous[phx-value-month='2027-05-01']")
    end

    test "the days carry no action without an event", %{doc: doc} do
      refute present?(doc, "#plain-grid [data-date][phx-click]")
    end

    test "the first day is the Tab stop when neither the selected day nor today is in the month",
         %{doc: doc} do
      assert present?(doc, "#plain-grid [data-date='2027-04-01'][tabindex='0']")
    end
  end

  describe "date_picker" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.date_picker
            id="due"
            name="due"
            value="2027-03-10"
            label="Due date"
            hint="In spring."
            min="2027-03-05"
            max="2027-06-20"
            today={~D[2027-03-18]}
            navigate_event="due-month"
          />
          <Organisms.date_picker
            id="start"
            name="start"
            value=""
            label="Start"
            today={~D[2027-03-18]}
            month={~D[2027-08-01]}
            navigate_event="start-month"
            picker_label="Pick a start"
          />
          """
        end)

      %{doc: doc}
    end

    test "takes its behaviour from the date picker hook", %{doc: doc} do
      assert present?(doc, "#due-picker[phx-hook=ArmatureDatePicker]")
    end

    test "keeps the native date input", %{doc: doc} do
      assert present?(doc, "input#due[type=date][name=due][value='2027-03-10']")
    end

    test "the input carries its bounds", %{doc: doc} do
      assert present?(doc, "input#due[min='2027-03-05'][max='2027-06-20']")
    end

    test "the input is described by its hint", %{doc: doc} do
      assert present?(doc, "input#due[aria-describedby=due-hint]")
    end

    test "the input is labelled by its label", %{doc: doc} do
      assert text(doc, "label[for=due]") == "Due date"
    end

    test "has a calendar button that controls a modal dialog popover", %{doc: doc} do
      assert present?(
               doc,
               "button#due-open[popovertarget=due-dialog][aria-haspopup=dialog][aria-expanded=false][aria-controls=due-dialog]"
             )

      assert present?(
               doc,
               "#due-dialog[popover=auto][role=dialog][aria-modal=true][aria-label='Choose date']"
             )

      assert present?(doc, "button#start-open[title='Pick a start']")
    end

    test "the calendar shows the input's month", %{doc: doc} do
      assert text(doc, "#due-calendar-heading") == "March 2027"
    end

    test "the calendar selects the input's date", %{doc: doc} do
      assert present?(doc, "#due-calendar [aria-selected=true] > [data-date='2027-03-10']")
    end

    test "the calendar disables a day before min", %{doc: doc} do
      assert present?(doc, "#due-calendar [data-date='2027-03-04'][aria-disabled=true]")
    end

    test "the calendar's days send no event", %{doc: doc} do
      refute present?(doc, "#due-calendar [data-date][phx-click]")
    end

    test "the calendar carries the navigate event", %{doc: doc} do
      assert present?(doc, "#due-calendar[data-navigate-event=due-month]")
    end

    test "shows the application's month when it names one", %{doc: doc} do
      assert text(doc, "#start-calendar-heading") == "August 2027"
    end

    test "needs an id when no form field is given" do
      assert_raise ArgumentError, ~r/date_picker requires an id/, fn ->
        document(fn assigns ->
          ~H"""
          <Organisms.date_picker
            name="due"
            label="Due date"
            today={~D[2027-03-18]}
            navigate_event="due-month"
          />
          """
        end)
      end
    end
  end

  describe "shared attributes" do
    test "date_picker declares the shared calendar attributes as calendar does" do
      names =
        ~w(week_start month_names weekday_names weekday_abbreviations previous_label next_label)a

      declared = declared_attrs(:calendar, names)
      assert length(declared) == length(names)
      assert declared_attrs(:date_picker, names) == declared
    end
  end
end
