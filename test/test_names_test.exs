defmodule Armature.TestNamesTest do
  # These tests prove how test names are read and judged, on inline text.
  # integration_test/test_names_files_test.exs holds every suite's real names
  # to the rule. They read names, not bodies, so whether a test asserts one
  # behaviour still rests on review.
  use ExUnit.Case, async: true

  alias Armature.TestNames

  test "an ExUnit test name is read with its line" do
    source = ~S'''
    defmodule ExampleTest do
      test "renders a label" do
      end
    end
    '''

    assert TestNames.names(source, TestNames.exunit_name()) == [{2, "renders a label"}]
  end

  test "a Playwright title is read in any quote style" do
    source = ~S"""
    test('single quoted', async () => {});
    test("double quoted", async () => {});
    test(`back quoted`, async () => {});
    """

    assert TestNames.names(source, TestNames.playwright_title()) == [
             {1, "single quoted"},
             {2, "double quoted"},
             {3, "back quoted"}
           ]
  end

  test "a name joined by the word that joins behaviours is flagged" do
    assert TestNames.joined?("renders a label and an icon")
  end

  test "a name joined with a comma is flagged" do
    assert TestNames.joined?("renders a label, an icon")
  end

  test "a name stating one behaviour passes" do
    refute TestNames.joined?("renders a standalone label")
  end

  test "interpolated code does not count toward a joined name" do
    refute TestNames.joined?(~S'renders #{Enum.join(items, ", ")} labels')
  end
end
