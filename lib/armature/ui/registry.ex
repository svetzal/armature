defmodule Armature.UI.Registry do
  @moduledoc "The baseline components and their composition contracts."
  @behaviour Armature.Registry
  alias Armature.Components.Atoms
  alias Armature.Components.Layouts
  alias Armature.Components.Molecules
  alias Armature.Components.Organisms
  alias Armature.Components.Templates
  alias Armature.Registry.Node

  @impl true
  def modules, do: [Atoms, Layouts, Molecules, Organisms, Templates]

  @impl true
  def nodes do
    [
      %Node{
        id: :eyebrow,
        level: :atom,
        module: Atoms,
        function: :eyebrow,
        purpose: "A contextual uppercase label.",
        uses: []
      },
      %Node{
        id: :page_heading,
        level: :molecule,
        module: Molecules,
        function: :page_heading,
        purpose: "A page heading with context and actions.",
        uses: [:eyebrow, :cluster]
      },
      %Node{
        id: :segmented_control,
        level: :molecule,
        module: Molecules,
        function: :segmented_control,
        purpose: "One choice among short text options in a pill track.",
        uses: [:input]
      },
      %Node{
        id: :theme_switch,
        level: :molecule,
        module: Molecules,
        function: :theme_switch,
        purpose: "A segmented system, light or dark choice of native radios.",
        uses: [:icon, :input]
      },
      %Node{
        id: :side_nav,
        level: :organism,
        module: Organisms,
        function: :side_nav,
        purpose: "Named section navigation with a brand and footnote.",
        uses: [:eyebrow, :link]
      },
      %Node{
        id: :top_bar,
        level: :organism,
        module: Organisms,
        function: :top_bar,
        purpose: "A context band with actions.",
        uses: [:cluster]
      },
      %Node{
        id: :grouped_nav,
        level: :organism,
        module: Organisms,
        function: :grouped_nav,
        purpose: "Grouped navigation with a labelled narrow-screen picker.",
        uses: [:eyebrow, :link, :label, :select, :button]
      },
      %Node{
        id: :panel,
        level: :organism,
        module: Organisms,
        function: :panel,
        purpose: "A named content panel with heading and actions.",
        uses: [:cluster]
      },
      %Node{
        id: :app_shell,
        level: :template,
        module: Templates,
        function: :app_shell,
        purpose: "An application shell with skip navigation and a page heading.",
        uses: [:link, :side_nav, :top_bar, :page_heading]
      },
      %Node{
        id: :button,
        level: :atom,
        module: Atoms,
        function: :button,
        purpose: "A named native action.",
        uses: []
      },
      %Node{
        id: :link,
        level: :atom,
        module: Atoms,
        function: :link,
        purpose: "A named navigation link.",
        uses: []
      },
      %Node{
        id: :icon,
        level: :atom,
        module: Atoms,
        function: :icon,
        purpose: "A decorative vendored glyph or consumer SVG.",
        uses: []
      },
      %Node{
        id: :input,
        level: :atom,
        module: Atoms,
        function: :input,
        purpose: "A native single-line control.",
        uses: []
      },
      %Node{
        id: :select,
        level: :atom,
        module: Atoms,
        function: :select,
        purpose: "A native option control.",
        uses: []
      },
      %Node{
        id: :textarea,
        level: :atom,
        module: Atoms,
        function: :textarea,
        purpose: "A native multiline control.",
        uses: []
      },
      %Node{
        id: :label,
        level: :atom,
        module: Atoms,
        function: :label,
        purpose: "A native label bound to its control.",
        uses: []
      },
      %Node{
        id: :menu_item,
        level: :atom,
        module: Atoms,
        function: :menu_item,
        purpose: "One action in a menu.",
        uses: []
      },
      %Node{
        id: :tab,
        level: :atom,
        module: Atoms,
        function: :tab,
        purpose: "One tab in a tab list.",
        uses: []
      },
      %Node{
        id: :disclosure,
        level: :atom,
        module: Atoms,
        function: :disclosure,
        purpose: "A button that shows or hides the content it controls.",
        uses: []
      },
      %Node{
        id: :calendar_day,
        level: :atom,
        module: Atoms,
        function: :calendar_day,
        purpose: "One day in a calendar grid, or a day of an adjacent month.",
        uses: []
      },
      %Node{
        id: :progress,
        level: :atom,
        module: Atoms,
        function: :progress,
        purpose: "A labelled bar that shows determinate or indeterminate progress.",
        uses: []
      },
      %Node{
        id: :meter,
        level: :atom,
        module: Atoms,
        function: :meter,
        purpose: "A labelled bar that shows a value in a known range, with an optional tone.",
        uses: []
      },
      %Node{
        id: :spinner,
        level: :atom,
        module: Atoms,
        function: :spinner,
        purpose: "A turning ring that says a region is loading.",
        uses: []
      },
      %Node{
        id: :status,
        level: :atom,
        module: Atoms,
        function: :status,
        purpose: "A status expressed in words.",
        uses: []
      },
      %Node{
        id: :timestamp,
        level: :atom,
        module: Atoms,
        function: :timestamp,
        purpose: "A moment in words, absolute or relative, with the exact moment for machines.",
        uses: []
      },
      %Node{
        id: :stack,
        level: :layout,
        module: Layouts,
        function: :stack,
        purpose: "Vertical rhythm.",
        uses: []
      },
      %Node{
        id: :cluster,
        level: :layout,
        module: Layouts,
        function: :cluster,
        purpose: "A wrapping inline group.",
        uses: []
      },
      %Node{
        id: :grid,
        level: :layout,
        module: Layouts,
        function: :grid,
        purpose: "Responsive minimum-width columns.",
        uses: []
      },
      %Node{
        id: :split,
        level: :layout,
        module: Layouts,
        function: :split,
        purpose: "Two regions that stack, with an optional separator that resizes them.",
        uses: []
      },
      %Node{
        id: :field,
        level: :molecule,
        module: Molecules,
        function: :field,
        purpose: "A labelled control with hint and validation.",
        uses: [:label, :input, :select, :textarea]
      },
      %Node{
        id: :collapsible,
        level: :molecule,
        module: Molecules,
        function: :collapsible,
        purpose: "A button that shows or hides the content below it.",
        uses: [:disclosure]
      },
      %Node{
        id: :breadcrumb,
        level: :molecule,
        module: Molecules,
        function: :breadcrumb,
        purpose: "A trail of links to the pages above the current one, then the current page.",
        uses: [:link, :icon]
      },
      %Node{
        id: :radio_group,
        level: :molecule,
        module: Molecules,
        function: :radio_group,
        purpose:
          "A labelled choice of one among a few options, with descriptions, a cards layout, hint and validation.",
        uses: [:input, :label]
      },
      %Node{
        id: :facts,
        level: :molecule,
        module: Molecules,
        function: :facts,
        purpose: "Labelled record facts in a description list.",
        uses: []
      },
      %Node{
        id: :notice,
        level: :molecule,
        module: Molecules,
        function: :notice,
        purpose: "Static guidance or reported results with actions.",
        uses: [:icon]
      },
      %Node{
        id: :message,
        level: :molecule,
        module: Molecules,
        function: :message,
        purpose: "One message in a conversation: who said it, when, the words and a status.",
        uses: [:timestamp]
      },
      %Node{
        id: :trace,
        level: :molecule,
        module: Molecules,
        function: :trace,
        purpose: "The steps behind a reply, each with its state, collapsed by default.",
        uses: [:disclosure, :spinner, :icon]
      },
      %Node{
        id: :step_list,
        level: :molecule,
        module: Molecules,
        function: :step_list,
        purpose: "The stages of a piece of work or a flow, each with its state in words.",
        uses: [:spinner, :icon]
      },
      %Node{
        id: :confirm_dialog,
        level: :molecule,
        module: Molecules,
        function: :confirm_dialog,
        purpose: "A modal question that confirms or cancels an action.",
        uses: [:button]
      },
      %Node{
        id: :empty_state,
        level: :molecule,
        module: Molecules,
        function: :empty_state,
        purpose: "What an empty region means, in words, with a way forward.",
        uses: []
      },
      %Node{
        id: :table_detail,
        level: :molecule,
        module: Molecules,
        function: :table_detail,
        purpose: "A full-width row for independently disclosed content.",
        uses: []
      },
      %Node{
        id: :table_heading,
        level: :molecule,
        module: Molecules,
        function: :table_heading,
        purpose: "A scoped column heading with optional sorting.",
        uses: [:button, :icon]
      },
      %Node{
        id: :table_frame,
        level: :molecule,
        module: Molecules,
        function: :table_frame,
        purpose: "A captioned table with a named scroll region.",
        uses: []
      },
      %Node{
        id: :table_toolbar,
        level: :molecule,
        module: Molecules,
        function: :table_toolbar,
        purpose: "A labelled search and announced result count.",
        uses: [:label, :input, :icon, :button]
      },
      %Node{
        id: :icon_button,
        level: :molecule,
        module: Molecules,
        function: :icon_button,
        purpose: "A named square action or toggle showing only an icon.",
        uses: [:button, :icon]
      },
      %Node{
        id: :identifier,
        level: :molecule,
        module: Molecules,
        function: :identifier,
        purpose:
          "A technical value shown exactly, wrapping anywhere, with an optional copy button.",
        uses: [:button, :icon]
      },
      %Node{
        id: :toolbar,
        level: :molecule,
        module: Molecules,
        function: :toolbar,
        purpose: "A named group of controls with one tab stop and arrow-key movement.",
        uses: []
      },
      %Node{
        id: :list_row,
        level: :molecule,
        module: Molecules,
        function: :list_row,
        purpose: "One selectable row of a list, as a listbox option.",
        uses: []
      },
      %Node{
        id: :pagination,
        level: :molecule,
        module: Molecules,
        function: :pagination,
        purpose: "Named paging controls and an announced range.",
        uses: [:label, :button, :select]
      },
      %Node{
        id: :record_header,
        level: :molecule,
        module: Molecules,
        function: :record_header,
        purpose: "A record heading with context and actions.",
        uses: [:status]
      },
      %Node{
        id: :data_table,
        level: :organism,
        module: Organisms,
        function: :data_table,
        purpose: "A sortable native table with named record selection.",
        uses: [:button, :table_frame, :table_heading]
      },
      %Node{
        id: :action_menu,
        level: :organism,
        module: Organisms,
        function: :action_menu,
        purpose: "A button that opens a short menu of actions.",
        uses: [:button, :icon, :icon_button, :menu_item]
      },
      %Node{
        id: :dialog,
        level: :organism,
        module: Organisms,
        function: :dialog,
        purpose: "A modal dialog for a short task.",
        uses: [:icon_button]
      },
      %Node{
        id: :sheet,
        level: :organism,
        module: Organisms,
        function: :sheet,
        purpose: "A dialog at the inline-end edge for the details of one thing.",
        uses: [:icon_button]
      },
      %Node{
        id: :toast_group,
        level: :organism,
        module: Organisms,
        function: :toast_group,
        purpose: "Phoenix flash messages as announced, dismissible toasts.",
        uses: [:notice, :icon_button]
      },
      %Node{
        id: :calendar,
        level: :organism,
        module: Organisms,
        function: :calendar,
        purpose: "A month grid for choosing a day, the month and day owned by the caller.",
        uses: [:calendar_day, :icon_button]
      },
      %Node{
        id: :date_picker,
        level: :organism,
        module: Organisms,
        function: :date_picker,
        purpose: "A native date field with a calendar button that opens a calendar dialog.",
        uses: [:field, :icon_button, :calendar]
      },
      %Node{
        id: :combobox,
        level: :organism,
        module: Organisms,
        function: :combobox,
        purpose:
          "A field that chooses one option from those the application filters as a person types.",
        uses: [:field, :icon_button]
      },
      %Node{
        id: :tree_view,
        level: :organism,
        module: Organisms,
        function: :tree_view,
        purpose: "A tree of nodes to move through, expand and select, single or multi-select.",
        uses: [:icon]
      },
      %Node{
        id: :tree_grid,
        level: :organism,
        module: Organisms,
        function: :tree_grid,
        purpose: "A table whose rows form a tree, to expand, sort and select one row from.",
        uses: [:icon, :table_heading]
      },
      %Node{
        id: :feed,
        level: :organism,
        module: Organisms,
        function: :feed,
        purpose: "A scrolling list of articles that loads more at either end as a person reads.",
        uses: [:spinner]
      },
      %Node{
        id: :conversation,
        level: :organism,
        module: Organisms,
        function: :conversation,
        purpose: "A log of messages that keeps the newest in view while the reader is at it.",
        uses: [:button, :icon]
      },
      %Node{
        id: :composer,
        level: :organism,
        module: Organisms,
        function: :composer,
        purpose:
          "Where the reader writes their next message: a text area where Enter sends, and a send button.",
        uses: [:field, :button]
      },
      %Node{
        id: :attachments,
        level: :organism,
        module: Organisms,
        function: :attachments,
        purpose: "Files that go with a message or a form, each with its state and controls.",
        uses: [:icon, :progress, :link, :icon_button]
      },
      %Node{
        id: :reorderable_list,
        level: :organism,
        module: Organisms,
        function: :reorderable_list,
        purpose:
          "A list a person puts in order by dragging an item's move button or with the keys.",
        uses: [:icon_button]
      },
      %Node{
        id: :drop_zone,
        level: :organism,
        module: Organisms,
        function: :drop_zone,
        purpose:
          "Where a person drops files to upload, with a Choose files control for the keyboard.",
        uses: [:icon]
      },
      %Node{
        id: :tabs,
        level: :organism,
        module: Organisms,
        function: :tabs,
        purpose: "A tab list with one panel per tab, the selected tab owned by the caller.",
        uses: [:tab]
      },
      %Node{
        id: :inspector,
        level: :organism,
        module: Organisms,
        function: :inspector,
        purpose: "A named complementary details landmark.",
        uses: []
      },
      %Node{
        id: :table_inspector,
        level: :template,
        module: Templates,
        function: :table_inspector,
        purpose: "A complete table and supporting details workflow.",
        uses: [
          :link,
          :button,
          :split,
          :table_toolbar,
          :data_table,
          :pagination,
          :inspector,
          :empty_state
        ]
      },
      %Node{
        id: :list_inspector,
        level: :template,
        module: Templates,
        function: :list_inspector,
        purpose: "A searchable list beside the selected record's details.",
        uses: [:link, :button, :split, :table_toolbar, :list_row, :inspector, :empty_state]
      }
    ]
  end
end
