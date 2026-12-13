defmodule Armature.Catalogue.BaselineExamples.MoleculeDemos.Trace do
  @moduledoc false
  # A finished trace and one that is still working.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.Layouts
  alias Armature.Components.Molecules

  @working_titles ["Look up the customer", "Check the open invoices", "Draft the reply"]

  @impl true
  def examples do
    %{
      trace: %{
        description:
          "A reply carries the trace of its steps in its note, collapsed until opened. Each step with details is a disclosure of its own; one step failed and says so in words. The second trace is still working: Next step finishes the running step and starts the next, and its words follow along.",
        render: &trace_demo/1
      }
    }
  end

  @impl true
  def init do
    %{
      trace_open: MapSet.new(),
      working_steps: [
        %{id: "example-working-request", title: "Read the request", state: "done"},
        %{id: "example-working-customer", title: "Look up the customer", state: "running"}
      ]
    }
  end

  @impl true
  def events, do: ~w(example:trace-toggle example:trace-next)

  @impl true
  def handle_event("example:trace-toggle", %{"id" => id}, state)
      when id in ~w(example-trace example-trace-invoices example-trace-quote example-trace-bank example-working) do
    %{state | trace_open: toggle(state.trace_open, id)}
  end

  def handle_event("example:trace-next", _params, state),
    do: %{state | working_steps: next_working_step(state.working_steps)}

  def handle_event(_event, _params, state), do: state

  defp toggle(set, id),
    do: if(MapSet.member?(set, id), do: MapSet.delete(set, id), else: MapSet.put(set, id))

  # Finish the running step and start the next, until every title is done.
  defp next_working_step(steps) do
    finished = Enum.map(steps, &%{&1 | state: "done"})

    case Enum.at(@working_titles, length(steps) - 1) do
      nil ->
        finished

      title ->
        id = "example-working-" <> (title |> String.downcase() |> String.replace(" ", "-"))
        finished ++ [%{id: id, title: title, state: "running"}]
    end
  end

  defp trace_demo(assigns) do
    assigns =
      assign(assigns,
        open: &MapSet.member?(assigns.state.trace_open, &1),
        working_label: working_label(assigns.state.working_steps)
      )

    ~H"""
    <Layouts.stack>
      <Molecules.message
        id="example-trace-message"
        from="Bookkeeping assistant"
        time="10:46"
        datetime="2027-03-04T10:46:00Z"
        body="Northwind owes $4,800 for the panel upgrade. I used last week's bank balance, because the bank feed did not answer."
      >
        <:note>
          <Molecules.trace
            id="example-trace"
            label="Worked through 3 steps"
            open={@open.("example-trace")}
            event="example:trace-toggle"
            step_event="example:trace-toggle"
          >
            <:step
              id="example-trace-invoices"
              title="Searched the March invoices"
              state="done"
              open={@open.("example-trace-invoices")}
            >
              <p>Found 14 invoices; 2 are unpaid.</p>
            </:step>
            <:step
              id="example-trace-quote"
              title="Read the Northwind quote"
              state="done"
              open={@open.("example-trace-quote")}
            >
              <p>Quote Q-2207: panel upgrade, $4,800, accepted on 2 March.</p>
            </:step>
            <:step
              id="example-trace-bank"
              title="Checked the bank feed"
              state="error"
              open={@open.("example-trace-bank")}
            >
              <p>The bank feed did not answer within 30 seconds.</p>
            </:step>
          </Molecules.trace>
        </:note>
      </Molecules.message>
      <Molecules.trace
        id="example-working"
        label={@working_label}
        open={@open.("example-working")}
        event="example:trace-toggle"
      >
        <:step :for={step <- @state.working_steps} id={step.id} title={step.title} state={step.state} />
      </Molecules.trace>
      <div>
        <Atoms.button id="example-trace-next" variant="secondary" phx-click="example:trace-next">
          Next step
        </Atoms.button>
      </div>
    </Layouts.stack>
    """
  end

  defp working_label(steps) do
    case Enum.find(steps, &(&1.state == "running")) do
      nil -> "Worked through #{length(steps)} steps"
      step -> "Working: " <> step.title
    end
  end
end
