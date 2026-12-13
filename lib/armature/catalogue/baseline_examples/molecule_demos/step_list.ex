defmodule Armature.Catalogue.BaselineExamples.MoleculeDemos.StepList do
  @moduledoc false
  # Step lists in every state, with a launch that advances a stage at a time.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.Layouts
  alias Armature.Components.Molecules

  @launch_stages [
    {"example-launch-copy", "Copy the system"},
    {"example-launch-agent", "Start the agent"},
    {"example-launch-check", "Check the address"},
    {"example-launch-open", "Open to visitors"}
  ]

  @impl true
  def examples do
    %{
      step_list: %{
        description:
          "A numbered launch in every state: done with a time in its detail, running and announced, waiting, and one that failed and says why. Advance moves the launch on a stage. Below it, a flow a person moves through, unnumbered, with the step they are on; checks whose steps say their state in their own words; and ordered stages with no state at all.",
        render: &step_list_demo/1
      }
    }
  end

  @impl true
  def init, do: %{launch_stage: 1}

  @impl true
  def events, do: ~w(example:launch-advance)

  @impl true
  def handle_event("example:launch-advance", _params, state),
    do: %{state | launch_stage: rem(state.launch_stage + 1, 4)}

  def handle_event(_event, _params, state), do: state

  defp step_list_demo(assigns) do
    assigns =
      assign(assigns,
        stages:
          @launch_stages
          |> Enum.with_index()
          |> Enum.map(fn {{id, title}, index} ->
            %{id: id, title: title, state: launch_state(index, assigns.state.launch_stage)}
          end)
      )

    ~H"""
    <Layouts.stack>
      <Molecules.step_list id="example-launch" label="Launch stages" numbered>
        <:step :for={stage <- @stages} id={stage.id} title={stage.title} state={stage.state}>
          <%= case stage.state do %>
            <% "done" -> %>
              Finished <Atoms.timestamp at={~U[2026-09-26 14:05:09Z]} />
            <% "running" -> %>
              Waiting for its first report.
            <% "error" -> %>
              The address did not answer within 30 seconds.
            <% _ -> %>
          <% end %>
        </:step>
      </Molecules.step_list>
      <Layouts.cluster>
        <Atoms.button
          id="example-launch-advance"
          variant="secondary"
          phx-click="example:launch-advance"
        >
          Advance
        </Atoms.button>
      </Layouts.cluster>
      <Molecules.step_list id="example-signup" label="Getting a number">
        <:step id="example-signup-area" title="Choose an area" state="done" />
        <:step id="example-signup-number" title="Pick a number" state="current" />
        <:step id="example-signup-confirm" title="Confirm" state="waiting" />
      </Molecules.step_list>
      <Molecules.step_list id="example-checks" label="Site checks">
        <:step id="example-checks-address" title="Point the address" state="done" />
        <:step
          id="example-checks-mail"
          title="Send a test email"
          state="error"
          state_text="Needs attention"
        >
          The mail server refused the message.
        </:step>
        <:step
          id="example-checks-renew"
          title="Renew the certificate"
          state="waiting"
          state_text="Waiting for attention"
        />
        <:step
          id="example-checks-backup"
          title="Restore a backup"
          state="waiting"
          state_text="Not yet verified"
        />
      </Molecules.step_list>
      <Molecules.step_list id="example-stages" label="How a site takes shape" numbered>
        <:step id="example-stages-describe" title="Describe the work">
          What you do and where you do it.
        </:step>
        <:step id="example-stages-shape" title="Shape the pages" />
        <:step id="example-stages-publish" title="Publish" />
      </Molecules.step_list>
    </Layouts.stack>
    """
  end

  # Stages before the launch's place are done and the one at it runs; the
  # third stage fails when the launch reaches it.
  defp launch_state(index, stage) when index < stage, do: "done"
  defp launch_state(2, 2), do: "error"
  defp launch_state(index, index), do: "running"
  defp launch_state(_index, _stage), do: "waiting"
end
