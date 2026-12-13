defmodule Armature.Catalogue.BaselineExamples.TemplateDemos do
  @moduledoc false
  # Template demonstrations. They read state the lower levels introduce.
  @behaviour Armature.Catalogue.BaselineExamples.Demo

  use Phoenix.Component

  alias Armature.Catalogue.BaselineExamples.RecordBrowser
  alias Armature.Catalogue.BaselineExamples.OrganismDemos
  alias Armature.Components.Molecules
  alias Armature.Components.Organisms
  alias Armature.Components.Templates

  @impl true
  def examples do
    %{
      app_shell: %{render: &app_shell_demo/1},
      table_inspector: %{
        description:
          "Synthetic records in compact density with local search, sorting, paging and selection. Search for \"no match\" to see the empty state and clear it. State carries across examples.",
        render: &table_inspector_demo/1
      },
      list_inspector: %{
        description:
          "Synthetic records as a searchable list beside their details. Search, select a record, then search for \"no match\" and clear it. State carries across examples.",
        render: &list_inspector_demo/1
      }
    }
  end

  attr(:state, :map, required: true)

  defp app_shell_demo(assigns) do
    ~H"""
    <Templates.app_shell
      id="example-shell"
      title="Library"
      nav_label="Example sections"
      section_label="Sections"
      heading="Example page"
      heading_id="example-shell-heading"
      eyebrow="Library / Examples"
      context="Library / Examples"
      items={OrganismDemos.example_nav()}
    >
      <:footnote>Synthetic content</:footnote>
      <:top_actions>
        <Molecules.theme_switch
          id="example-shell-theme"
          value={@state.theme}
          event="example:theme"
        />
      </:top_actions>
      <Organisms.panel id="example-shell-panel" heading="Content">
        <p>A recomposable application shell.</p>
      </Organisms.panel>
    </Templates.app_shell>
    """
  end

  attr(:state, :map, required: true)

  defp table_inspector_demo(assigns) do
    ~H"""
    <Templates.table_inspector
      id="example-records"
      density="compact"
      rows={@state.records.rows}
      caption="Synthetic records"
      query={@state.query}
      search_event="record_search"
      total={@state.records.total}
      sort_by={@state.sort_by}
      sort_direction={@state.sort_direction}
      sort_event="record_sort"
      selected_id={@state.selected_id}
      select_event="record_select"
      selection_label={@state.selection_label}
      page={@state.page}
      pages={@state.records.pages}
      first={@state.records.first}
      last={@state.records.last}
      page_event="record_page"
      page_size={@state.page_size}
      page_sizes={[10, 25, 50]}
      size_event="record_size"
    >
      <:col :let={row} label="Identifier">{row.id}</:col>
      <:col :let={row} label="Name" sort_key="name" row_label>
        {row.name}{" "}<small>{row.group}</small>
      </:col>
      <:col :let={row} label="Score" numeric sort_key="score">{row.score}</:col>
      <:details><RecordBrowser.details state={@state} /></:details>
    </Templates.table_inspector>
    """
  end

  attr(:state, :map, required: true)

  defp list_inspector_demo(assigns) do
    ~H"""
    <Templates.list_inspector
      id="example-list"
      items={@state.listed}
      list_label="Synthetic records"
      query={@state.query}
      search_event="record_search"
      selected_id={@state.selected_id}
      select_event="record_select"
      selection_label={@state.selection_label}
    >
      <:item :let={record}>{record.name}</:item>
      <:secondary :let={record}>{record.id} · {record.group}</:secondary>
      <:details><RecordBrowser.details state={@state} rows={@state.listed} /></:details>
    </Templates.list_inspector>
    """
  end
end
