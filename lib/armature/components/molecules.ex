defmodule Armature.Components.Molecules do
  @moduledoc """
  Baseline molecules: small groups of atoms and layouts with one job each,
  such as a labelled field, a notice or paging controls.
  """
  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.Attributes
  alias Armature.Components.Layouts
  alias Phoenix.LiveView.JS

  @tones Attributes.tones()
  @button_types Attributes.button_types()
  @button_variants Attributes.button_variants()
  @themes Armature.Components.themes()

  # field/1 declares `multiple` itself, so it is not forwarded through `rest`.
  @field_attributes Attributes.controls() -- ~w(multiple)
  @paging_attributes Attributes.paging()
  @toolbar_attributes Attributes.toolbar()

  @doc """
  A page's h1 with an optional contextual eyebrow, description and actions or status.
  `description` is a muted sentence below the title that says what the page
  is for. Supply a unique `id` as the skip-link target. `rest` forwards focus commands
  to the focusable heading, so consumers can recover focus after navigation.
  """
  attr(:id, :string, required: true)
  attr(:title, :string, required: true)
  attr(:eyebrow, :string, default: nil)
  attr(:description, :string, default: nil)
  attr(:rest, :global)
  slot(:actions)

  def page_heading(assigns) do
    ~H"""
    <div class={["armature-page-heading"]}>
      <Layouts.cluster>
        <div>
          <Atoms.eyebrow :if={@eyebrow}>{@eyebrow}</Atoms.eyebrow>
          <h1 id={@id} tabindex="-1" {@rest}>{@title}</h1>
          <p :if={@description} class="armature-page-heading-description">{@description}</p>
        </div>
        <div :if={@actions != []}>{render_slot(@actions)}</div>
      </Layouts.cluster>
    </div>
    """
  end

  @doc """
  A three-way System/Light/Dark pill toggle built from native radios.

  A fieldset whose legend carries `label` (default "Theme") groups three
  radios named `theme` with the values `"auto"`, `"light"` and `"dark"`. Each
  choice shows an icon (a monitor, a sun, a moon) and has a name in words.
  The names are the caller's: `auto_label`, `light_label` and `dark_label`
  (default "System", "Light" and "Dark"). The choices sit in a rounded track. The radio
  that matches `value` is checked, and its choice is a raised thumb: a paper
  surface inside a control border, with a soft shadow and an ink icon.
  Native radios give one tab stop and arrow-key movement. The legend is
  visually hidden unless `label_visible` is true; it still names the group
  for assistive technology.

  In a LiveView, `event` receives `%{"theme" => value}` on change and submit,
  and the consumer applies its chosen theme. `"auto"` follows the system
  preference: the consumer removes the theme attribute to inherit its tokens
  without overwriting them. On a page without a LiveView socket, omit `event`
  and load `armature-theme.js`: it finds the form by its
  `data-armature-theme-switch` attribute, applies and remembers the choice on
  the document element and announces whichever name is rendered. The script leaves alone any switch
  inside a LiveView.
  """
  attr(:id, :string, required: true)
  attr(:value, :string, default: "auto", values: @themes)
  attr(:label, :string, default: "Theme")
  attr(:label_visible, :boolean, default: false)
  attr(:auto_label, :string, default: "System")
  attr(:light_label, :string, default: "Light")
  attr(:dark_label, :string, default: "Dark")
  attr(:event, :string, default: nil)
  slot(:inner_block)

  def theme_switch(assigns) do
    ~H"""
    <form
      id={@id}
      class={["armature-theme-switch"]}
      data-armature-theme-switch
      phx-change={@event}
      phx-submit={@event}
    >
      <fieldset>
        <legend class={[!@label_visible && "armature-sr-only"]}>{@label}</legend>
        <span class={["armature-theme-switch-options"]}>
          <.segment
            :for={
              {value, label, icon} <- [
                {"auto", @auto_label, "monitor"},
                {"light", @light_label, "sun"},
                {"dark", @dark_label, "moon"}
              ]
            }
            id={@id <> "-" <> value}
            name="theme"
            value={value}
            checked={@value == value}
            title={label}
          >
            <Atoms.icon name={icon} />
            <span class={["armature-sr-only"]}>{label}</span>
          </.segment>
        </span>
      </fieldset>
      {render_slot(@inner_block)}
    </form>
    """
  end

  @doc """
  One choice among short text options. Pass `{label, value}` pairs with
  distinct string values and set `value` to the current choice. The hidden
  legend names the group. Native radios provide one Tab stop, arrow-key
  selection and Space. Set `disabled` to lock the whole group.

  The enclosing form receives the selected value under `name` on change.
  """
  attr(:id, :string, required: true)
  attr(:label, :string, required: true)
  attr(:name, :string, required: true)
  attr(:options, :list, required: true)
  attr(:value, :string, required: true)
  attr(:disabled, :boolean, default: false)

  def segmented_control(assigns) do
    ~H"""
    <fieldset id={@id} class={["armature-segmented-control"]} disabled={@disabled}>
      <legend class={["armature-sr-only"]}>{@label}</legend>
      <div class={["armature-segmented-control-options"]}>
        <.segment
          :for={{label, value} <- @options}
          id={@id <> "-" <> value}
          name={@name}
          value={value}
          checked={@value == value}
        >
          <span>{label}</span>
        </.segment>
      </div>
    </fieldset>
    """
  end

  attr(:id, :string, required: true)
  attr(:value, :string, required: true)
  attr(:name, :string, required: true)
  attr(:title, :string, default: nil)
  attr(:checked, :boolean, required: true)
  slot(:inner_block, required: true)

  defp segment(assigns) do
    ~H"""
    <label
      class={["armature-segmented-control-option", @title && "armature-theme-switch-option"]}
      title={@title}
    >
      <Atoms.input type="radio" id={@id} name={@name} value={@value} checked={@checked} />
      {render_slot(@inner_block)}
    </label>
    """
  end

  @doc """
  A visible label, native control, hint and validation messages bound by stable ids.

  Use `field={@form[:name]}` or supply `id`, `name` and `value`. FormField errors
  appear only after Phoenix considers the input used. `translate_error` accepts
  each FormField error tuple and returns text; the default uses its message.
  Plain `errors` are already translated strings. `type` selects an input type,
  `select` or `textarea`. `type="switch"` is a checkbox with the switch role,
  for a setting that applies at once; it submits like a checkbox. Multiple selects append `[]` to FormField names.
  Caller `aria-describedby` ids are preserved; their elements belong to the caller.
  The optional `trailing` slot puts controls in a row after an input, such as
  the calendar button of `Armature.Components.Organisms.date_picker/1`; it
  applies to the input types, not to select, textarea, checkbox or switch.

  `type="range"` is a slider: the APG Slider on a native range input, with
  `min`, `max` and `step` (default 0, 100 and 1). The label row shows the
  value followed by `unit`, such as `"%"` or `" km"`, which is also the
  slider's value text. Register the `ArmatureSlider` hook from
  `armature-slider.js`: it moves the filled track and the value words with
  the thumb, and makes the keys the same in every browser. Right and Up
  increase the value by a step, Left and Down decrease it; in a
  right-to-left page Left increases it. Page Up and Page Down move a tenth of
  the range, Home and End go to the ends. Without the hook the native keys
  apply and the fill and value words change when the server renders.
  """
  attr(:field, Phoenix.HTML.FormField, default: nil)
  attr(:id, :string, default: nil)
  attr(:name, :string, default: nil)
  attr(:value, :any, default: nil)
  attr(:label, :string, required: true)
  attr(:type, :string, default: "text")
  attr(:hint, :string, default: nil)
  attr(:errors, :list, default: [])
  attr(:translate_error, :any, default: nil)
  attr(:options, :list, default: [])
  attr(:prompt, :string, default: nil)
  attr(:multiple, :boolean, default: false)
  attr(:unit, :string, default: "")

  attr(:rest, :global, include: @field_attributes)
  slot(:trailing)

  def field(assigns) do
    assigns = prepare_field(assigns, "field")

    ~H"""
    <div class={["armature-field"]}>
      <Atoms.label :if={@type not in ~w(checkbox switch range)} for={@id}>{@label}</Atoms.label>
      <%= case @type do %>
        <% "select" -> %>
          <Atoms.select
            id={@id}
            name={@name}
            value={@value}
            options={@options}
            prompt={@prompt}
            multiple={@multiple}
            {@control_rest}
          />
        <% "textarea" -> %>
          <Atoms.textarea id={@id} name={@name} value={@value} {@control_rest} />
        <% "range" -> %>
          <% slider = slider(@value, @control_rest) %>
          <div class={["armature-slider-label-row"]}>
            <Atoms.label for={@id}>{@label}</Atoms.label>
            <span id={@id <> "-value"} class={["armature-slider-value"]} aria-hidden="true">
              {slider.value}{@unit}
            </span>
          </div>
          <div
            id={@id <> "-slider"}
            class={["armature-slider", "armature-slider-at-#{slider.share}"]}
            phx-hook="ArmatureSlider"
            data-unit={@unit}
          >
            <div class={["armature-slider-track"]} aria-hidden="true">
              <div class={["armature-slider-fill"]}></div>
            </div>
            <Atoms.input
              id={@id}
              name={@name}
              value={slider.value}
              type="range"
              aria-valuetext={"#{slider.value}#{@unit}"}
              {@control_rest}
            />
          </div>
        <% type when type in ~w(checkbox switch) -> %>
          <%!-- A checkbox or switch sits before its label, and the row is the touch
               target. An unchecked box submits nothing; the hidden input sends "false". --%>
          <div class={["armature-check", type == "switch" && "armature-switch"]}>
            <input
              type="hidden"
              name={@name}
              value="false"
              disabled={@control_rest[:disabled]}
              form={@control_rest[:form]}
            />
            <Atoms.input
              id={@id}
              name={@name}
              value="true"
              type="checkbox"
              role={type == "switch" && "switch"}
              checked={@checked}
              {@control_rest}
            />
            <Atoms.label for={@id}>{@label}</Atoms.label>
          </div>
        <% _ -> %>
          <Atoms.input
            :if={@trailing == []}
            id={@id}
            name={@name}
            value={@value}
            type={@type}
            {@control_rest}
          />
          <div :if={@trailing != []} class={["armature-control-row"]}>
            <Atoms.input id={@id} name={@name} value={@value} type={@type} {@control_rest} />
            {render_slot(@trailing)}
          </div>
      <% end %>
      <.field_messages id={@id} hint={@hint} errors={@errors} />
    </div>
    """
  end

  @doc """
  A breadcrumb trail: the pages above the current one, then the current page.

  Give one `item` per page, from the top page to the current one. Each item
  but the last is a link to its page, through `navigate`, `patch` or `href`.
  The last item is the current page: plain text with `aria-current="page"`,
  never a link, so its destination attributes are ignored. A chevron hidden
  from assistive technology separates the items. `label` names the
  navigation landmark. On a narrow screen the trail wraps between items.
  """
  attr(:label, :string, default: "Breadcrumb")
  attr(:rest, :global)

  slot :item, required: true do
    attr(:navigate, :string)
    attr(:patch, :string)
    attr(:href, :any)
  end

  def breadcrumb(assigns) do
    {ancestors, [current]} = Enum.split(assigns.item, -1)
    assigns = assign(assigns, ancestors: ancestors, current: current)

    ~H"""
    <nav aria-label={@label} class={["armature-breadcrumb"]} {@rest}>
      <ol>
        <li :for={item <- @ancestors}>
          <Atoms.link navigate={item[:navigate]} patch={item[:patch]} href={item[:href]}>
            {render_slot(item)}
          </Atoms.link>
          <Atoms.icon name="chevron-right" />
        </li>
        <li><span aria-current="page">{render_slot(@current)}</span></li>
      </ol>
    </nav>
    """
  end

  @doc """
  A disclosure: a button that shows or hides the content below it.

  `label` is the button's words. `open` shows the content, which the
  application owns, so a redraw never closes it; closed content is not
  rendered. Enter, Space or a click sends `event` with `%{"id" => id}`;
  handle it by flipping `open`. The content is indented to the button's
  words and has the id `<id>-content`; the button has `<id>-button`. An
  accordion is a stack of collapsibles, each its own Tab stop.
  """
  attr(:id, :string, required: true)
  attr(:label, :string, required: true)
  attr(:open, :boolean, default: false)
  attr(:event, :any, required: true)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  def collapsible(assigns) do
    ~H"""
    <div id={@id} class={["armature-collapsible"]} {@rest}>
      <Atoms.disclosure
        id={@id <> "-button"}
        expanded={@open}
        controls={@id <> "-content"}
        phx-click={@event}
        phx-value-id={@id}
      >
        {@label}
      </Atoms.disclosure>
      <div :if={@open} id={@id <> "-content"} class={["armature-collapsible-content"]}>
        {render_slot(@inner_block)}
      </div>
    </div>
    """
  end

  @doc """
  A fieldset of native radios with a visible legend, hint and validation
  messages, for a choice of one among a few options.

  Use `field={@form[:name]}` or supply `id`, `name` and `value`. `label` is the
  legend that names the group. `options` are `{label, value}` pairs, or
  keyword lists with `:key`, `:value`, `:disabled` and `:description`, as
  Phoenix's `options_for_select/2` takes them. A `:description` is one line
  under the label that explains the choice; it describes its radio. The
  radio whose value matches `value` is checked.

  `layout="cards"` draws each option as a card holding its radio, label and
  description, in equal columns that stack on a narrow row; a click anywhere
  on a card checks its radio. The default, `"list"`, stands one radio per
  row. The hint and errors describe the group, and every radio is invalid
  while errors show. `translate_error` and `aria-describedby` work as in
  `field/1`; `disabled` on the group disables every radio.

  Native radios give the APG radio group keys: the group is one Tab stop on
  the checked radio, and the arrow keys move, check and wrap.
  """
  attr(:field, Phoenix.HTML.FormField, default: nil)
  attr(:id, :string, default: nil)
  attr(:name, :string, default: nil)
  attr(:value, :any, default: nil)
  attr(:label, :string, required: true)
  attr(:options, :list, required: true)
  attr(:layout, :string, default: "list", values: ~w(list cards))
  attr(:hint, :string, default: nil)
  attr(:errors, :list, default: [])
  attr(:translate_error, :any, default: nil)
  attr(:rest, :global, include: ~w(disabled form required))

  def radio_group(assigns) do
    assigns = prepare_field(assigns, "radio_group")

    assigns =
      assign(assigns,
        radios: radio_options(assigns.id, assigns.options, assigns.value),
        group_rest: Map.take(assigns.control_rest, [:"aria-describedby", :disabled]),
        radio_rest: Map.drop(assigns.control_rest, [:"aria-describedby", :disabled])
      )

    ~H"""
    <fieldset
      id={@id}
      class={[
        "armature-field",
        "armature-radio-group",
        @layout == "cards" && "armature-radio-cards"
      ]}
      {@group_rest}
    >
      <legend class={["armature-label"]}>{@label}</legend>
      <div
        :for={radio <- @radios}
        class={["armature-check", @layout == "cards" && "armature-radio-card"]}
      >
        <Atoms.input
          id={radio.id}
          name={@name}
          value={radio.value}
          type="radio"
          checked={radio.checked}
          disabled={radio.disabled}
          aria-describedby={radio.description && radio.id <> "-description"}
          {@radio_rest}
        />
        <Atoms.label for={radio.id}>{radio.label}</Atoms.label>
        <p
          :if={radio.description}
          id={radio.id <> "-description"}
          class={["armature-radio-description"]}
        >
          {radio.description}
        </p>
      </div>
      <.field_messages id={@id} hint={@hint} errors={@errors} />
    </fieldset>
    """
  end

  defp radio_options(id, options, value) do
    options
    |> Enum.map(&radio_option/1)
    |> Enum.with_index(fn option, index ->
      Map.merge(option, %{
        id: "#{id}-#{index}",
        checked: value != nil and to_string(option.value) == to_string(value)
      })
    end)
  end

  defp radio_option({label, value}),
    do: %{label: label, value: value, disabled: false, description: nil}

  defp radio_option(option) when is_list(option),
    do: %{
      label: Keyword.fetch!(option, :key),
      value: Keyword.fetch!(option, :value),
      disabled: Keyword.get(option, :disabled, false),
      description: Keyword.get(option, :description)
    }

  @notice_tones %{
    "success" => {"circle-check", "Success"},
    "warning" => {"triangle-alert", "Warning"},
    "error" => {"circle-alert", "Error"}
  }

  @doc """
  Feedback with optional title and actions. Set `result` for a reported result:
  non-error results use a polite status region and errors use an alert. Static
  information has no live-region role, including static error guidance.

  A success, warning or error notice shows its tone as an icon (circle-check,
  triangle-alert or circle-alert) and starts with its tone in words for
  assistive technology, titled or not, so the tone is never shown by colour
  alone. The words are `tone_text`, by default "Success", "Warning" or
  "Error". A neutral notice has neither.
  """
  attr(:id, :string, required: true)
  attr(:tone, :string, default: "neutral", values: @tones)
  attr(:result, :boolean, default: false)
  attr(:title, :string, default: nil)
  attr(:tone_text, :string, default: nil, doc: "the tone in words for assistive technology")
  slot(:inner_block, required: true)
  slot(:actions)

  def notice(assigns) do
    {icon, words} = Map.get(@notice_tones, assigns.tone, {nil, nil})
    assigns = assign(assigns, icon: icon, tone_text: icon && (assigns.tone_text || words))

    ~H"""
    <div
      id={@id}
      class={["armature-notice", "armature-tone-#{@tone}"]}
      role={@result && if(@tone == "error", do: "alert", else: "status")}
      aria-atomic={@result && "true"}
    >
      <Atoms.icon :if={@icon} name={@icon} />
      <div class={["armature-notice-body"]}>
        <span :if={@tone_text} class={["armature-sr-only"]}>{@tone_text}</span>
        <p :if={@title} class={["armature-notice-title"]}>{@title}</p>
        <div>{render_slot(@inner_block)}</div>
        <div :if={@actions != []} class={["armature-notice-actions"]}>{render_slot(@actions)}</div>
      </div>
    </div>
    """
  end

  @doc """
  A modal question that asks a person to confirm an action, following the
  ARIA alert dialog pattern.

  `title` asks the question and names the dialog; the content explains what
  will happen and describes it. Cancel comes first and takes focus when the
  dialog opens, because it is the least destructive action. `on_confirm` and
  `on_cancel` are the buttons' `phx-click` (an event name or a `JS` command);
  `confirm_label` names the action, such as "Remove", and `cancel_label`
  defaults to "Cancel". `tone="error"` gives Confirm the error tone for a
  destructive action.

  The caller owns `open`. The dialog is a native `<dialog>` that the
  `ArmatureDialog` hook shows as a modal, so the rest of the page is inert
  while it is open. Escape runs `on_cancel`. When `open` becomes false the
  hook closes the dialog and returns focus to the element that had it when the
  dialog opened; if that element is gone, as after a removal, focus goes to
  the element whose id is `return_focus`.
  """
  attr(:id, :string, required: true)
  attr(:open, :boolean, default: false)
  attr(:title, :string, required: true)
  attr(:confirm_label, :string, required: true)
  attr(:cancel_label, :string, default: "Cancel")
  attr(:on_confirm, :any, required: true)
  attr(:on_cancel, :any, required: true)
  attr(:tone, :string, default: "neutral", values: ~w(neutral error))
  attr(:return_focus, :string, default: nil)
  slot(:inner_block, required: true)

  def confirm_dialog(assigns) do
    ~H"""
    <dialog
      id={@id}
      class={["armature-dialog"]}
      role="alertdialog"
      aria-labelledby={"#{@id}-title"}
      aria-describedby={"#{@id}-description"}
      data-armature-open={to_string(@open)}
      data-armature-return-focus={@return_focus}
      phx-hook="ArmatureDialog"
      phx-mounted={JS.ignore_attributes(["open"])}
    >
      <h2 id={"#{@id}-title"} class={["armature-dialog-title"]}>{@title}</h2>
      <div id={"#{@id}-description"} class={["armature-dialog-description"]}>
        {render_slot(@inner_block)}
      </div>
      <div class={["armature-dialog-actions"]}>
        <Atoms.button
          id={"#{@id}-cancel"}
          variant="secondary"
          phx-click={@on_cancel}
          data-armature-dismiss
        >
          {@cancel_label}
        </Atoms.button>
        <Atoms.button id={"#{@id}-confirm"} tone={@tone} phx-click={@on_confirm}>
          {@confirm_label}
        </Atoms.button>
      </div>
    </dialog>
    """
  end

  @doc """
  What an empty list, panel or inspector means, in words, with an optional way forward.

  `title` says what is missing and the content explains why, or what would put
  something here. The title is optional: without it, the content stands alone
  as the one message, in the ink colour. Neither is a heading, so the empty
  state never changes the page's heading outline. The `actions` slot holds
  the controls that move on, such as a button that clears a search. The empty state is not a live region: the
  change that emptied the region announces itself, for example through a
  result count. It has no surface or border of its own, so it sits inside the
  region that holds it. `rest` forwards attributes such as LiveView bindings
  to its outer element.
  """
  attr(:id, :string, default: nil)
  attr(:title, :string, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)
  slot(:actions)

  def empty_state(assigns) do
    ~H"""
    <div id={@id} class={["armature-empty-state"]} {@rest}>
      <p :if={@title} class={["armature-empty-state-title"]}>{@title}</p>
      <div class={["armature-empty-state-description"]}>{render_slot(@inner_block)}</div>
      <div :if={@actions != []} class={["armature-empty-state-actions"]}>{render_slot(@actions)}</div>
    </div>
    """
  end

  @doc """
  One selectable row of a list: a single-select listbox `option`.

  Place rows in a `ul` with `role="listbox"`, a unique `id`, an accessible
  name and `phx-hook="ArmatureList"`. The content is the row's label and its
  accessible name; the optional `secondary` slot is a muted second line that
  describes it. `selected` sets `aria-selected` and shows the selected-row
  surface and marker bar that selected `data_table/1` rows use. A click, or
  Enter, sends `%{"id" => value}` to `select_event`. The row is a Tab stop
  on its own; the `ArmatureList` hook on the listbox makes the list one tab
  stop where Up, Down, Home and End move and select. The caller owns the
  selection and sends it back on each render.
  """
  attr(:id, :string, required: true)
  attr(:value, :any, required: true)
  attr(:select_event, :string, required: true)
  attr(:selected, :boolean, default: false)
  attr(:rest, :global)
  slot(:inner_block, required: true)
  slot(:secondary)

  def list_row(assigns) do
    ~H"""
    <li
      id={@id}
      class={["armature-list-item", @selected && "armature-row-selected"]}
      role="option"
      aria-selected={to_string(@selected)}
      aria-labelledby={@id <> "-label"}
      aria-describedby={@secondary != [] && @id <> "-secondary"}
      tabindex="0"
      phx-click={@select_event}
      phx-keydown={@select_event}
      phx-key="Enter"
      phx-value-id={@value}
      {@rest}
    >
      <span id={@id <> "-label"} class={["armature-list-label"]}>{render_slot(@inner_block)}</span>
      <span :if={@secondary != []} id={@id <> "-secondary"} class={["armature-list-secondary"]}>{render_slot(
        @secondary
      )}</span>
    </li>
    """
  end

  @doc "A description list of labelled facts. Values may contain lower-level components."
  slot :fact, required: true do
    attr(:label, :string, required: true)
  end

  def facts(assigns) do
    ~H"""
    <dl class={["armature-facts"]}>
      <div :for={fact <- @fact}>
        <dt>{fact.label}</dt>
        <dd>{render_slot(fact)}</dd>
      </div>
    </dl>
    """
  end

  @doc """
  A labelled search form, polite atomic result count and optional caller actions. Sends query.

  The words are the caller's: `search_label` labels the search (default
  "Search records"), `clear_label` names the clear button (default "Clear
  search"), and `count_label` is a function from `total` to the count text
  (default "1,234 results"), so a translation controls the word order.

  Set `search_debounce` in milliseconds to delay changes until typing pauses.
  The default is immediate. The optional `search_placeholder` and
  `search_maxlength` go on the native input.

  The clear button appears while `query` is not empty. Register the
  `ArmatureSearch` hook from `armature-search.js`: after a person presses
  the clear button, or another button whose `data-clears` names the search
  input's id, it moves focus to the emptied search input, so clearing never
  leaves focus on the page body. A query emptied any other way leaves focus
  where it is.
  """
  attr(:id, :string, required: true)
  for {name, type, opts} <- @toolbar_attributes, do: attr(name, type, opts)
  attr(:search_event, :string, required: true)
  attr(:total, :integer, required: true)
  slot(:actions)

  def table_toolbar(assigns) do
    assigns =
      assign(assigns, :count_label, assigns.count_label || (&default_count_label/1))

    ~H"""
    <div id={@id} class={["armature-table-toolbar"]} phx-hook="ArmatureSearch">
      <form id={@id <> "-search-form"} phx-change={@search_event} phx-submit={@search_event}>
        <Atoms.label for={@id <> "-search"} visually_hidden>{@search_label}</Atoms.label>
        <div class={["armature-search"]}>
          <Atoms.icon name="search" />
          <Atoms.input
            id={@id <> "-search"}
            type="search"
            name="query"
            value={@query}
            phx-debounce={@search_debounce}
            placeholder={@search_placeholder}
            maxlength={@search_maxlength}
          />
          <Atoms.button
            :if={@query != ""}
            id={@id <> "-clear"}
            variant="secondary"
            phx-click={@search_event}
            phx-value-query=""
            data-clears={@id <> "-search"}
            aria-label={@clear_label}
          >
            <Atoms.icon name="x" />
          </Atoms.button>
        </div>
      </form>
      <span id={@id <> "-count"} role="status" aria-live="polite" aria-atomic="true">{@count_label.(
        @total
      )}</span>
      <div :if={@actions != []} class={["armature-toolbar-actions"]}>{render_slot(@actions)}</div>
    </div>
    """
  end

  @doc """
  A square, icon-only native button with a required name.

  `label` names the button for assistive technology, as visually hidden text
  inside it, and is also its native `title`. Show a vendored glyph with
  `icon` (one of `Armature.Icons.names/0`) or put your own inline SVG in the
  slot. `variant` is `"secondary"` (the default, a paper surface) or
  `"primary"` (an accent fill), as for `Armature.Components.Atoms.button/1`.
  Set `pressed` to `true` or `false` to make a toggle: it renders `aria-pressed`, and a pressed button
  shows a selected surface with a marker bar along its lower edge, so the
  state does not rest on colour. Leave `pressed` unset for an ordinary action.
  The button is square: one compact control tall on a fine pointer, and at
  least 44px under a coarse pointer or a narrow viewport.
  """
  attr(:label, :string, required: true)
  attr(:icon, :string, default: nil, values: [nil | Armature.Icons.names()])
  attr(:type, :string, default: "button", values: @button_types)
  attr(:variant, :string, default: "secondary", values: @button_variants)
  attr(:disabled, :boolean, default: false)
  attr(:pressed, :boolean, default: nil)
  attr(:rest, :global, include: ~w(form name value popovertarget))
  slot(:inner_block)

  def icon_button(%{icon: nil, inner_block: []}) do
    raise ArgumentError, "icon_button needs an icon name or an inline SVG in its slot"
  end

  def icon_button(%{icon: icon, inner_block: [_ | _]}) when is_binary(icon) do
    raise ArgumentError, "icon_button takes an icon name or an inline SVG, not both"
  end

  def icon_button(assigns) do
    ~H"""
    <.square_icon_button
      label={@label}
      icon={@icon}
      type={@type}
      variant={@variant}
      disabled={@disabled}
      pressed={@pressed}
      rest={@rest}
      inner_block={@inner_block}
    />
    """
  end

  # The icon button's markup, shared with the copy button of identifier/1.
  defp square_icon_button(assigns) do
    ~H"""
    <Atoms.button
      type={@type}
      variant={@variant}
      disabled={@disabled}
      title={@label}
      aria-pressed={if(is_boolean(@pressed), do: to_string(@pressed))}
      data-armature-icon-button
      {@rest}
      phx-no-format
    ><Atoms.icon :if={@icon} name={@icon} /><Atoms.icon :if={!@icon}>{render_slot(@inner_block)}</Atoms.icon><span class={["armature-sr-only"]}>{@label}</span></Atoms.button>
    """
  end

  @doc """
  A technical value shown exactly, such as a record ID, a commit SHA, a
  digest or an address, in the monospace face. It wraps anywhere, so it
  never makes its container wider.

  Set `copy` for a copy button after it, named `copy_text` with `label`, the
  application's name for what it copies, in place of `%{label}`: "Copy
  commit SHA". A copy needs an `id` and the `ArmatureCopy` hook. The hook
  writes `value` to the clipboard and says "Copied" (`copied_text`) in a
  polite status after the button. When the clipboard is unavailable or
  refuses, it says `failed_text` ("Could not copy. Select the text to copy
  it.") and selects the identifier's text. The words clear after 4 seconds.
  """
  attr(:value, :string, required: true)
  attr(:copy, :boolean, default: false)
  attr(:id, :string, default: nil)
  attr(:label, :string, default: nil)
  attr(:copy_text, :string, default: "Copy %{label}")
  attr(:copied_text, :string, default: "Copied")
  attr(:failed_text, :string, default: "Could not copy. Select the text to copy it.")
  attr(:rest, :global)

  def identifier(%{copy: false} = assigns) do
    ~H"""
    <code id={@id} class={["armature-identifier"]} {@rest}>{@value}</code>
    """
  end

  def identifier(%{id: nil}),
    do: raise(ArgumentError, "an identifier with copy needs an `id` for its hook")

  def identifier(%{label: label}) when label in [nil, ""],
    do: raise(ArgumentError, "an identifier with copy needs a `label` that says what it copies")

  def identifier(assigns) do
    assigns =
      assign(assigns,
        button: %{
          label: String.replace(assigns.copy_text, "%{label}", assigns.label),
          icon: "copy",
          type: "button",
          variant: "secondary",
          disabled: false,
          pressed: nil,
          rest: %{id: assigns.id <> "-copy", "data-armature-copy": true},
          inner_block: []
        }
      )

    ~H"""
    <span
      id={@id}
      class={["armature-identifier-copy"]}
      phx-hook="ArmatureCopy"
      data-copied={@copied_text}
      data-failed={@failed_text}
      {@rest}
      phx-no-format
    ><code class={["armature-identifier"]}>{@value}</code><.square_icon_button {@button} /><span
        id={@id <> "-status"}
        class={["armature-identifier-status"]}
        role="status"
        aria-live="polite"
        phx-update="ignore"
      ></span></span>
    """
  end

  @doc """
  A named group of controls with one tab stop, following the ARIA toolbar pattern.

  Each `group` slot holds related controls, such as `icon_button/1` and
  `Armature.Components.Atoms.button/1`; a separator divides one group from
  the next. A group with a `label` is a named `role="group"`. `label` names the toolbar, and
  `orientation` (`"horizontal"` or `"vertical"`) sets `aria-orientation` and
  the arrangement.

  The markup works on its own: every control is a native element reachable
  with Tab. Register the `ArmatureToolbar` hook from `armature-toolbar.js` in
  your LiveSocket to make the toolbar one tab stop. The hook gives the
  controls a roving tabindex: the arrow keys along the orientation move
  between enabled controls and wrap, Home and End go to the first and last,
  and natively disabled controls are skipped. It keeps the tabindex right
  after every LiveView patch. The toolbar holds no application state: the
  caller owns what each control does and whether it is pressed or disabled.
  """
  attr(:id, :string, required: true)
  attr(:label, :string, required: true)
  attr(:orientation, :string, default: "horizontal", values: ~w(horizontal vertical))
  attr(:rest, :global)

  slot :group, required: true do
    attr(:label, :string)
  end

  def toolbar(assigns) do
    assigns =
      assign(assigns,
        separator_orientation:
          if(assigns.orientation == "vertical", do: "horizontal", else: "vertical")
      )

    ~H"""
    <div
      id={@id}
      class={["armature-toolbar"]}
      role="toolbar"
      aria-label={@label}
      aria-orientation={@orientation}
      phx-hook="ArmatureToolbar"
      {@rest}
    >
      <%= for {group, index} <- Enum.with_index(@group) do %>
        <div
          :if={index > 0}
          class={["armature-toolbar-separator"]}
          role="separator"
          aria-orientation={@separator_orientation}
        >
        </div>
        <div
          class={["armature-toolbar-group"]}
          role={group[:label] && "group"}
          aria-label={group[:label]}
        >
          {render_slot(group)}
        </div>
      <% end %>
    </div>
    """
  end

  @doc """
  Named page controls and a polite atomic range announcement. The caller owns page state.

  Send `page` to `page_event`. Use page 1 of 1 and range 0–0 for no results.
  Supplying `page_sizes` and `size_event` adds a labelled select sending `page_size`.

  The words are the caller's: `label` names the navigation (default "Table
  pages"), `previous_label` and `next_label` are the buttons' visible text and
  accessible names (default "Previous" and "Next"), and `page_size_label`
  labels the size select (default "Records per page"). `range_label` is a
  function from `first`, `last` and `total` to the range text (default
  "26–50 of 2,000"), so a translation controls word order and grouping. The
  buttons have the ids `<id>-previous` and `<id>-next`. At a boundary a button
  is `aria-disabled="true"` and sends no event, but stays focusable, so the
  button that took you to the first or last page keeps focus.
  """
  attr(:id, :string, required: true)
  for {name, type, opts} <- @paging_attributes, do: attr(name, type, opts)

  def pagination(assigns) do
    assigns =
      assign(assigns, :range_label, assigns.range_label || (&default_range_label/3))

    ~H"""
    <nav id={@id} class={["armature-pagination"]} aria-label={@label}>
      <span id={@id <> "-range"} role="status" aria-live="polite" aria-atomic="true">{@range_label.(
        @first,
        @last,
        @total
      )}</span>
      <form
        :if={@page_sizes != [] && @size_event}
        id={@id <> "-size-form"}
        phx-change={@size_event}
        phx-submit={@size_event}
      >
        <Atoms.label for={@id <> "-size"}>{@page_size_label}</Atoms.label>
        <Atoms.select id={@id <> "-size"} name="page_size" value={@page_size} options={@page_sizes} />
      </form>
      <Atoms.button
        id={@id <> "-previous"}
        variant="secondary"
        phx-click={@page > 1 && @page_event}
        phx-value-page={@page > 1 && @page - 1}
        aria-disabled={@page <= 1 && "true"}
      >{@previous_label}</Atoms.button>
      <Atoms.button
        id={@id <> "-next"}
        variant="secondary"
        phx-click={@page < @pages && @page_event}
        phx-value-page={@page < @pages && @page + 1}
        aria-disabled={@page >= @pages && "true"}
      >{@next_label}</Atoms.button>
    </nav>
    """
  end

  @doc "A record heading, optional context and status in words, and caller actions."
  attr(:id, :string, required: true)
  attr(:title, :string, required: true)
  attr(:context, :string, default: nil)
  attr(:status, :string, default: nil)
  slot(:actions)

  def record_header(assigns) do
    ~H"""
    <header id={@id} class={["armature-record-header"]}>
      <div>
        <h2 id={@id <> "-heading"}>{@title}</h2>
        <p :if={@context}>{@context}</p>
        <Atoms.status :if={@status} label={@status} />
      </div>
      <div :if={@actions != []} class={["armature-record-actions"]}>{render_slot(@actions)}</div>
    </header>
    """
  end

  attr(:id, :string, required: true)
  attr(:hint, :string, required: true)
  attr(:errors, :list, required: true)

  # The hint and validation messages under a control, at the ids that
  # `field_descriptions/4` names.
  defp field_messages(assigns) do
    ~H"""
    <p :if={@hint} id={@id <> "-hint"} class={["armature-hint"]}>{@hint}</p>
    <div :if={@errors != []} id={@id <> "-errors"} class={["armature-errors"]}>
      <p :for={error <- @errors}>{error}</p>
    </div>
    """
  end

  @doc false
  # A control's id, name, value and errors, taken from its FormField where
  # the caller gave none. FormField errors show once Phoenix considers the
  # input used. A multiple control's name ends in `[]`. `component` names
  # the caller in the error raised when there is neither a FormField nor an id.
  def resolve_field(%{field: %Phoenix.HTML.FormField{} = field} = assigns, component) do
    suffix = if Map.get(assigns, :multiple, false), do: "[]", else: ""

    assigns
    |> assign(
      field: nil,
      id: assigns.id || field.id,
      name: assigns.name || field.name <> suffix,
      value: if(is_nil(assigns.value), do: field.value, else: assigns.value),
      errors: field_errors(field, assigns.translate_error)
    )
    |> resolve_field(component)
  end

  def resolve_field(%{id: nil}, component) do
    raise ArgumentError, "#{component} requires an id when no FormField is supplied"
  end

  def resolve_field(assigns, _component), do: assigns

  @doc false
  # The ids that describe a control: the caller's own `others`, then its hint
  # and its errors, or nil when there are none.
  def field_descriptions(id, hint, errors, others \\ nil) do
    descriptions =
      [others, hint && id <> "-hint", errors != [] && id <> "-errors"]
      |> Enum.filter(& &1)
      |> Enum.flat_map(&String.split/1)
      |> Enum.uniq()
      |> Enum.join(" ")

    if descriptions == "", do: nil, else: descriptions
  end

  defp field_errors(field, translate_error) do
    translator = translate_error || fn {message, _options} -> message end
    if used_input?(field), do: Enum.map(field.errors, translator), else: []
  end

  defp prepare_field(assigns, component) do
    assigns = resolve_field(assigns, component)

    descriptions =
      field_descriptions(
        assigns.id,
        assigns.hint,
        assigns.errors,
        assigns.rest[:"aria-describedby"]
      )

    rest =
      assigns.rest
      |> Map.delete(:"aria-invalid")
      |> Map.delete(:checked)
      |> Map.put(:"aria-describedby", descriptions)
      |> Map.put(:"aria-invalid", if(assigns.errors != [], do: "true", else: nil))

    # A caller's explicit `checked` wins; otherwise the bound value decides.
    checked =
      Map.get_lazy(assigns.rest, :checked, fn ->
        Phoenix.HTML.Form.normalize_value("checkbox", assigns.value)
      end)

    assign(assigns, control_rest: rest, checked: checked)
  end

  # A slider's value as the native input settles it, and the whole
  # percentage of the range it fills. With no value the native input sits in
  # the middle of the range, on a step.
  defp slider(value, rest) do
    min = slider_number(rest[:min], 0)
    max = slider_number(rest[:max], 100)
    step = slider_number(rest[:step], 1)
    middle = min + Float.round((max - min) / 2 / step) * step
    value = value |> slider_number(middle) |> max(min) |> min(max)
    share = if max > min, do: round((value - min) / (max - min) * 100), else: 0
    %{value: slider_words(value), share: share}
  end

  defp slider_number(number, _default) when is_number(number), do: number

  defp slider_number(text, default) when is_binary(text) do
    case Float.parse(text) do
      {number, ""} -> number
      _ -> default
    end
  end

  defp slider_number(_value, default), do: default

  defp slider_words(number) when number == trunc(number), do: Integer.to_string(trunc(number))
  defp slider_words(number), do: Float.to_string(number)

  defp default_count_label(total), do: "#{format_count(total)} results"

  defp default_range_label(first, last, total),
    do: "#{format_count(first)}–#{format_count(last)} of #{format_count(total)}"

  @doc """
  One message in a conversation: who said it, when, the words, and an
  optional status and note.

  `side` says whose the message is: `"start"` for someone other than the
  reader, `"end"` for the reader, and `"center"` for a marker, a quiet line
  about something that happened, such as a day or photos arriving. A start
  or end message is an article and needs `from`, the speaker in words; the
  side never says who spoke on its own. A marker has no speaker.

  `time` is the time in the application's words, and `datetime` the same
  time for machines, an ISO 8601 date and time such as
  `DateTime.to_iso8601(sent_at)`; give both or neither. They render as a
  `Armature.Components.Atoms.timestamp/1` with the application's words. `status` is a short state such as "Sending" or "Not sent", with
  `status_tone="error"` when it reports a failure; its words say what went
  wrong. The `note` slot sits under the words, for provenance or a control
  such as a retry button.

  Give plain words as `body`: they keep their own line breaks. The inner
  block is for words with markup, written on one line, since its line
  breaks show too.
  """
  attr(:side, :string, default: "start", values: ~w(start end center))
  attr(:from, :string, default: nil)
  attr(:time, :string, default: nil)
  attr(:datetime, :string, default: nil)
  attr(:body, :string, default: nil)
  attr(:status, :string, default: nil)
  attr(:status_tone, :string, default: "neutral", values: ~w(neutral error))
  attr(:rest, :global)
  slot(:inner_block)
  slot(:note)

  def message(%{side: "center"} = assigns) do
    ~H"""
    <%!-- phx-no-format: the words keep their own line breaks and gain none --%>
    <p class={["armature-message", "armature-message-center"]} {@rest} phx-no-format>{@body || render_slot(@inner_block)}</p>
    """
  end

  def message(assigns) do
    check_message!(assigns)

    ~H"""
    <article class={["armature-message", "armature-message-#{@side}"]} {@rest}>
      <p class={["armature-message-byline"]}>
        <span class={["armature-message-from"]}>{@from}</span>
        <Atoms.timestamp :if={@datetime} at={@datetime} class="armature-message-time">
          {@time}
        </Atoms.timestamp>
      </p>
      <%!-- phx-no-format: the words keep their own line breaks and gain none --%>
      <div class={["armature-message-words"]} phx-no-format>{@body || render_slot(@inner_block)}</div>
      <p
        :if={@status}
        class={[
          "armature-message-status",
          @status_tone == "error" && "armature-message-status-error"
        ]}
      >
        {@status}
      </p>
      <div :for={note <- @note} class={["armature-message-note"]}>{render_slot(note)}</div>
    </article>
    """
  end

  @doc """
  The steps behind a reply, such as the tools an agent called and its
  reasoning: a disclosure, collapsed by default, that shows an ordered list
  of steps.

  `label` is the trace's words, which can say how far it has got, such as
  "Worked through 3 steps". `open` shows the steps; Enter, Space or a click
  on the button sends `event` with `%{"id" => id}`. The application owns
  `open`, so a redraw never closes it.

  Each `step` slot is one step, in the order given, with an `id`, a `title`
  and a `state`: `"running"`, `"done"` or `"error"`. The state shows as an
  icon (a turning ring while running) and words, `running_text`, `done_text`
  and `error_text`; a running step's words are a polite status. A step with
  content in its slot is a disclosure of its own: `open` on the step shows
  its details, and its button sends `step_event` with `%{"id" => step_id}`.
  A step without content is plain words.

  Put a trace in a message's `note` slot to show what went into a reply.
  """
  attr(:id, :string, required: true)
  attr(:label, :string, required: true)
  attr(:open, :boolean, default: false)
  attr(:event, :any, required: true)
  attr(:step_event, :any, default: nil)
  attr(:running_text, :string, default: "Running")
  attr(:done_text, :string, default: "Done")
  attr(:error_text, :string, default: "Failed")
  attr(:rest, :global)

  slot :step do
    attr(:id, :string, required: true)
    attr(:title, :string, required: true)
    attr(:state, :string, required: true, values: ~w(running done error))
    attr(:open, :boolean)
  end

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

  @doc """
  The stages of a piece of work, or of a flow a person moves through, as an
  ordered list named by `label`, each stage with its state in words.

  Each `step` slot has a `title` and a `state`:

    * `"waiting"`: not started, in `waiting_text` ("Not started").
    * `"current"`: the step the reader is on in a flow, its title
      emphasised, in `current_text` ("Current").
    * `"running"`: under way, with a turning ring, in `running_text`
      ("Running"); the words are a polite status, so a step that starts is
      announced.
    * `"done"`: finished, with a check, in `done_text` ("Done").
    * `"error"`: failed, with the circle-alert icon, in `error_text`
      ("Failed").

  The current step, or else the first running one, carries
  `aria-current="step"`. Content in a step's slot is its detail, such as
  why it failed or when it last changed. `numbered` shows each step's
  number. A step's `id` is optional. `trace/1` draws its steps the same
  way.

  A step's `state_text` says its state in its own words, such as "Waiting
  for attention", in place of the list's word for that state; the state
  still sets the icon, emphasis, colour, current step and polite status.
  A step with no `state` is an ordered stage only: it has no state words
  and no icon, keeps no space for them, and is never current. `state_text`
  needs a `state`.
  """
  attr(:id, :string, default: nil)
  attr(:label, :string, required: true)
  attr(:numbered, :boolean, default: false)
  attr(:waiting_text, :string, default: "Not started")
  attr(:current_text, :string, default: "Current")
  attr(:running_text, :string, default: "Running")
  attr(:done_text, :string, default: "Done")
  attr(:error_text, :string, default: "Failed")
  attr(:rest, :global)

  slot :step, required: true do
    attr(:id, :string)
    attr(:title, :string, required: true)
    attr(:state, :string, values: ~w(waiting current running done error))
    attr(:state_text, :string, doc: "the step's state in its own words")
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

  # The current step: the one whose state is current, or else the first
  # running one.
  defp current_step(steps) do
    Enum.find_index(steps, &(&1[:state] == "current")) ||
      Enum.find_index(steps, &(&1[:state] == "running"))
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

  defp check_message!(%{from: from}) when from in [nil, ""],
    do: raise(ArgumentError, "a start or end message needs `from`, the speaker in words")

  defp check_message!(%{time: time, datetime: datetime})
       when is_nil(time) != is_nil(datetime),
       do: raise(ArgumentError, "message takes `time` and `datetime` together")

  defp check_message!(_assigns), do: :ok

  defp format_count(count) do
    count |> Integer.to_string() |> String.replace(~r/\B(?=(\d{3})+(?!\d))/, ",")
  end

  @doc """
  A captioned table in a named scroll region. Supply headings in `head`
  and native tbody elements in the body. A present `empty` slot replaces
  the table. For streams, `stream_empty` accompanies the marker row used
  by `data_table`. Leave `grid` off for independent links and form fields.

      <.table_frame id="trees" caption="Trees">
        <:head><.table_heading label="Name" /></:head>
        <tbody><tr><td>Alder</td></tr></tbody>
      </.table_frame>
  """
  attr(:id, :string, required: true)
  attr(:caption, :string, required: true)
  attr(:caption_hidden, :boolean, default: false)
  attr(:striped, :boolean, default: true)
  attr(:density, :string, default: "default", values: ~w(default compact))
  attr(:grid, :boolean, default: false)
  slot(:head, required: true)
  slot(:empty)
  slot(:stream_empty)
  slot(:inner_block, required: true)

  def table_frame(assigns) do
    ~H"""
    <div
      id={@id <> "-scroll"}
      class={["armature-table-scroll"]}
      tabindex={if !@grid, do: "0"}
      role="region"
      aria-label={@caption}
    >
      {render_slot(@empty)}
      <div :if={@stream_empty != []} class={["armature-table-stream-empty"]}>
        {render_slot(@stream_empty)}
      </div>
      <table
        :if={@empty == []}
        id={@id}
        class={["armature-table", @striped && "armature-table-striped"]}
        data-density={@density}
        role={@grid && "grid"}
        aria-labelledby={@grid && @id <> "-caption"}
        phx-hook={@grid && "ArmatureGrid"}
      >
        <caption id={@id <> "-caption"} class={[@caption_hidden && "armature-sr-only"]}>
          {@caption}
        </caption>
        <thead>
          <tr>{render_slot(@head)}</tr>
        </thead>
        {render_slot(@inner_block)}
      </table>
    </div>
    """
  end

  @doc """
  A scoped column heading. Give both `sort_key` and `sort_event` for a
  button sending the key. Match `class` on the corresponding body cells
  when hiding a column. Grid headings participate in roving focus.
  """
  attr(:label, :string, required: true)
  attr(:numeric, :boolean, default: false)
  attr(:class, :any, default: nil)
  attr(:grid, :boolean, default: false)
  attr(:sort_event, :string, default: nil)
  attr(:sort_key, :string, default: nil)
  attr(:sort_by, :string, default: nil)
  attr(:sort_direction, :string, default: "asc", values: ~w(asc desc))
  attr(:sort_label, :any, default: nil)

  def table_heading(assigns) do
    assigns = assign(assigns, :sort_label, assigns.sort_label || (&default_sort_label/1))

    ~H"""
    <th
      scope="col"
      class={[@class, @numeric && "armature-numeric"]}
      tabindex={@grid && !(@sort_event && @sort_key) && "-1"}
      aria-sort={
        if(@sort_event && @sort_key && @sort_by == @sort_key,
          do: sort_description(@sort_direction)
        )
      }
    >
      <Atoms.button
        :if={@sort_event && @sort_key}
        variant="secondary"
        phx-click={@sort_event}
        phx-value-key={@sort_key}
        aria-label={@sort_label.(@label)}
      >
        {@label}<Atoms.icon name={sort_icon(@sort_by == @sort_key, @sort_direction)} />
      </Atoms.button>
      <span :if={!@sort_event || !@sort_key}>{@label}</span>
    </th>
    """
  end

  defp default_sort_label(label), do: "Sort by #{label}"

  defp sort_icon(false, _direction), do: "arrow-up-down"
  defp sort_icon(true, "asc"), do: "arrow-up"
  defp sort_icon(true, "desc"), do: "arrow-down"
  defp sort_description("asc"), do: "ascending"
  defp sort_description("desc"), do: "descending"

  @doc """
  A full-width detail row immediately after its record. Point a disclosure
  at its id. A closed row remains a hidden target without rendering its
  contents. Omit both elements for records without access.

      <tr>
        <th scope="row">{@name}</th>
        <td>
          <.disclosure controls={@detail_id} expanded={@open}
            phx-click="toggle" phx-value-id={@id}>Notes for {@name}</.disclosure>
        </td>
      </tr>
      <.table_detail id={@detail_id} colspan={2} expanded={@open}>
        <.note_form record={@record} />
      </.table_detail>
  """
  attr(:id, :string, required: true)
  attr(:colspan, :integer, required: true)
  attr(:expanded, :boolean, required: true)
  slot(:inner_block, required: true)

  def table_detail(assigns) do
    ~H"""
    <tr id={@id} hidden={!@expanded} class={["armature-table-detail"]}>
      <td colspan={@colspan}>
        <div :if={@expanded}>{render_slot(@inner_block)}</div>
      </td>
    </tr>
    """
  end
end
