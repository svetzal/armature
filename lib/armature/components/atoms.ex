defmodule Armature.Components.Atoms do
  @moduledoc """
  Baseline atoms: the smallest named controls and labels.

  Atoms compose nothing beneath them. Give standalone controls a visible label
  or an accessible name; `Armature.Components.Molecules.field/1` supplies a
  label and validation relationships for form controls.
  """
  use Phoenix.Component
  import Phoenix.Component, except: [link: 1]

  alias Armature.Components.Attributes

  @tones Attributes.tones()
  @button_types Attributes.button_types()
  @button_variants Attributes.button_variants()
  @input_attributes Attributes.input()
  @select_attributes Attributes.select()
  @textarea_attributes Attributes.textarea()
  @month_names ~w(January February March April May June July August September October November December)

  @doc "An uppercase contextual label. It supplements a heading, rather than replacing it."
  attr(:rest, :global)
  slot(:inner_block, required: true)

  def eyebrow(assigns) do
    ~H"""
    <p class={["armature-eyebrow"]} {@rest}>{render_slot(@inner_block)}</p>
    """
  end

  @doc """
  A native button with a primary or secondary treatment and a visible name.

  `tone="error"` marks a destructive action, such as the confirm button of a
  `Armature.Components.Molecules.confirm_dialog/1`: a primary button takes the
  error fill and a secondary one the error text. Its words still say what it
  does.

  Set `busy` while the action the button started runs, and clear it when the
  action ends. A busy button keeps its size, its variant's colours and its
  name, and shows a spinner over its words. It is `aria-busy` and
  `aria-disabled`, stays a Tab stop and keeps focus, and sends no
  `phx-click` and submits no form. Report the outcome with a `notice` or a
  toast; the busy state is not announced.
  """
  attr(:type, :string, default: "button", values: @button_types)
  attr(:variant, :string, default: "primary", values: @button_variants)
  attr(:tone, :string, default: "neutral", values: ~w(neutral error))
  attr(:disabled, :boolean, default: false)
  attr(:busy, :boolean, default: false)
  attr(:rest, :global, include: ~w(form name value popovertarget))
  slot(:inner_block, required: true)

  def button(%{busy: true} = assigns) do
    assigns = assign(assigns, type: "button", rest: Map.delete(assigns.rest, :"phx-click"))

    ~H"""
    <button
      type={@type}
      disabled={@disabled}
      aria-busy="true"
      aria-disabled="true"
      class={button_classes(@variant, @tone)}
      {@rest}
      phx-no-format
    ><span class={["armature-button-words"]}>{render_slot(@inner_block)}</span></button>
    """
  end

  def button(assigns) do
    ~H"""
    <button
      type={@type}
      disabled={@disabled}
      class={button_classes(@variant, @tone)}
      {@rest}
      phx-no-format
    >{render_slot(@inner_block)}</button>
    """
  end

  defp button_classes(variant, tone),
    do: [
      "armature-button",
      "armature-button-#{variant}",
      tone == "error" && "armature-button-error"
    ]

  @doc """
  A turning ring that says something is loading.

  The spinner is a polite status named by `label`, "Loading" by default,
  in words hidden visually unless `show_label` is set. It is the icon size
  and the current text colour, and stands still with reduced motion. Inside
  a button, set the button's `busy` instead.
  """
  attr(:label, :string, default: "Loading")
  attr(:show_label, :boolean, default: false)
  attr(:rest, :global)

  def spinner(assigns) do
    ~H"""
    <span role="status" class={["armature-spinner"]} {@rest} phx-no-format><span class={["armature-spinner-ring"]} aria-hidden="true"></span><span class={[!@show_label && "armature-sr-only"]}>{@label}</span></span>
    """
  end

  @doc "A named link using Phoenix navigation, patching or an ordinary href."
  attr(:navigate, :string, default: nil)
  attr(:patch, :string, default: nil)
  attr(:href, :any, default: nil)
  attr(:class, :any, default: nil)
  attr(:replace, :boolean, default: false)
  attr(:method, :string, default: "get")
  attr(:rest, :global, include: ~w(download hreflang referrerpolicy rel target type))
  slot(:inner_block, required: true)

  def link(assigns) do
    ~H"""
    <Phoenix.Component.link
      navigate={@navigate}
      patch={@patch}
      href={@href}
      replace={@replace}
      method={@method}
      class={["armature-link", @class]}
      {@rest}
      phx-no-format
    >{render_slot(@inner_block)}</Phoenix.Component.link>
    """
  end

  @doc """
  A decorative glyph: a vendored icon by `name`, or the consumer's inline SVG in the slot.

  `name` is one of `Armature.Icons.names/0`. A literal unknown name warns at
  compile time and any unknown name raises `ArgumentError` when rendered.
  Supply either `name` or an inner SVG, not both. The icon is always hidden
  from assistive technology and drawn in `currentColor`; put the accessible
  name on the surrounding control.
  """
  attr(:name, :string, default: nil, values: [nil | Armature.Icons.names()])
  slot(:inner_block)

  def icon(%{name: nil, inner_block: []}) do
    raise ArgumentError, "icon needs a name or an inline SVG in its slot"
  end

  def icon(%{name: name, inner_block: [_ | _]}) when is_binary(name) do
    raise ArgumentError, "icon takes a name or an inline SVG, not both"
  end

  def icon(%{name: nil} = assigns) do
    ~H"""
    <span class={["armature-icon"]} aria-hidden="true">{render_slot(@inner_block)}</span>
    """
  end

  def icon(assigns) do
    assigns = assign(assigns, :glyph, Phoenix.HTML.raw(Armature.Icons.glyph!(assigns.name)))

    ~H"""
    <span class={["armature-icon"]} aria-hidden="true"><svg
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      stroke-width="2"
      stroke-linecap="round"
      stroke-linejoin="round"
      focusable="false"
    >{@glyph}</svg></span>
    """
  end

  @doc """
  A native input. Supply a label association or aria-label when used alone.

  A date, time or date and time (`datetime-local`) input carries the
  `ArmatureDateTime` hook from `armature-date-time.js`, which mutes it while
  every part is empty; register the hook in your LiveSocket.
  """
  attr(:id, :string, required: true)
  attr(:name, :string, default: nil)
  attr(:value, :any, default: nil)
  attr(:type, :string, default: "text")

  attr(:rest, :global, include: @input_attributes)

  def input(assigns) do
    ~H"""
    <input
      id={@id}
      name={@name}
      type={@type}
      value={
        if(@type == "checkbox", do: @value, else: Phoenix.HTML.Form.normalize_value(@type, @value))
      }
      class={["armature-input"]}
      phx-hook={@type in ~w(date time datetime-local) && "ArmatureDateTime"}
      {@rest}
    />
    """
  end

  @doc "A native select with options and an optional empty prompt. Supply a label when used alone."
  attr(:id, :string, required: true)
  attr(:name, :string, default: nil)
  attr(:value, :any, default: nil)
  attr(:options, :list, default: [])
  attr(:prompt, :string, default: nil)
  attr(:multiple, :boolean, default: false)
  attr(:rest, :global, include: @select_attributes)

  def select(assigns) do
    ~H"""
    <%!-- The wrapper draws the chevron; a select cannot hold generated content. --%>
    <span class={["armature-select-wrap"]}>
      <select id={@id} name={@name} multiple={@multiple} class={["armature-select"]} {@rest}>
        <option :if={@prompt} value="">{@prompt}</option>
        {Phoenix.HTML.Form.options_for_select(@options, @value)}
      </select>
    </span>
    """
  end

  @doc "A native multiline text control. Supply a label association or aria-label when used alone."
  attr(:id, :string, required: true)
  attr(:name, :string, default: nil)
  attr(:value, :any, default: nil)

  attr(:rest, :global, include: @textarea_attributes)

  def textarea(assigns) do
    ~H"""
    <textarea id={@id} name={@name} class={["armature-textarea"]} {@rest}>{Phoenix.HTML.Form.normalize_value("textarea", @value)}</textarea>
    """
  end

  @doc """
  A native label bound to the control named by `for`.

  Set `visually_hidden` when the surrounding design already makes the control's
  purpose plain: the label then names the control for assistive technology only.
  """
  attr(:for, :string, required: true)
  attr(:visually_hidden, :boolean, default: false)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  def label(assigns) do
    ~H"""
    <label for={@for} class={["armature-label", @visually_hidden && "armature-sr-only"]} {@rest}>{render_slot(
      @inner_block
    )}</label>
    """
  end

  @doc """
  One action in a menu: a native button with the `menuitem` role.

  `tone="error"` marks a destructive action. `disabled` keeps the item
  focusable, as the menu pattern expects, with `aria-disabled="true"`; give a
  disabled item no `phx-click`. `Armature.Components.Organisms.action_menu/1`
  renders its items with this atom.
  """
  attr(:tone, :string, default: "neutral", values: ~w(neutral error))
  attr(:disabled, :boolean, default: false)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  def menu_item(assigns) do
    ~H"""
    <button
      type="button"
      role="menuitem"
      class={["armature-menu-item", @tone == "error" && "armature-menu-item-error"]}
      aria-disabled={@disabled && "true"}
      {@rest}
    >
      {render_slot(@inner_block)}
    </button>
    """
  end

  @doc """
  A disclosure button that shows or hides the content it controls.

  A native button that spans its row, with a chevron at its inline start.
  `expanded` sets `aria-expanded` and turns the chevron from the inline end
  to down; `controls` is the id of the content. The application owns
  `expanded`: handle the button's `phx-click` and redraw. Its words name it.
  `Armature.Components.Molecules.collapsible/1` renders its button with this
  atom.
  """
  attr(:expanded, :boolean, default: false)
  attr(:controls, :string, required: true)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  def disclosure(assigns) do
    ~H"""
    <button
      type="button"
      class={["armature-disclosure"]}
      aria-expanded={to_string(@expanded)}
      aria-controls={@controls}
      {@rest}
    >
      <span>{render_slot(@inner_block)}</span>
    </button>
    """
  end

  @doc """
  One day in a calendar grid: a gridcell that holds a button named by the
  day number.

  `selected` marks the gridcell selected, `today` marks the button as the
  current date, and `disabled` makes the button `aria-disabled`: it stays
  focusable and should carry no action. `tab_stop` makes the button the
  grid's Tab stop; every other day takes `tabindex="-1"`. An `outside` day
  belongs to an adjacent month: it shows its number, hidden from assistive
  technology, and is not a button. The button carries `data-date` with the
  ISO date. `Armature.Components.Organisms.calendar/1` renders its days with
  this atom.
  """
  attr(:date, Date, required: true)
  attr(:outside, :boolean, default: false)
  attr(:selected, :boolean, default: false)
  attr(:today, :boolean, default: false)
  attr(:disabled, :boolean, default: false)
  attr(:tab_stop, :boolean, default: false)
  attr(:rest, :global)

  def calendar_day(%{outside: true} = assigns) do
    ~H"""
    <td class={["armature-calendar-cell"]}>
      <span class={["armature-calendar-outside"]} aria-hidden="true">{@date.day}</span>
    </td>
    """
  end

  def calendar_day(assigns) do
    ~H"""
    <td class={["armature-calendar-cell"]} aria-selected={to_string(@selected)}>
      <button
        type="button"
        class={["armature-calendar-day"]}
        tabindex={if(@tab_stop, do: "0", else: "-1")}
        aria-current={@today && "date"}
        aria-disabled={@disabled && "true"}
        data-date={Date.to_iso8601(@date)}
        {@rest}
      >
        {@date.day}
      </button>
    </td>
    """
  end

  @doc """
  One tab in a tab list: a native button with the `tab` role.

  `selected` sets `aria-selected` and makes the tab the tab list's Tab stop;
  every other tab takes `tabindex="-1"`. `controls` is the id of the tab's
  panel. `Armature.Components.Organisms.tabs/1` renders its tabs with this
  atom.
  """
  attr(:selected, :boolean, default: false)
  attr(:controls, :string, required: true)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  def tab(assigns) do
    ~H"""
    <button
      type="button"
      role="tab"
      class={["armature-tab"]}
      aria-selected={to_string(@selected)}
      aria-controls={@controls}
      tabindex={if @selected, do: "0", else: "-1"}
      {@rest}
    >
      {render_slot(@inner_block)}
    </button>
    """
  end

  @doc """
  A labelled progress bar on the native `progress` element.

  With a `value`, progress is determinate: the bar fills to `value` out of
  `max` (default 100), and the label row shows `value_label`, which defaults
  to the rounded percentage, such as "40%". The same words are the bar's
  value text. Without a `value`, progress is indeterminate and a short
  segment moves along the track. `label` names the bar. Progress is not a
  live region; report the outcome with a notice or toast.
  """
  attr(:id, :string, required: true)
  attr(:label, :string, required: true)
  attr(:value, :any, default: nil)
  attr(:max, :any, default: 100)
  attr(:value_label, :string, default: nil)
  attr(:rest, :global)

  def progress(assigns) do
    assigns =
      assign(assigns,
        value_words:
          assigns.value &&
            (assigns.value_label || "#{round(assigns.value / assigns.max * 100)}%")
      )

    ~H"""
    <div id={@id} class={["armature-progress"]} {@rest}>
      <div class={["armature-progress-label"]}>
        <span id={@id <> "-label"}>{@label}</span>
        <span :if={@value_words} class={["armature-progress-value"]} aria-hidden="true">
          {@value_words}
        </span>
      </div>
      <progress
        id={@id <> "-bar"}
        aria-labelledby={@id <> "-label"}
        value={@value}
        max={@max}
        aria-valuetext={@value_words}
      >
        {@value_words}
      </progress>
    </div>
    """
  end

  @doc """
  A labelled meter on the native `meter` element: a value in a known range,
  such as disk use or a score.

  `value` lies between `min` and `max` (default 0 and 100). The label row
  shows `value_label`, which defaults to the rounded percentage of the range,
  such as "72%"; the same words are the meter's value text. Give the words
  the tone's meaning too, such as "18 GB free, low", because the colour is
  never the only cue.

  With no `low`, `high` or `optimum` the meter is neutral. With any of them,
  its tone follows HTML's meter element: `low` and `high` divide the range
  into three regions; the region holding `optimum` is good, the region next
  to it fair, and the region furthest from it poor. A meter is not a live
  region and does not move on its own.
  """
  attr(:id, :string, required: true)
  attr(:label, :string, required: true)
  attr(:value, :any, required: true)
  attr(:min, :any, default: 0)
  attr(:max, :any, default: 100)
  attr(:low, :any, default: nil)
  attr(:high, :any, default: nil)
  attr(:optimum, :any, default: nil)
  attr(:value_label, :string, default: nil)
  attr(:rest, :global)

  def meter(assigns) do
    assigns =
      assign(assigns,
        tone: meter_tone(assigns),
        value_words: assigns.value_label || meter_percentage(assigns)
      )

    ~H"""
    <div id={@id} class={["armature-meter", "armature-meter-#{@tone}"]} {@rest}>
      <div class={["armature-meter-label"]}>
        <span id={@id <> "-label"}>{@label}</span>
        <span class={["armature-meter-value"]} aria-hidden="true">{@value_words}</span>
      </div>
      <meter
        id={@id <> "-bar"}
        aria-labelledby={@id <> "-label"}
        value={@value}
        min={@min}
        max={@max}
        low={@low}
        high={@high}
        optimum={@optimum}
        aria-valuetext={@value_words}
      >
        {@value_words}
      </meter>
    </div>
    """
  end

  defp meter_percentage(%{value: value, min: min, max: max}) when max > min,
    do: "#{round((min(max(value, min), max) - min) / (max - min) * 100)}%"

  defp meter_percentage(_assigns), do: "0%"

  # HTML's meter regions: low and high default to the ends and are held in
  # the range, and the optimum defaults to the middle.
  defp meter_tone(%{low: nil, high: nil, optimum: nil}), do: "neutral"

  defp meter_tone(assigns) do
    %{value: value, min: min, max: max} = assigns
    value = value |> max(min) |> min(max)
    low = (assigns.low || min) |> max(min) |> min(max)
    high = (assigns.high || max) |> max(low) |> min(max)
    optimum = (assigns.optimum || (min + max) / 2) |> max(min) |> min(max)

    cond do
      optimum < low -> meter_region(value, low, high, ~w(good fair poor))
      optimum > high -> meter_region(value, low, high, ~w(poor fair good))
      value >= low and value <= high -> "good"
      true -> "fair"
    end
  end

  defp meter_region(value, low, _high, [below, _between, _above]) when value < low, do: below
  defp meter_region(value, _low, high, [_below, _between, above]) when value > high, do: above
  defp meter_region(_value, _low, _high, [_below, between, _above]), do: between

  @doc """
  A moment in words, as a `<time>` whose `datetime` carries the exact
  moment for machines.

  `at` is a `DateTime`, a `NaiveDateTime` (taken as UTC), a `Date`, an ISO
  8601 string such as recorded evidence, or nil. Every moment shows in UTC,
  in one of three forms, `format`:

    * `"date"`: "September 26, 2026"
    * `"datetime"`, the default: "September 26, 2026, 14:05 UTC"
    * `"precise"`: "September 26, 2026, 14:05:09 UTC"

  Set `relative` for how long ago or how far ahead, such as "5 minutes
  ago", followed by the exact moment in `format`, in parentheses, so every
  reader has it without hovering. A relative timestamp needs an `id` and
  `now`, the moment it counts from: the time of the render, taken in your
  LiveView. The `ArmatureTimestamp` hook then keeps the words current in
  the browser, with no redraw. A day without a time has no relative form.

  Put your own words in the slot, such as a shorter form or a translation,
  in place of the format; the exact moment still goes to `datetime`.
  `label` comes before the words, such as "Observed". With no moment the
  timestamp shows `missing_text` ("Not recorded") and no label; a string
  that is not a moment shows as it was recorded.

  The other words are parameters too: `month_names` (January to December),
  `utc_text`, `just_now_text`, `past_text` and `future_text` (with
  `%{amount}`), and `minute_text`, `minutes_text`, `hour_text`,
  `hours_text`, `day_text` and `days_text` (the plurals with `%{count}`).
  """
  attr(:at, :any, required: true)
  attr(:format, :string, default: "datetime", values: ~w(date datetime precise))
  attr(:relative, :boolean, default: false)
  attr(:now, DateTime, default: nil)
  attr(:id, :string, default: nil)
  attr(:label, :string, default: nil)
  attr(:missing_text, :string, default: "Not recorded")
  attr(:month_names, :list, default: @month_names)
  attr(:utc_text, :string, default: "UTC")
  attr(:just_now_text, :string, default: "just now")
  attr(:past_text, :string, default: "%{amount} ago")
  attr(:future_text, :string, default: "in %{amount}")
  attr(:minute_text, :string, default: "1 minute")
  attr(:minutes_text, :string, default: "%{count} minutes")
  attr(:hour_text, :string, default: "1 hour")
  attr(:hours_text, :string, default: "%{count} hours")
  attr(:day_text, :string, default: "1 day")
  attr(:days_text, :string, default: "%{count} days")
  attr(:rest, :global)
  slot(:inner_block)

  def timestamp(assigns) do
    moment = Armature.Timestamp.moment(assigns.at)
    check_timestamp!(moment, assigns)

    assigns =
      assign(assigns,
        moment: moment,
        class: ["armature-timestamp", assigns.rest[:class]],
        rest: Map.delete(assigns.rest, :class),
        machine: Armature.Timestamp.machine(moment),
        exact: timestamp_exact(moment, assigns),
        relative_words: timestamp_relative(moment, assigns)
      )

    timestamp_markup(assigns)
  end

  # One clause per form, each a single line of markup, so a timestamp among
  # words that keep their line breaks (a message, a marker) adds none.
  defp timestamp_markup(%{moment: :missing} = assigns) do
    ~H"""
    <span class={[@class, "armature-timestamp-missing"]} {@rest} phx-no-format>{@missing_text}</span>
    """
  end

  defp timestamp_markup(%{moment: {:recorded, recorded}} = assigns) do
    assigns = assign(assigns, :recorded, recorded)

    ~H"""
    <span class={@class} {@rest} phx-no-format>{timestamp_prefix(@label)}{@recorded}</span>
    """
  end

  defp timestamp_markup(%{label: nil} = assigns) do
    ~H"""
    <.timestamp_time
      rest={Map.put(@rest, :class, @class)}
      {timestamp_time_assigns(assigns)}
      phx-no-format
    >{render_slot(@inner_block)}</.timestamp_time>
    """
  end

  defp timestamp_markup(assigns) do
    ~H"""
    <span class={@class} {@rest} phx-no-format>{@label} <.timestamp_time rest={%{}} {timestamp_time_assigns(assigns)}>{render_slot(@inner_block)}</.timestamp_time></span>
    """
  end

  attr(:id, :string)
  attr(:machine, :string, required: true)
  attr(:exact, :string)
  attr(:relative, :string)
  attr(:words, :map)
  attr(:own, :boolean)
  attr(:rest, :map)
  slot(:inner_block)

  defp timestamp_time(%{relative: nil} = assigns) do
    ~H"""
    <time id={@id} datetime={@machine} {@rest} phx-no-format>{if @own, do: render_slot(@inner_block), else: @exact}</time>
    """
  end

  defp timestamp_time(assigns) do
    ~H"""
    <time
      id={@id}
      datetime={@machine}
      phx-hook="ArmatureTimestamp"
      phx-update="ignore"
      data-at={@machine}
      data-exact={@exact}
      data-just-now={@words.just_now_text}
      data-past={@words.past_text}
      data-future={@words.future_text}
      data-minute={@words.minute_text}
      data-minutes={@words.minutes_text}
      data-hour={@words.hour_text}
      data-hours={@words.hours_text}
      data-day={@words.day_text}
      data-days={@words.days_text}
      {@rest}
      phx-no-format
    ><span class="armature-timestamp-relative">{@relative}</span> <span class="armature-timestamp-exact">{@exact}</span></time>
    """
  end

  @timestamp_words ~w(just_now_text past_text future_text minute_text minutes_text hour_text hours_text day_text days_text)a

  defp timestamp_time_assigns(assigns) do
    %{
      id: assigns.id,
      machine: assigns.machine,
      exact: assigns.exact,
      relative: assigns.relative_words,
      words: Map.take(assigns, @timestamp_words),
      own: assigns.inner_block != []
    }
  end

  defp timestamp_exact(moment, %{relative: true} = assigns),
    do:
      "(" <> Armature.Timestamp.absolute(moment, assigns.format, timestamp_words(assigns)) <> ")"

  defp timestamp_exact({kind, _} = moment, assigns) when kind in [:moment, :day],
    do: Armature.Timestamp.absolute(moment, assigns.format, timestamp_words(assigns))

  defp timestamp_exact(_moment, _assigns), do: nil

  defp timestamp_relative({:moment, at}, %{relative: true} = assigns),
    do: Armature.Timestamp.relative(at, assigns.now, assigns)

  defp timestamp_relative(_moment, _assigns), do: nil

  defp timestamp_words(assigns), do: Map.take(assigns, [:month_names, :utc_text])

  defp timestamp_prefix(nil), do: nil
  defp timestamp_prefix(label), do: label <> " "

  defp check_timestamp!({:moment, _}, %{relative: true, now: nil}),
    do: raise(ArgumentError, "a relative timestamp needs `now`, the moment it counts from")

  defp check_timestamp!({:moment, _}, %{relative: true, id: nil}),
    do: raise(ArgumentError, "a relative timestamp needs an `id` for its hook")

  defp check_timestamp!({:moment, _}, %{relative: true, inner_block: [_ | _]}),
    do: raise(ArgumentError, "a timestamp takes its own words or `relative`, not both")

  defp check_timestamp!({:day, _}, %{relative: true}),
    do: raise(ArgumentError, "a day without a time has no relative form")

  defp check_timestamp!(_moment, _assigns), do: :ok

  @doc "A compact status badge. Its label must express the meaning independently of its tone."
  attr(:label, :string, required: true)
  attr(:tone, :string, default: "neutral", values: @tones)
  attr(:rest, :global)

  def status(assigns) do
    ~H"""
    <span class={["armature-status", "armature-tone-#{@tone}"]} {@rest}>{@label}</span>
    """
  end
end
