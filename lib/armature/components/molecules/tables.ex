defmodule Armature.Components.Molecules.Tables do
  @moduledoc false
  # The parts around a table: toolbar, paging, frame, headings and detail rows.
  # `Armature.Components.Molecules` declares the contract.
  use Phoenix.Component

  alias Armature.Components.Atoms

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

  def table_detail(assigns) do
    ~H"""
    <tr id={@id} hidden={!@expanded} class={["armature-table-detail"]}>
      <td colspan={@colspan}>
        <div :if={@expanded}>{render_slot(@inner_block)}</div>
      </td>
    </tr>
    """
  end

  defp format_count(count) do
    count |> Integer.to_string() |> String.replace(~r/\B(?=(\d{3})+(?!\d))/, ",")
  end

  defp default_count_label(total), do: "#{format_count(total)} results"

  defp default_range_label(first, last, total),
    do: "#{format_count(first)}–#{format_count(last)} of #{format_count(total)}"

  defp default_sort_label(label), do: "Sort by #{label}"

  defp sort_icon(false, _direction), do: "arrow-up-down"
  defp sort_icon(true, "asc"), do: "arrow-up"
  defp sort_icon(true, "desc"), do: "arrow-down"

  defp sort_description("asc"), do: "ascending"
  defp sort_description("desc"), do: "descending"
end
