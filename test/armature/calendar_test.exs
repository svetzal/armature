defmodule Armature.CalendarTest do
  use ExUnit.Case, async: true

  alias Armature.Calendar

  describe "weeks/2 from Sunday" do
    setup do
      %{weeks: Calendar.weeks(~D[2027-03-18], 7)}
    end

    test "gives a month that spans five weeks five rows", %{weeks: weeks} do
      assert length(weeks) == 5
    end

    test "gives every week seven days", %{weeks: weeks} do
      assert Enum.all?(weeks, &(length(&1) == 7))
    end

    test "fills the first week from the Sunday in the previous month", %{weeks: weeks} do
      assert hd(hd(weeks)) == ~D[2027-02-28]
    end

    test "fills the last week to the Saturday in the next month", %{weeks: weeks} do
      assert List.last(List.last(weeks)) == ~D[2027-04-03]
    end
  end

  describe "weeks/2" do
    test "starts each week on the ISO day it is given" do
      weeks = Calendar.weeks(~D[2027-03-01], 1)

      assert hd(hd(weeks)) == ~D[2027-03-01]
      assert List.last(List.last(weeks)) == ~D[2027-04-04]
    end

    test "gives a month that spans six weeks six rows" do
      assert length(Calendar.weeks(~D[2027-05-01], 7)) == 6
    end
  end

  test "weekday_order/1 rotates the ISO days to the week start" do
    assert Calendar.weekday_order(7) == [7, 1, 2, 3, 4, 5, 6]
    assert Calendar.weekday_order(1) == [1, 2, 3, 4, 5, 6, 7]
  end

  describe "in_range?/3" do
    test "includes the bounds themselves" do
      assert Calendar.in_range?(~D[2027-03-05], ~D[2027-03-05], ~D[2027-03-20])
      assert Calendar.in_range?(~D[2027-03-20], ~D[2027-03-05], ~D[2027-03-20])
    end

    test "excludes a day before min when max is missing" do
      refute Calendar.in_range?(~D[2027-03-04], ~D[2027-03-05], nil)
    end

    test "excludes a day after max when min is missing" do
      refute Calendar.in_range?(~D[2027-03-21], nil, ~D[2027-03-20])
    end

    test "includes any day when no bound is given" do
      assert Calendar.in_range?(~D[1999-01-01], nil, nil)
    end
  end

  describe "tab_stop/5" do
    test "is the selected day when the month shows it" do
      assert Calendar.tab_stop(~D[2027-03-01], ~D[2027-03-09], ~D[2027-03-18], nil, nil) ==
               ~D[2027-03-09]
    end

    test "is today when the month shows it but hides the selected day" do
      assert Calendar.tab_stop(~D[2027-03-01], ~D[2027-04-09], ~D[2027-03-18], nil, nil) ==
               ~D[2027-03-18]
    end

    test "is the first enabled day when the month shows neither" do
      assert Calendar.tab_stop(~D[2027-04-01], nil, ~D[2027-03-18], ~D[2027-04-10], nil) ==
               ~D[2027-04-10]
    end

    test "is the first of the month when every day is disabled" do
      assert Calendar.tab_stop(~D[2027-02-01], nil, ~D[2027-03-18], ~D[2027-03-05], nil) ==
               ~D[2027-02-01]
    end
  end

  describe "bound_month/3" do
    test "raises a month before min to the month of min" do
      assert Calendar.bound_month(~D[2027-01-18], ~D[2027-03-05], ~D[2027-06-20]) ==
               ~D[2027-03-01]
    end

    test "lowers a month after max to the month of max" do
      assert Calendar.bound_month(~D[2027-09-18], ~D[2027-03-05], ~D[2027-06-20]) ==
               ~D[2027-06-01]
    end

    test "keeps a month inside the bounds" do
      assert Calendar.bound_month(~D[2027-04-18], ~D[2027-03-05], ~D[2027-06-20]) ==
               ~D[2027-04-01]
    end

    test "is not limited by a nil bound" do
      assert Calendar.bound_month(~D[2031-04-18], nil, nil) == ~D[2031-04-01]
    end
  end

  describe "boundary_month?/3" do
    test "is true for the month that holds the bound" do
      assert Calendar.boundary_month?(~D[2027-03-01], ~D[2027-03-05], :min)
      assert Calendar.boundary_month?(~D[2027-06-01], ~D[2027-06-20], :max)
    end

    test "is false for a month inside the bounds or a nil bound" do
      refute Calendar.boundary_month?(~D[2027-04-01], ~D[2027-03-05], :min)
      refute Calendar.boundary_month?(~D[2027-04-01], ~D[2027-06-20], :max)
      refute Calendar.boundary_month?(~D[2027-04-01], nil, :min)
    end
  end

  test "shift_month/2 gives the first of a month across year ends" do
    assert Calendar.shift_month(~D[2027-12-18], 1) == ~D[2028-01-01]
    assert Calendar.shift_month(~D[2027-01-31], -1) == ~D[2026-12-01]
    assert Calendar.shift_month(~D[2027-03-18], 12) == ~D[2028-03-01]
  end

  describe "parse/1" do
    test "keeps a date as it is" do
      assert Calendar.parse(~D[2027-03-18]) == ~D[2027-03-18]
    end

    test "reads an ISO 8601 date" do
      assert Calendar.parse("2027-03-18") == ~D[2027-03-18]
    end

    test "gives nil for a day that does not exist" do
      assert Calendar.parse("2027-02-30") == nil
    end

    test "gives nil for an empty string" do
      assert Calendar.parse("") == nil
    end

    test "gives nil for a date with a time" do
      assert Calendar.parse("2027-03-18T09:30:00Z") == nil
    end

    test "gives nil for nil" do
      assert Calendar.parse(nil) == nil
    end
  end
end
