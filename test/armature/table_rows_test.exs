defmodule Armature.TableRowsTest do
  use ExUnit.Case, async: true

  alias Armature.TableRows

  @identifier_error "selectable tables need a row identifier: pass row_id, or give every row an :id"
  @row_label_error "selectable tables require exactly one row_label column"
  @interactive_error "selectable rows allow only the row-label button; use a non-selectable table for actions"

  defp record_stream(rows) do
    %Phoenix.LiveView.Socket{private: %{lifecycle: %Phoenix.LiveView.Lifecycle{}}}
    |> Phoenix.LiveView.stream(:records, rows)
    |> then(& &1.assigns.streams.records)
  end

  describe "identify/4 given a stream" do
    setup do
      %{stream: record_stream([%{id: "R-1"}])}
    end

    test "returns the stream itself as the entries", %{stream: stream} do
      assert %{stream?: true, entries: ^stream} = TableRows.identify(stream, "table", nil, true)
    end

    test "identifies a row by its id by default", %{stream: stream} do
      assert TableRows.identify(stream, "table", nil, true).row_id.(%{id: "R-1"}) == "R-1"
    end

    test "keeps the caller's row_id", %{stream: stream} do
      row_id = & &1.code

      assert TableRows.identify(stream, "table", row_id, true).row_id == row_id
    end
  end

  describe "identify/4 given a row_id function" do
    test "sets the DOM ids from the function" do
      row = %{id: 1, code: "A"}

      assert %{stream?: false, entries: [{"table-A", ^row}]} =
               TableRows.identify([row], "table", & &1.code, true)
    end

    test "keeps the function" do
      row_id = & &1.code

      assert TableRows.identify([%{code: "A"}], "table", row_id, false).row_id == row_id
    end
  end

  describe "identify/4 given rows that all have an id" do
    setup do
      %{identity: TableRows.identify([%{id: 1}, %{id: "R-2"}], "table", nil, true)}
    end

    test "sets the DOM ids from the row ids", %{identity: identity} do
      assert identity.entries == [{"table-1", %{id: 1}}, {"table-R-2", %{id: "R-2"}}]
    end

    test "identifies a row by its id", %{identity: identity} do
      assert identity.row_id.(%{id: "R-2"}) == "R-2"
    end
  end

  describe "identify/4 given rows without an identifier" do
    test "raises for a selectable table" do
      assert_raise ArgumentError, @identifier_error, fn ->
        TableRows.identify([%{name: "One"}], "table", nil, true)
      end
    end

    test "raises for a selectable table when only some rows have an id" do
      assert_raise ArgumentError, @identifier_error, fn ->
        TableRows.identify([%{id: 1}, %{name: "Two"}], "table", nil, true)
      end
    end

    test "sets the DOM ids from the row positions" do
      rows = [%{name: "One"}, %{name: "Two"}]

      assert TableRows.identify(rows, "table", nil, false).entries ==
               [{"table-row-0", %{name: "One"}}, {"table-row-1", %{name: "Two"}}]
    end

    test "uses positions for every row when only some have an id" do
      assert TableRows.identify([%{id: 1}, %{name: "Two"}], "table", nil, false).entries ==
               [{"table-row-0", %{id: 1}}, {"table-row-1", %{name: "Two"}}]
    end

    test "uses positions for keyword-list rows" do
      assert TableRows.identify([[id: 1]], "table", nil, false).entries ==
               [{"table-row-0", [id: 1]}]
    end

    test "leaves row_id unset" do
      assert TableRows.identify([%{name: "One"}], "table", nil, false).row_id == nil
    end
  end

  test "identify/4 gives a table without rows no entries" do
    assert %{stream?: false, entries: []} = TableRows.identify([], "table", nil, true)
  end

  describe "validate_columns!/2" do
    test "accepts one row_label column in a selectable table" do
      assert TableRows.validate_columns!([%{row_label: true}, %{label: "Size"}], true) == :ok
    end

    test "rejects a selectable table without a row_label column" do
      assert_raise ArgumentError, @row_label_error, fn ->
        TableRows.validate_columns!([%{label: "Name"}], true)
      end
    end

    test "rejects a selectable table with two row_label columns" do
      assert_raise ArgumentError, @row_label_error, fn ->
        TableRows.validate_columns!([%{row_label: true}, %{row_label: true}], true)
      end
    end

    test "rejects an interactive column in a selectable table" do
      assert_raise ArgumentError, @interactive_error, fn ->
        TableRows.validate_columns!([%{row_label: true}, %{interactive: true}], true)
      end
    end

    test "accepts any columns in a table that is not selectable" do
      assert TableRows.validate_columns!([%{interactive: true}], false) == :ok
    end
  end
end
