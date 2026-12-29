defmodule Armature.Integration.DesignSkillFilesTest do
  # The design skill ships in the package and agents copy its examples, so each
  # example must compile against the components this release has, and render.
  # Rendering reuses one module name, so this runs apart from the async tests.
  use ExUnit.Case, async: false

  alias Armature.Compositions

  @skill "usage-rules/skills/armature-design"

  test "the skill is named for its folder" do
    assert File.read!(Path.join(@skill, "SKILL.md")) =~ ~r/\A---\nname: armature-design\n/
  end

  test "every reference the skill links to exists" do
    links = Regex.scan(~r/\]\((references\/[^)#]+)/, File.read!(Path.join(@skill, "SKILL.md")))

    assert links != []
    for [_, path] <- links, do: assert(File.exists?(Path.join(@skill, path)), path)
  end

  test "every example renders without compiler warnings" do
    examples = Compositions.examples()
    assert examples != []

    for {title, _source} <- examples do
      {html, diagnostics} = Compositions.render(title)

      assert diagnostics == [], "#{title}: #{inspect(diagnostics)}"
      assert html =~ "<h1", "#{title} renders no heading"
    end
  end

  describe "an inline example" do
    @markdown """
    ## Example page

    ```heex
    <h1>Example heading</h1>
    ```

    ## Second page

    ```heex
    <h1>Second heading</h1>
    ```
    """

    test "renders its markup" do
      {html, _diagnostics} = Compositions.render(@markdown, "Second page")

      assert html =~ "<h1>Second heading</h1>"
    end

    test "renders without compiler warnings when it is clean" do
      {_html, diagnostics} = Compositions.render(@markdown, "Example page")

      assert diagnostics == []
    end
  end

  test "the examples use only tokens that Armature defines" do
    stylesheet = Armature.Tokens.Values.defaults()

    for [token] <- Regex.scan(~r/--armature-[a-z0-9-]+/, Compositions.css()) do
      assert stylesheet =~ "#{token}:", "#{token} is not defined"
    end
  end
end
