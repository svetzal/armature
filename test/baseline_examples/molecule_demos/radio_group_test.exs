defmodule Armature.Catalogue.BaselineExamples.MoleculeDemos.RadioGroupTest do
  use Armature.Catalogue.ExampleCase, async: true

  test "an offered delivery is chosen", %{state: state} do
    assert event(state, "example:delivery", %{"delivery" => "express"}).delivery == "express"
  end

  test "the disabled delivery is refused", %{state: state} do
    assert event(state, "example:delivery", %{"delivery" => "collect"}) == state
  end

  test "an offered plan is chosen", %{state: state} do
    assert event(state, "example:plan", %{"plan" => "team"}).plan == "team"
  end

  test "the disabled plan is refused", %{state: state} do
    assert event(state, "example:plan", %{"plan" => "enterprise"}) == state
  end
end
