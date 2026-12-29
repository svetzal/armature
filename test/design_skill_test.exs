defmodule Armature.DesignSkillTest do
  # The design skill ships in the package and agents copy its examples. These
  # tests prove, on inline Markdown, how examples are read and turned into source.
  # integration_test/design_skill_files_test.exs holds the real skill to them.
  use ExUnit.Case, async: true

  alias Armature.Compositions

  @markdown """
  # Compositions

  ## Example page

  ```heex
  <h1>Example heading</h1>
  ```

  ```css
  .example-layout { gap: var(--armature-space-4); }
  ```

  ## Second page

  ```heex
  <h1>Second heading</h1>
  ```
  """

  test "the skill ships in the Hex package" do
    assert "usage-rules" in Mix.Project.config()[:package][:files]
  end

  test "examples are read in document order" do
    assert Enum.map(Compositions.examples(@markdown), &elem(&1, 0)) ==
             ["Example page", "Second page"]
  end

  test "an example carries its HEEx source" do
    assert {"Example page", "<h1>Example heading</h1>\n"} in Compositions.examples(@markdown)
  end

  test "the layouts are read from the first CSS block" do
    assert Compositions.css(@markdown) =~ ".example-layout { gap: var(--armature-space-4); }"
  end

  test "a page's source holds only the chosen example" do
    source = Compositions.page_source(@markdown, "Second page")

    assert source =~ "<h1>Second heading</h1>"
    refute source =~ "<h1>Example heading</h1>"
  end
end
