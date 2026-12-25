defmodule Armature.Components.Organisms.Dates do
  @moduledoc false
  # The month calendar and the date picker that opens it.
  # `Armature.Components.Organisms` declares the contract.
  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.FieldBinding
  alias Armature.Components.Molecules
  alias Phoenix.LiveView.JS

  def calendar(assigns) do
    month = Armature.Calendar.bound_month(assigns.month, assigns.min, assigns.max)

    assigns =
      assign(assigns,
        month: month,
        first_month: Armature.Calendar.boundary_month?(month, assigns.min, :min),
        last_month: Armature.Calendar.boundary_month?(month, assigns.max, :max),
        weeks: Armature.Calendar.weeks(month, assigns.week_start),
        columns: Armature.Calendar.weekday_order(assigns.week_start),
        tab_stop:
          Armature.Calendar.tab_stop(
            month,
            assigns.selected,
            assigns.today,
            assigns.min,
            assigns.max
          ),
        heading: "#{Enum.at(assigns.month_names, month.month - 1)} #{month.year}"
      )

    ~H"""
    <div
      id={@id}
      class={["armature-calendar"]}
      phx-hook="ArmatureCalendar"
      data-navigate-event={@navigate_event}
      data-week-start={@week_start}
      data-month={Date.to_iso8601(@month)}
      data-min={@min && Date.to_iso8601(@min)}
      data-max={@max && Date.to_iso8601(@max)}
      {@rest}
    >
      <div class={["armature-calendar-header"]}>
        <Molecules.icon_button
          id={@id <> "-previous"}
          icon="chevron-left"
          label={@previous_label}
          phx-click={!@first_month && @navigate_event}
          phx-value-id={!@first_month && @id}
          phx-value-month={
            !@first_month && Date.to_iso8601(Armature.Calendar.shift_month(@month, -1))
          }
          aria-disabled={@first_month && "true"}
        />
        <h2 id={@id <> "-heading"} class={["armature-calendar-heading"]} aria-live="polite">
          {@heading}
        </h2>
        <Molecules.icon_button
          id={@id <> "-next"}
          icon="chevron-right"
          label={@next_label}
          phx-click={!@last_month && @navigate_event}
          phx-value-id={!@last_month && @id}
          phx-value-month={!@last_month && Date.to_iso8601(Armature.Calendar.shift_month(@month, 1))}
          aria-disabled={@last_month && "true"}
        />
      </div>
      <table
        id={@id <> "-grid"}
        role="grid"
        aria-labelledby={@id <> "-heading"}
        class={["armature-calendar-grid"]}
      >
        <thead>
          <tr>
            <th
              :for={day <- @columns}
              scope="col"
              abbr={Enum.at(@weekday_names, day - 1)}
              class={["armature-calendar-weekday"]}
            >
              {Enum.at(@weekday_abbreviations, day - 1)}
            </th>
          </tr>
        </thead>
        <tbody>
          <tr :for={week <- @weeks}>
            <%= for date <- week do %>
              <% enabled = Armature.Calendar.in_range?(date, @min, @max) %>
              <Atoms.calendar_day
                date={date}
                outside={date.month != @month.month}
                selected={date == @selected}
                today={date == @today}
                disabled={!enabled}
                tab_stop={date == @tab_stop}
                phx-click={enabled && @event}
                phx-value-id={enabled && @event && @id}
                phx-value-date={enabled && @event && Date.to_iso8601(date)}
              />
            <% end %>
          </tr>
        </tbody>
      </table>
    </div>
    """
  end

  def date_picker(assigns) do
    assigns = FieldBinding.resolve(assigns, "date_picker")
    selected = Armature.Calendar.parse(assigns.value)

    assigns =
      assign(assigns,
        selected: selected,
        shown_month: assigns.month || selected || assigns.today,
        min_date: Armature.Calendar.parse(assigns.min),
        max_date: Armature.Calendar.parse(assigns.max)
      )

    ~H"""
    <div id={@id <> "-picker"} class={["armature-date-picker"]} phx-hook="ArmatureDatePicker">
      <Molecules.field
        id={@id}
        name={@name}
        value={@value}
        type="date"
        label={@label}
        hint={@hint}
        errors={@errors}
        min={@min}
        max={@max}
        {@rest}
      >
        <:trailing>
          <Molecules.icon_button
            id={@id <> "-open"}
            icon="calendar"
            label={@picker_label}
            popovertarget={@id <> "-dialog"}
            aria-haspopup="dialog"
            aria-expanded="false"
            aria-controls={@id <> "-dialog"}
            phx-mounted={JS.ignore_attributes(["aria-expanded"])}
          />
          <div
            id={@id <> "-dialog"}
            class={["armature-date-picker-dialog"]}
            phx-mounted={JS.ignore_attributes(["style"])}
            popover="auto"
            role="dialog"
            aria-modal="true"
            aria-label={@picker_label}
          >
            <.calendar
              id={@id <> "-calendar"}
              month={@shown_month}
              today={@today}
              selected={@selected}
              min={@min_date}
              max={@max_date}
              week_start={@week_start}
              navigate_event={@navigate_event}
              month_names={@month_names}
              weekday_names={@weekday_names}
              weekday_abbreviations={@weekday_abbreviations}
              previous_label={@previous_label}
              next_label={@next_label}
              event={nil}
              rest={%{}}
            />
          </div>
        </:trailing>
      </Molecules.field>
    </div>
    """
  end
end
