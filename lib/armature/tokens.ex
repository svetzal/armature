defmodule Armature.Tokens do
  @moduledoc """
  The CSS custom-property contract shared by Armature and its consumers.

  Each token has a name, group and plain-language role. Colour tokens also
  list required contrast pairs as background token names and minimum WCAG
  ratios. Decorative surfaces have no independent contrast requirement;
  their text and cues declare the requirements against them.

  Consumers may override values but must preserve these contrast pairs.
  Feedback needs a text label or symbol, and selection needs a non-colour
  cue. A focus ring's offset places it against the surrounding surface.
  """
  alias Armature.Tokens.Token

  @content_surfaces ~w(
    --armature-paper --armature-canvas --armature-stripe --armature-hover
    --armature-selected --armature-image-backdrop --armature-success-bg
    --armature-warning-bg --armature-error-bg --armature-recessed
  )
  @text_contrast Enum.map(@content_surfaces, &%{background: &1, ratio: 4.5})
  @cue_contrast Enum.map(@content_surfaces, &%{background: &1, ratio: 3})

  @tokens [
    %Token{
      name: "--armature-rail-surface",
      group: :colour,
      role: "Deep green navigation surface.",
      contrast: []
    },
    %Token{
      name: "--armature-rail-text",
      group: :colour,
      role: "Primary navigation text.",
      contrast: [%{background: "--armature-rail-surface", ratio: 4.5}]
    },
    %Token{
      name: "--armature-rail-muted",
      group: :colour,
      role: "Secondary navigation text.",
      contrast: [%{background: "--armature-rail-surface", ratio: 4.5}]
    },
    %Token{
      name: "--armature-rail-divider",
      group: :colour,
      role: "Decorative rail divider.",
      contrast: []
    },
    %Token{
      name: "--armature-rail-current-surface",
      group: :colour,
      role: "Current navigation pill surface.",
      contrast: []
    },
    %Token{
      name: "--armature-rail-current-text",
      group: :colour,
      role: "Current navigation pill text.",
      contrast: [%{background: "--armature-rail-current-surface", ratio: 4.5}]
    },
    %Token{
      name: "--armature-rail-focus",
      group: :colour,
      role: "Focus ring against the navigation rail.",
      contrast: [%{background: "--armature-rail-surface", ratio: 3}]
    },
    %Token{
      name: "--armature-rail-current-focus",
      group: :colour,
      role: "Inset focus ring against the pale current pill.",
      contrast: [%{background: "--armature-rail-current-surface", ratio: 3}]
    },
    %Token{name: "--armature-rail-width", group: :space, role: "Wide shell rail width."},
    %Token{
      name: "--armature-rail-width-narrow",
      group: :space,
      role: "Intermediate shell rail width."
    },
    %Token{
      name: "--armature-nav-width",
      group: :space,
      role: "Secondary navigation column width."
    },
    %Token{
      name: "--armature-space-shell",
      group: :space,
      role: "Shell content horizontal inset."
    },
    %Token{name: "--armature-space-top-bar", group: :space, role: "Top bar vertical inset."},
    %Token{
      name: "--armature-space-nav",
      group: :space,
      role: "Rail link vertical and secondary link horizontal inset."
    },
    %Token{name: "--armature-space-rail-gap", group: :space, role: "Gap between rail links."},
    %Token{
      name: "--armature-space-panel-content",
      group: :space,
      role: "Comfortable panel inset."
    },
    %Token{name: "--armature-text-brand", group: :typography, role: "Rail wordmark size."},
    %Token{name: "--armature-weight-brand", group: :typography, role: "Rail wordmark weight."},
    %Token{
      name: "--armature-tracking-brand",
      group: :typography,
      role: "Wordmark and secondary group letter spacing."
    },
    %Token{
      name: "--armature-brand-mark-size",
      group: :space,
      role: "Height of the rail brand mark."
    },
    %Token{name: "--armature-text-eyebrow", group: :typography, role: "Contextual eyebrow size."},
    %Token{
      name: "--armature-tracking-eyebrow",
      group: :typography,
      role: "Contextual eyebrow letter spacing."
    },
    %Token{
      name: "--armature-text-page-heading",
      group: :typography,
      role: "Application page heading size."
    },
    %Token{
      name: "--armature-shell-height",
      group: :space,
      role: "Minimum full-page shell height."
    },
    %Token{
      name: "--armature-target-enhanced",
      group: :control,
      role: "Enhanced navigation target size."
    },
    %Token{
      name: "--armature-hover-mix",
      group: :shape,
      role: "Subtle ink blend on hovered buttons."
    },
    %Token{
      name: "--armature-text-micro",
      group: :typography,
      role: "Size of table headings, cell metadata and status chips."
    },
    %Token{
      name: "--armature-text-control",
      group: :typography,
      role: "Size of controls, table cells and notices."
    },
    %Token{
      name: "--armature-radius-panel",
      group: :shape,
      role: "Corner radius of content panels."
    },
    %Token{
      name: "--armature-radius-pill",
      group: :shape,
      role: "Corner radius that fully rounds the ends of a pill."
    },
    %Token{name: "--armature-space-half", group: :space, role: "Smallest chip inset."},
    %Token{name: "--armature-space-control", group: :space, role: "Button inset and icon gap."},
    %Token{name: "--armature-space-input", group: :space, role: "Input and chip inset."},
    %Token{
      name: "--armature-space-detail",
      group: :space,
      role: "Fact gap, input inset and heading inset."
    },
    %Token{name: "--armature-space-notice", group: :space, role: "Notice vertical inset."},
    %Token{name: "--armature-space-text", group: :space, role: "Notice horizontal inset."},
    %Token{
      name: "--armature-space-panel",
      group: :space,
      role: "Record header and inspector inset."
    },
    %Token{
      name: "--armature-control-height-compact",
      group: :control,
      role: "Height of compact toolbar fields and buttons before target overrides."
    },
    %Token{
      name: "--armature-table-cell-padding",
      group: :space,
      role: "Default table cell vertical and horizontal inset."
    },
    %Token{
      name: "--armature-table-cell-padding-compact",
      group: :space,
      role: "Compact table cell vertical and horizontal inset."
    },
    %Token{
      name: "--armature-table-row-height",
      group: :control,
      role: "Minimum default table row height."
    },
    %Token{
      name: "--armature-table-row-height-compact",
      group: :control,
      role: "Minimum compact table row height."
    },
    %Token{
      name: "--armature-search-width",
      group: :control,
      role: "Preferred toolbar search width."
    },
    %Token{
      name: "--armature-inspector-width",
      group: :space,
      role: "Preferred inspector column width."
    },
    %Token{
      name: "--armature-cue-width",
      group: :shape,
      role: "Width of notice rules and selected row bars."
    },
    %Token{
      name: "--armature-chevron-size",
      group: :shape,
      role: "Size of each select chevron stroke."
    },
    %Token{
      name: "--armature-chevron-angle",
      group: :shape,
      role: "Angle of the drawn select chevron."
    },
    %Token{
      name: "--armature-chevron-stop",
      group: :shape,
      role: "Vertical position of the drawn select chevron."
    },
    %Token{
      name: "--armature-sort-opacity",
      group: :shape,
      role: "Opacity of an inactive sort arrow."
    },
    %Token{
      name: "--armature-opacity-full",
      group: :shape,
      role: "Opacity of an active affordance."
    },
    %Token{
      name: "--armature-press-offset",
      group: :shape,
      role: "Displacement of a pressed action."
    },
    %Token{
      name: "--armature-layout-min-width",
      group: :space,
      role: "Minimum item width before grid and split regions stack."
    },
    %Token{
      name: "--armature-ink",
      group: :colour,
      role: "Primary text on content surfaces.",
      contrast: @text_contrast
    },
    %Token{
      name: "--armature-muted",
      group: :colour,
      role: "Secondary text that remains readable on content surfaces.",
      contrast: @text_contrast
    },
    %Token{
      name: "--armature-accent",
      group: :colour,
      role: "Emphasised text and links on content surfaces.",
      contrast: @text_contrast
    },
    %Token{
      name: "--armature-on-accent",
      group: :colour,
      role: "Text on an accent-filled or error-filled control.",
      contrast: [
        %{background: "--armature-accent", ratio: 4.5},
        %{background: "--armature-error-emphasis", ratio: 4.5}
      ]
    },
    %Token{
      name: "--armature-paper",
      group: :colour,
      role: "Primary content surface.",
      contrast: []
    },
    %Token{
      name: "--armature-canvas",
      group: :colour,
      role: "Page surface behind content.",
      contrast: []
    },
    %Token{
      name: "--armature-line",
      group: :colour,
      role: "Decorative separators that do not convey state.",
      contrast: []
    },
    %Token{
      name: "--armature-control-border",
      group: :colour,
      role: "Boundary of an interactive control.",
      contrast: @cue_contrast
    },
    %Token{
      name: "--armature-input-border",
      group: :colour,
      role: "Boundary of an editable input.",
      contrast: @cue_contrast
    },
    %Token{
      name: "--armature-focus",
      group: :colour,
      role: "Visible keyboard focus ring.",
      contrast: @cue_contrast
    },
    %Token{
      name: "--armature-success-bg",
      group: :colour,
      role: "Surface for success feedback accompanied by a text label.",
      contrast: []
    },
    %Token{
      name: "--armature-warning-bg",
      group: :colour,
      role: "Surface for warning feedback accompanied by a text label.",
      contrast: []
    },
    %Token{
      name: "--armature-error-bg",
      group: :colour,
      role: "Surface for error feedback accompanied by a text label.",
      contrast: []
    },
    %Token{
      name: "--armature-success-emphasis",
      group: :colour,
      role: "Text and symbol emphasising success feedback.",
      contrast: [
        %{background: "--armature-success-bg", ratio: 4.5},
        %{background: "--armature-paper", ratio: 3},
        %{background: "--armature-canvas", ratio: 3}
      ]
    },
    %Token{
      name: "--armature-warning-emphasis",
      group: :colour,
      role: "Text and symbol emphasising warning feedback.",
      contrast: [
        %{background: "--armature-warning-bg", ratio: 4.5},
        %{background: "--armature-paper", ratio: 3},
        %{background: "--armature-canvas", ratio: 3}
      ]
    },
    %Token{
      name: "--armature-error-emphasis",
      group: :colour,
      role: "Text and symbol emphasising error feedback.",
      contrast: [
        %{background: "--armature-error-bg", ratio: 4.5},
        %{background: "--armature-paper", ratio: 4.5},
        %{background: "--armature-canvas", ratio: 4.5}
      ]
    },
    %Token{
      name: "--armature-stripe",
      group: :colour,
      role: "Alternating row surface.",
      contrast: []
    },
    %Token{
      name: "--armature-hover",
      group: :colour,
      role: "Surface of a hovered item.",
      contrast: []
    },
    %Token{
      name: "--armature-selected",
      group: :colour,
      role: "Surface of a selected item.",
      contrast: []
    },
    %Token{
      name: "--armature-selected-cue",
      group: :colour,
      role: "Non-text outline or marker identifying a selected item.",
      contrast: @cue_contrast
    },
    %Token{
      name: "--armature-image-backdrop",
      group: :colour,
      role: "Surface behind an image or its placeholder.",
      contrast: []
    },
    %Token{
      name: "--armature-recessed",
      group: :colour,
      role: "Sunken surface behind a group of choices, such as a toggle track.",
      contrast: []
    },
    %Token{
      name: "--armature-shadow",
      group: :colour,
      role: "Translucent shadow beneath a raised surface; it never marks state alone.",
      contrast: []
    },
    %Token{
      name: "--armature-font-sans",
      group: :typography,
      role: "Font family for prose and controls."
    },
    %Token{
      name: "--armature-font-mono",
      group: :typography,
      role: "Font family for code and aligned numeric content."
    },
    %Token{name: "--armature-text-small", group: :typography, role: "Size of supporting text."},
    %Token{name: "--armature-text-base", group: :typography, role: "Size of primary text."},
    %Token{name: "--armature-text-large", group: :typography, role: "Size of prominent text."},
    %Token{
      name: "--armature-text-heading",
      group: :typography,
      role: "Size of section headings."
    },
    %Token{
      name: "--armature-line-height",
      group: :typography,
      role: "Line height for readable prose."
    },
    %Token{
      name: "--armature-weight-normal",
      group: :typography,
      role: "Weight of ordinary text."
    },
    %Token{
      name: "--armature-weight-emphasis",
      group: :typography,
      role: "Weight of emphasised text."
    },
    %Token{
      name: "--armature-space-zero",
      group: :space,
      role: "Zero spacing for accessibility utilities."
    },
    %Token{
      name: "--armature-space-1",
      group: :space,
      role: "Smallest gap between related content."
    },
    %Token{name: "--armature-space-2", group: :space, role: "Compact gap or inset."},
    %Token{
      name: "--armature-space-3",
      group: :space,
      role: "Gap between closely related controls."
    },
    %Token{name: "--armature-space-4", group: :space, role: "Default content gap or inset."},
    %Token{name: "--armature-space-6", group: :space, role: "Gap between content groups."},
    %Token{name: "--armature-space-8", group: :space, role: "Gap between sections."},
    %Token{
      name: "--armature-radius-small",
      group: :shape,
      role: "Corner radius for small elements."
    },
    %Token{
      name: "--armature-radius-base",
      group: :shape,
      role: "Corner radius for controls and surfaces."
    },
    %Token{name: "--armature-border-width", group: :shape, role: "Width of a visible boundary."},
    %Token{
      name: "--armature-hidden-size",
      group: :shape,
      role: "Clipped box size for screen-reader-only content."
    },
    %Token{
      name: "--armature-hidden-inset",
      group: :shape,
      role: "Clipping inset for screen-reader-only content."
    },
    %Token{
      name: "--armature-duration-fast",
      group: :motion,
      role: "Duration of a short feedback transition."
    },
    %Token{
      name: "--armature-duration-base",
      group: :motion,
      role: "Duration of a normal transition."
    },
    %Token{
      name: "--armature-duration-loop",
      group: :motion,
      role: "Duration of one cycle of a looping busy animation."
    },
    %Token{
      name: "--armature-duration-reduced",
      group: :motion,
      role: "Duration used when reduced motion is requested."
    },
    %Token{
      name: "--armature-iterations-reduced",
      group: :motion,
      role: "Animation iteration limit when reduced motion is requested."
    },
    %Token{name: "--armature-easing", group: :motion, role: "Timing function for transitions."},
    %Token{
      name: "--armature-control-height",
      group: :control,
      role: "Minimum height of a standard control."
    },
    %Token{
      name: "--armature-target-size",
      group: :control,
      role: "Minimum interactive target size in either dimension."
    },
    %Token{
      name: "--armature-focus-width",
      group: :control,
      role: "Width of the visible focus ring."
    },
    %Token{
      name: "--armature-focus-offset",
      group: :control,
      role: "Gap placing the focus ring on the surrounding surface."
    }
  ]

  @doc "Returns the ordered token contract, including required colour contrast pairs."
  @spec all() :: [Token.t()]
  def all, do: @tokens

  @doc "Renders the contract as a Markdown table for consumer documentation."
  @spec markdown_table() :: String.t()
  def markdown_table do
    header = "| Token | Group | Role | Required contrast |\n| --- | --- | --- | --- |"

    rows =
      Enum.map(@tokens, fn token ->
        pairs =
          Enum.map_join(token.contrast, ", ", fn pair ->
            "`#{pair.background}` #{pair.ratio}:1"
          end)

        "| `#{token.name}` | #{token.group} | #{token.role} | #{pairs} |"
      end)

    Enum.join([header | rows], "\n") <> "\n"
  end
end
