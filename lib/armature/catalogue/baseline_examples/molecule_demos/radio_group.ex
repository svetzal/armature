defmodule Armature.Catalogue.BaselineExamples.MoleculeDemos.RadioGroup do
  @moduledoc false
  # Radio groups in the list and cards layouts.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Components.Layouts
  alias Armature.Components.Molecules

  @impl true
  def examples do
    %{
      radio_group: %{
        description:
          "Arrow keys move and choose, and wrap; Collect in store is disabled and skipped. Plan is the cards layout: each card describes its choice, a click anywhere on it checks it, and Enterprise is disabled. Reminders describes one option in the list layout. Contact has no choice yet and shows an error.",
        render: &radio_group_demo/1
      }
    }
  end

  @impl true
  def init do
    %{
      delivery: "standard",
      plan: "starter"
    }
  end

  @impl true
  def events, do: ~w(example:delivery example:plan)

  @impl true
  def handle_event("example:delivery", %{"delivery" => delivery}, state)
      when delivery in ~w(standard express overnight),
      do: %{state | delivery: delivery}

  def handle_event("example:plan", %{"plan" => plan}, state)
      when plan in ~w(starter team),
      do: %{state | plan: plan}

  def handle_event(_event, _params, state), do: state

  attr(:state, :map, required: true)

  defp radio_group_demo(assigns) do
    ~H"""
    <Layouts.stack>
      <.form for={%{}} id="example-radio-form" phx-change="example:delivery">
        <Layouts.stack>
          <Molecules.radio_group
            id="example-delivery"
            name="delivery"
            label="Delivery"
            hint="Express arrives the next working day."
            value={@state.delivery}
            options={[
              {"Standard", "standard"},
              {"Express", "express"},
              [key: "Collect in store", value: "collect", disabled: true],
              {"Overnight", "overnight"}
            ]}
          />
          <p role="status">Delivery: {@state.delivery}.</p>
        </Layouts.stack>
      </.form>
      <.form for={%{}} id="example-plan-form" phx-change="example:plan">
        <Layouts.stack>
          <Molecules.radio_group
            id="example-plan"
            name="plan"
            label="Plan"
            layout="cards"
            value={@state.plan}
            options={[
              [key: "Starter", value: "starter", description: "One site and email support."],
              [
                key: "Team",
                value: "team",
                description: "Five sites, shared logins and phone support."
              ],
              [
                key: "Enterprise",
                value: "enterprise",
                description: "Talk to us first; it needs a contract.",
                disabled: true
              ]
            ]}
          />
          <p role="status">Plan: {@state.plan}.</p>
        </Layouts.stack>
      </.form>
      <.form for={%{}} id="example-reminder-form">
        <Molecules.radio_group
          id="example-reminder"
          name="reminder"
          label="Reminders"
          value="day"
          options={[
            [key: "A day before", value: "day", description: "Sent at 9:00 the day before."],
            [key: "An hour before", value: "hour"]
          ]}
        />
      </.form>
      <.form for={%{}} id="example-contact-form">
        <Molecules.radio_group
          id="example-contact"
          name="contact"
          label="Contact"
          options={[{"Email", "email"}, {"Phone", "phone"}, {"Post", "post"}]}
          errors={["Choose how to contact you."]}
        />
      </.form>
    </Layouts.stack>
    """
  end
end
