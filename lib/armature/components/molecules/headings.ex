defmodule Armature.Components.Molecules.Headings do
  @moduledoc false
  # The headings of a page or record, and the breadcrumb above them.
  # `Armature.Components.Molecules` declares the contract.
  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.Layouts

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
end
