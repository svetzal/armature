defmodule Armature.Catalogue.BaselineExamples.OrganismDemos.DatesTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "a chosen day is selected in the calendar", %{state: state} do
    chosen = event(state, "example:calendar-choose", %{"date" => "2027-04-02"})

    assert chosen.calendar_selected == ~D[2027-04-02]
  end

  test "an invalid day leaves the state alone", %{state: state} do
    assert event(state, "example:calendar-choose", %{"date" => "2027-02-30"}) == state
  end

  test "the calendar goes to the month asked for", %{state: state} do
    moved = event(state, "example:calendar-month", %{"month" => "2027-05-01"})

    assert moved.calendar_month == ~D[2027-05-01]
  end

  test "an invalid calendar month leaves the state alone", %{state: state} do
    assert event(state, "example:calendar-month", %{"month" => "May"}) == state
  end

  test "the date picker goes to the month asked for", %{state: state} do
    assert event(state, "example:due-month", %{"month" => "2027-05-01"}).due_month ==
             ~D[2027-05-01]
  end

  test "an invalid date picker month leaves the state alone", %{state: state} do
    assert event(state, "example:due-month", %{"month" => ""}) == state
  end

  test "a due date is kept as typed", %{state: state} do
    assert event(state, "example:due", %{"due" => "2027-04-0"}).due == "2027-04-0"
  end

  test "a due date clears the month being looked at", %{state: state} do
    dated =
      state
      |> event("example:due-month", %{"month" => "2027-05-01"})
      |> event("example:due", %{"due" => "2027-04-02"})

    assert dated.due_month == nil
  end
end
