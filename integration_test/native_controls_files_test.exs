defmodule Armature.Integration.NativeControlsFilesTest do
  @moduledoc """
  Holds the baseline to its composition rule: molecules, organisms and templates
  render native controls through atoms, so the registry's graph tells the truth.
  A level's markup is in its own file and in the modules nested beneath it.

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
      for path <- [level_file(unquote(level)) | nested_files(unquote(level))] do
        assert {path, raw_control_lines(File.read!(path))} == {path, []}
      end
    end
  end

  for level <- ~w(molecules organisms) do
    test "the modules nested beneath #{level} are found" do
      assert nested_files(unquote(level)) != []
    end
  end

  defp level_file(level), do: "lib/armature/components/#{level}.ex"

  defp nested_files(level), do: Path.wildcard("lib/armature/components/#{level}/**/*.ex")
end
