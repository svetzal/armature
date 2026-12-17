defmodule Armature.Integration.NativeControlsFilesTest do
  @moduledoc """
  Holds the baseline to its composition rule: molecules, organisms and templates
  render native controls through atoms, so the registry's graph tells the truth.

  This guards this repository only. A consumer's own components may write raw
  elements, so it is not a public registry check.

  Two raw elements stay, on purpose:

    * the hidden companion to the checkbox in `field/1`, which is a form value
      rather than a control, so it has no atom and is allowed by `type="hidden"`;
    * the wrapping `<label>` in `theme_choice/1`, which is the choice's hit-target
      container. It carries no `for`, so the pattern does not match it.
  """
  use ExUnit.Case, async: true

  import Armature.NativeControls, only: [raw_control_lines: 1]

  for level <- ~w(molecules organisms templates) do
    test "#{level} render native controls only through atoms" do
      assert raw_control_lines(File.read!("lib/armature/components/#{unquote(level)}.ex")) == []
    end
  end
end
