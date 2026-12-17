defmodule Armature.NativeControlsTest do
  @moduledoc """
  Proves, on inline source, how raw native controls are found. The guard that
  holds molecules, organisms and templates to rendering native controls only
  through atoms runs in integration_test/native_controls_files_test.exs.
  """
  use ExUnit.Case, async: true

  import Armature.NativeControls, only: [raw_control_lines: 1]

  for element <- [~S(<button type="button">), "<select>", "<textarea>", ~S(<a href="#">)] do
    test "a raw #{element} is reported" do
      assert raw_control_lines("~H\"\"\"\n" <> unquote(element) <> "\n\"\"\"") == [2]
    end
  end

  test "a raw text input is reported" do
    assert raw_control_lines(~S(<input type="text" name="example" />)) == [1]
  end

  test "a label pointing at a control is reported" do
    assert raw_control_lines(~S(<label for="example">Example</label>)) == [1]
  end

  test "a hidden input is allowed" do
    assert raw_control_lines(~S(<input type="hidden" name="example" value="false" />)) == []
  end

  test "a wrapping label without for is allowed" do
    assert raw_control_lines(~S(<label class="example">Example</label>)) == []
  end

  test "atom calls are allowed" do
    assert raw_control_lines(~S(<Atoms.button>Example</Atoms.button>)) == []
  end
end
