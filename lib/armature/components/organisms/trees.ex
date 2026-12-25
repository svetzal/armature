defmodule Armature.Components.Organisms.Trees do
  @moduledoc false
  # The tree view and the treegrid, which share their node markup and tree state.
  # `Armature.Components.Organisms` declares the contract.
  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.Molecules
  alias Armature.Tree
  alias Phoenix.LiveView.JS

  def tree_view(assigns) do
    nodes = Tree.build(assigns.nodes, assigns.expanded, assigns.selected)
    assigns = assign(assigns, nodes: nodes, tab_stop: Tree.tab_stop(nodes))

    ~H"""
    <ul
      :if={@nodes != []}
      id={@id}
      class={["armature-tree"]}
      role="tree"
      aria-label={@label}
      aria-multiselectable={@multiple && "true"}
      phx-hook="ArmatureTree"
      data-expand-event={@expand_event}
      data-select-event={@select_event}
      {@rest}
    >
      <.tree_item
        :for={node <- @nodes}
        node={node}
        tree_id={@id}
        tab_stop={@tab_stop}
        loading_text={@loading_text}
        empty_text={@empty_text}
      />
    </ul>
    <p :if={@nodes == []} id={@id} class={["armature-tree-none"]} {@rest}>{@no_items_text}</p>
    """
  end

  def tree_grid(assigns) do
    nodes = Tree.build(assigns.nodes, assigns.expanded, List.wrap(assigns.selected))
    assigns = assign(assigns, rows: Tree.visible(nodes), tab_stop: Tree.tab_stop(nodes))

    ~H"""
    <div id={@id <> "-scroll"} class={["armature-table-scroll"]} role="region" aria-label={@caption}>
      <p :if={@rows == []} id={@id <> "-empty"} class={["armature-table-empty"]}>
        {@empty_label}
      </p>
      <table
        :if={@rows != []}
        id={@id}
        class={["armature-table", "armature-treegrid"]}
        role="treegrid"
        aria-labelledby={@id <> "-caption"}
        phx-hook="ArmatureTreegrid"
        data-expand-event={@expand_event}
        data-select-event={@select_event}
      >
        <caption id={@id <> "-caption"} class={[@caption_hidden && "armature-sr-only"]}>
          {@caption}
        </caption>
        <thead>
          <tr>
            <Molecules.table_heading
              :for={col <- @col}
              label={col.label}
              numeric={col[:numeric]}
              sort_key={col[:sort_key]}
              grid={true}
              sort_event={@sort_event}
              sort_by={@sort_by}
              sort_direction={@sort_direction}
              sort_label={@sort_label}
            />
          </tr>
        </thead>
        <tbody>
          <tr
            :for={row <- @rows}
            :key={row.key}
            id={"#{@id}-row-#{row.key}"}
            class={[row.selected? && "armature-row-selected"]}
            {tree_row_attributes(row, "#{@id}-row-#{row.key}", @tab_stop)}
          >
            <%= for {col, index} <- Enum.with_index(@col) do %>
              <th
                :if={index == 0}
                scope="row"
                class={[col[:numeric] && "armature-numeric"]}
                tabindex="-1"
                phx-mounted={JS.ignore_attributes(["tabindex"])}
              >
                <.tree_node_content
                  id={"#{@id}-row-#{row.key}"}
                  node={row}
                  class="armature-treegrid-name"
                  empty_class={["armature-treegrid-name", "armature-treegrid-empty"]}
                  loading_text={@loading_text}
                  empty_text={@empty_text}
                >
                  {render_slot(col, row.node)}
                </.tree_node_content>
              </th>
              <td
                :if={index > 0}
                class={[col[:numeric] && "armature-numeric"]}
                tabindex="-1"
                phx-mounted={JS.ignore_attributes(["tabindex"])}
              >
                {render_slot(col, row.node)}
              </td>
            <% end %>
          </tr>
        </tbody>
      </table>
    </div>
    """
  end

  attr(:node, :map, required: true)
  attr(:tree_id, :string, required: true)
  attr(:tab_stop, :string, required: true)
  attr(:loading_text, :string, required: true)
  attr(:empty_text, :string, required: true)

  defp tree_item(assigns) do
    assigns = assign(assigns, :node_id, "#{assigns.tree_id}-node-#{assigns.node.key}")

    ~H"""
    <li
      id={@node_id}
      role="treeitem"
      {tree_row_attributes(@node, @node_id, @tab_stop)}
    >
      <.tree_node_content
        id={@node_id}
        node={@node}
        class="armature-tree-row"
        empty_class={["armature-tree-empty"]}
        loading_text={@loading_text}
        empty_text={@empty_text}
      >
        {@node.label}
      </.tree_node_content>
      <ul :if={@node.children != []} role="group">
        <.tree_item
          :for={child <- @node.children}
          node={child}
          tree_id={@tree_id}
          tab_stop={@tab_stop}
          loading_text={@loading_text}
          empty_text={@empty_text}
        />
      </ul>
    </li>
    """
  end

  attr(:id, :string, required: true, doc: "the row's id, which prefixes the ids made here")
  attr(:node, :map, required: true)
  attr(:class, :string, required: true)
  attr(:empty_class, :list, required: true)
  attr(:loading_text, :string, required: true)
  attr(:empty_text, :string, required: true)
  slot(:inner_block, required: true)

  # What a tree item and a treegrid row's first cell share: the indent, the
  # chevron or spinner, the words that name the row, the hidden loading words
  # and the "Empty" line. `tree_row_attributes/3` points at their ids.
  defp tree_node_content(assigns) do
    ~H"""
    <div class={[@class]}>
      <.tree_indent levels={@node.level - 1} />
      <span class={["armature-tree-toggle"]} aria-hidden="true">
        <span :if={@node.busy?} class={["armature-spinner-ring"]}></span>
        <Atoms.icon
          :if={@node.parent? && !@node.busy?}
          name={if @node.expanded?, do: "chevron-down", else: "chevron-right"}
        />
      </span>
      <span id={@id <> "-words"} class={["armature-tree-words"]}>{render_slot(@inner_block)}</span>
    </div>
    <span :if={@node.busy?} id={@id <> "-loading"} hidden>{@loading_text}</span>
    <p :if={@node.empty?} id={@id <> "-empty"} class={@empty_class}>
      <.tree_indent levels={@node.level} />
      <span class={["armature-tree-toggle"]} aria-hidden="true"></span>
      <span>{@empty_text}</span>
    </p>
    """
  end

  # The tree state of a tree item or treegrid row, named by the words and
  # described by the loading or empty words that `tree_node_content/1` renders.
  defp tree_row_attributes(node, id, tab_stop) do
    [
      "aria-labelledby": id <> "-words",
      "aria-describedby": tree_description(node, id),
      "aria-level": node.level,
      "aria-posinset": node.position,
      "aria-setsize": node.size,
      "aria-selected": to_string(node.selected?),
      "aria-expanded": node.parent? && to_string(node.expanded?),
      "aria-busy": node.busy? && "true",
      tabindex: if(node.key == tab_stop, do: "0", else: "-1"),
      "data-key": node.key,
      "phx-mounted": JS.ignore_attributes(["tabindex"])
    ]
  end

  attr(:levels, :integer, required: true)

  # One space-4 spacer for each level, so the indent needs no inline style.
  defp tree_indent(assigns) do
    ~H"""
    <span :for={_level <- 1..@levels//1} class={["armature-tree-indent"]} aria-hidden="true"></span>
    """
  end

  defp tree_description(%{busy?: true}, node_id), do: node_id <> "-loading"
  defp tree_description(%{empty?: true}, node_id), do: node_id <> "-empty"
  defp tree_description(_node, _node_id), do: nil
end
