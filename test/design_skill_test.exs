defmodule Armature.DesignSkillTest do
  # The design skill ships in the package and agents copy its examples, so each
  # example must compile against the components this release has, and render.
  use ExUnit.Case, async: true

  alias Armature.Compositions

  @skill Path.expand("../usage-rules/skills/armature-design", __DIR__)

  test "the skill ships in the Hex package" do
    assert "usage-rules" in Mix.Project.config()[:package][:files]
  end

  test "the skill is named for its folder" do
    assert File.read!(Path.join(@skill, "SKILL.md")) =~ ~r/\A---\nname: armature-design\n/
  end

  test "every reference the skill links to exists" do
    links = Regex.scan(~r/\]\((references\/[^)#]+)/, File.read!(Path.join(@skill, "SKILL.md")))

    assert links != []
    for [_, path] <- links, do: assert(File.exists?(Path.join(@skill, path)), path)
  end

  for {title, _source} <- Compositions.examples() do
    test "the #{title} example renders without compiler warnings" do
      {html, diagnostics} = Compositions.render(unquote(title))

      assert diagnostics == []
      assert html =~ "<h1"
    end
  end

  test "the examples use only tokens that Armature defines" do
    stylesheet = File.read!(Path.expand("../priv/static/armature.css", __DIR__))

    for [token] <- Regex.scan(~r/--armature-[a-z0-9-]+/, Compositions.css()) do
      assert stylesheet =~ "#{token}:", "#{token} is not defined"
    end
  end
end
