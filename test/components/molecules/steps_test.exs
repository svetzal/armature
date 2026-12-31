defmodule Armature.Components.Molecules.StepsTest do
  use Armature.ComponentsCase, async: true
  alias Armature.Components.Molecules

  describe "trace" do
    test "collapsed by default: a disclosure that controls no rendered steps" do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.trace id="t" label="Worked through 1 step" event="toggle">
            <:step id="s1" title="Read" state="done" />
          </Molecules.trace>
          """
        end)

      assert attribute(doc, "#t-button", "aria-expanded") == "false"
      assert attribute(doc, "#t-button", "aria-controls") == "t-steps"
      assert attribute(doc, "#t-button", "phx-click") == "toggle"
      assert attribute(doc, "#t-button", "phx-value-id") == "t"
      refute present?(doc, "#t-steps")
    end
  end

  describe "an open trace" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.trace
            id="t"
            label="Trace"
            open
            event="toggle"
            step_event="step"
            running_text="En cours"
            done_text="Fini"
            error_text="Échec"
          >
            <:step id="s1" title="Read" state="done" open>
              <p>Details</p>
            </:step>
            <:step id="s2" title="Search" state="error">
              <p>Hidden</p>
            </:step>
            <:step id="s3" title="Draft" state="running" />
          </Molecules.trace>
          """
        end)

      %{doc: doc}
    end

    test "lists its steps in an ordered list", %{doc: doc} do
      assert present?(doc, "ol#t-steps[role=list] > li#s1 + li#s2 + li#s3")
    end

    test "an open step's button is expanded", %{doc: doc} do
      assert attribute(doc, "#s1-button", "aria-expanded") == "true"
    end

    test "an open step shows its details", %{doc: doc} do
      assert text(doc, "#s1-details") == "Details"
    end

    test "a closed step's button is collapsed", %{doc: doc} do
      assert attribute(doc, "#s2-button", "aria-expanded") == "false"
    end

    test "a closed step renders no details", %{doc: doc} do
      refute present?(doc, "#s2-details")
    end

    test "a step's button sends the step event with the step's id", %{doc: doc} do
      assert attribute(doc, "#s1-button", "phx-click") == "step"
      assert attribute(doc, "#s1-button", "phx-value-id") == "s1"
    end

    test "a step without details shows its title without a button", %{doc: doc} do
      refute present?(doc, "#s3-button")
      assert text(doc, "#s3 .armature-step-title") == "Draft"
    end

    test "the state words are parameters", %{doc: doc} do
      assert text(doc, "#s1 .armature-step-state") == "Fini"
      assert text(doc, "#s2 .armature-step-state") == "Échec"
      assert text(doc, "#s3 .armature-step-state") == "En cours"
    end

    test "a running step's words are a status", %{doc: doc} do
      assert text(doc, "#s3 .armature-step-state [role=status]") == "En cours"
    end

    test "a failed step takes the error treatment", %{doc: doc} do
      assert present?(doc, "#s2.armature-step-error")
    end
  end

  describe "step_list" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.step_list id="launch" label="Launch stages" numbered>
            <:step id="copy" title="Copy" state="done">Copied at noon.</:step>
            <:step id="agent" title="Start the agent" state="running" />
            <:step id="check" title="Check" state="error">No answer.</:step>
            <:step id="open" title="Open" state="waiting" />
          </Molecules.step_list>
          <Molecules.step_list
            id="flow"
            label="Getting a number"
            current_text="Vous êtes ici"
            waiting_text="À venir"
          >
            <:step id="pick" title="Pick" state="current" />
            <:step id="busy" title="Busy" state="running" />
            <:step id="confirm" title="Confirm" state="waiting" />
          </Molecules.step_list>
          """
        end)

      %{doc: doc}
    end

    test "is an ordered list named by its label", %{doc: doc} do
      assert present?(doc, "ol#launch[aria-label='Launch stages'][role=list]")
      assert length(children(doc, "ol#launch")) == 4
    end

    test "a step reads its parts in order", %{doc: doc} do
      assert text(doc, "li#copy") =~ ~r/^1\s+Copy\s+Done\s+Copied at noon\.$/
    end

    test "numbers show only when asked", %{doc: doc} do
      refute present?(doc, "#flow .armature-step-number")
    end

    test "each state says itself in words", %{doc: doc} do
      assert text(doc, "#agent .armature-step-state") == "Running"
      assert text(doc, "#check .armature-step-state") == "Failed"
      assert text(doc, "#open .armature-step-state") == "Not started"
    end

    test "the words are parameters", %{doc: doc} do
      assert text(doc, "#pick .armature-step-state") == "Vous êtes ici"
      assert text(doc, "#confirm .armature-step-state") == "À venir"
    end

    test "a running step's words are a status", %{doc: doc} do
      assert text(doc, "#agent [role=status]") == "Running"
    end

    test "only a running step is live", %{doc: doc} do
      refute present?(doc, "#copy [role], #check [role], #open [role], #launch [aria-live]")
    end

    test "the first running step is current when no step is", %{doc: doc} do
      assert present?(doc, "li#agent[aria-current=step]")
      assert length(LazyHTML.to_tree(LazyHTML.query(doc, "#launch [aria-current]"))) == 1
    end

    test "a current step wins over a running one", %{doc: doc} do
      assert present?(doc, "li#pick[aria-current=step]")
      refute present?(doc, "li#busy[aria-current]")
    end

    test "a step without a detail has none", %{doc: doc} do
      refute present?(doc, "#open .armature-step-detail")
      assert text(doc, "#check .armature-step-detail") == "No answer."
    end

    test "the icons are decorative", %{doc: doc} do
      for icon <- LazyHTML.to_tree(LazyHTML.query(doc, "#launch .armature-icon")) do
        assert {"aria-hidden", "true"} in elem(icon, 1)
      end
    end
  end

  test "a step_list with no current or running step marks none" do
    doc =
      document(fn assigns ->
        ~H"""
        <Molecules.step_list label="Done">
          <:step title="One" state="done" />
        </Molecules.step_list>
        """
      end)

    refute present?(doc, "[aria-current]")
  end

  describe "a step_list whose steps give their own words" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.step_list id="progress" label="Progress">
            <:step id="blocked" title="Publish" state="waiting" state_text="Waiting for attention" />
            <:step id="failed" title="Verify" state="error" state_text="Needs attention" />
            <:step id="checking" title="Check" state="running" state_text="Checking" />
            <:step id="plain" title="Archive" state="done" />
          </Molecules.step_list>
          """
        end)

      %{doc: doc}
    end

    test "says a step's own words in place of its state's word", %{doc: doc} do
      assert text(doc, "#blocked .armature-step-state") == "Waiting for attention"
    end

    test "keeps the state's icon beside its own words", %{doc: doc} do
      assert present?(doc, "#failed.armature-step-error .armature-step-state .armature-icon")
      assert text(doc, "#failed .armature-step-state") == "Needs attention"
    end

    test "announces a running step's own words", %{doc: doc} do
      assert text(doc, "#checking [role=status]") == "Checking"
    end

    test "keeps the list's word for a step without its own", %{doc: doc} do
      assert text(doc, "#plain .armature-step-state") == "Done"
    end

    test "a running step with its own words is still the current step", %{doc: doc} do
      assert present?(doc, "#checking[aria-current=step]")
    end
  end

  describe "a step_list of ordered stages with no states" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Molecules.step_list id="journey" label="Journey" numbered>
            <:step id="first" title="Describe the shop">What it does and where.</:step>
            <:step id="second" title="Shape the site" />
          </Molecules.step_list>
          """
        end)

      %{doc: doc}
    end

    test "shows no state words or marker", %{doc: doc} do
      refute present?(doc, "#journey .armature-step-state")
    end

    test "marks no step current", %{doc: doc} do
      refute present?(doc, "#journey [aria-current]")
    end

    test "keeps the numbers", %{doc: doc} do
      assert text(doc, "#second .armature-step-number") == "2"
    end

    test "keeps the titles", %{doc: doc} do
      assert text(doc, "#second .armature-step-title") == "Shape the site"
    end

    test "keeps a step's detail", %{doc: doc} do
      assert text(doc, "#first .armature-step-detail") == "What it does and where."
    end
  end

  test "a step's own words need a state" do
    assert_raise ArgumentError, ~r/state_text needs a state/, fn ->
      document(fn assigns ->
        ~H"""
        <Molecules.step_list label="Journey">
          <:step title="Describe the shop" state_text="Soon" />
        </Molecules.step_list>
        """
      end)
    end
  end
end
