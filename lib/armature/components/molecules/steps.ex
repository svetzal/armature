defmodule Armature.Components.Molecules.Steps do
  @moduledoc false
  # The trace and the step list, which share one step row.
  # `Armature.Components.Molecules` declares the contract.
  use Phoenix.Component

  alias Armature.Components.Atoms

  def trace(assigns) do
    assigns =
      assign(assigns, :words, %{
        "running" => assigns.running_text,
        "done" => assigns.done_text,
        "error" => assigns.error_text
      })

    ~H"""
    <div id={@id} class={["armature-trace"]} {@rest}>
      <Atoms.disclosure
        id={@id <> "-button"}
        expanded={@open}
        controls={@id <> "-steps"}
        phx-click={@event}
        phx-value-id={@id}
      >
        {@label}
      </Atoms.disclosure>
      <ol
        :if={@open}
        id={@id <> "-steps"}
        class={["armature-step-list", "armature-trace-steps"]}
        role="list"
      >
        <.step
          :for={step <- @step}
          id={step.id}
          title={step.title}
          state={step.state}
          words={@words}
        >
          <:control :if={step.inner_block}>
            <Atoms.disclosure
              id={step.id <> "-button"}
              expanded={step[:open] == true}
              controls={step.id <> "-details"}
              phx-click={@step_event}
              phx-value-id={step.id}
            >
              {step.title}
            </Atoms.disclosure>
          </:control>
          <div
            :if={step.inner_block && step[:open] == true}
            id={step.id <> "-details"}
            class={["armature-trace-details"]}
          >
            {render_slot(step)}
          </div>
        </.step>
      </ol>
    </div>
    """
  end

  def step_list(assigns) do
    if Enum.any?(assigns.step, &(&1[:state_text] && !&1[:state])) do
      raise ArgumentError, "a step's state_text needs a state"
    end

    assigns =
      assign(assigns,
        current: current_step(assigns.step),
        words: %{
          "waiting" => assigns.waiting_text,
          "current" => assigns.current_text,
          "running" => assigns.running_text,
          "done" => assigns.done_text,
          "error" => assigns.error_text
        }
      )

    ~H"""
    <ol
      id={@id}
      class={["armature-step-list", @numbered && "armature-step-list-numbered"]}
      aria-label={@label}
      role="list"
      {@rest}
    >
      <.step
        :for={{step, index} <- Enum.with_index(@step)}
        id={step[:id]}
        title={step.title}
        state={step[:state]}
        state_text={step[:state_text]}
        number={if @numbered, do: index + 1}
        current={index == @current}
        words={@words}
      >
        <div :if={step.inner_block} class={["armature-step-detail"]}>{render_slot(step)}</div>
      </.step>
    </ol>
    """
  end

  # One step of step_list/1 and trace/1, so their rows, states, icons and
  # words cannot drift apart. A `control`, such as a disclosure, stands in
  # place of the title; the inner block follows the row.
  attr(:id, :string, default: nil)
  attr(:title, :string, required: true)
  attr(:state, :string, default: nil)
  attr(:state_text, :string, default: nil)
  attr(:number, :integer, default: nil)
  attr(:current, :boolean, default: false)
  attr(:words, :map, required: true)
  slot(:control)
  slot(:inner_block)

  defp step(assigns) do
    assigns = assign(assigns, :said, assigns.state_text || assigns.words[assigns.state])

    ~H"""
    <li
      id={@id}
      class={["armature-step", @state && "armature-step-#{@state}"]}
      aria-current={if @current, do: "step"}
    >
      <div class={["armature-step-row"]}>
        <span :if={@number} class={["armature-step-number"]}>{@number}</span>
        {render_slot(@control)}
        <span :if={@control == []} class={["armature-step-title"]}>{@title}</span>
        <span :if={@state} class={["armature-step-state"]}>
          <Atoms.spinner :if={@state == "running"} label={@said} show_label />
          <Atoms.icon :if={@state == "done"} name="check" />
          <Atoms.icon :if={@state == "error"} name="circle-alert" />
          <span
            :if={@state in ~w(waiting current)}
            class={["armature-step-icon-space"]}
            aria-hidden="true"
          ></span>
          <span :if={@state != "running"}>{@said}</span>
        </span>
      </div>
      {render_slot(@inner_block)}
    </li>
    """
  end

  # The current step: the one whose state is current, or else the first
  # running one.
  defp current_step(steps) do
    Enum.find_index(steps, &(&1[:state] == "current")) ||
      Enum.find_index(steps, &(&1[:state] == "running"))
  end
end
