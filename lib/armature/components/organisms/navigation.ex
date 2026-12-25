defmodule Armature.Components.Organisms.Navigation do
  @moduledoc false
  # The navigation regions: side navigation, top bar and grouped navigation.
  # `Armature.Components.Organisms` declares the contract.
  use Phoenix.Component

  alias Armature.Components.Atoms
  alias Armature.Components.Layouts
  alias Phoenix.LiveView.JS

  def side_nav(assigns) do
    assigns =
      assign(
        assigns,
        :home_label,
        assigns.home_label || (assigns.title && assigns.title <> " home")
      )

    ~H"""
    <div id={@id} class={["armature-side-nav"]}>
      <div :if={@title || @subtitle} class={["armature-side-nav-brand"]}>
        <Atoms.link :if={@title && @home_patch} patch={@home_patch} aria-label={@home_label}>
          <.brand_mark mark={@mark} />{@title}
        </Atoms.link>
        <span :if={@title && !@home_patch}><.brand_mark mark={@mark} />{@title}</span>
        <small :if={@subtitle}>{@subtitle}</small>
      </div>
      <Atoms.eyebrow :if={@section_label}>{@section_label}</Atoms.eyebrow>
      <nav aria-label={@label}>
        <.nav_links items={@items} />
      </nav>
      <div :if={@footnote != []} class={["armature-side-nav-footnote"]}>{render_slot(@footnote)}</div>
    </div>
    """
  end

  def top_bar(assigns) do
    ~H"""
    <header class={["armature-top-bar"]} aria-label={@context}>
      <Layouts.cluster>
        <span>{@context}</span><div>{render_slot(@actions)}</div>
      </Layouts.cluster>
    </header>
    """
  end

  def grouped_nav(assigns) do
    assigns =
      assign(assigns,
        picker_options: picker_options(assigns.groups),
        current_destination: current_destination(assigns.groups)
      )

    ~H"""
    <div id={@id} class={["armature-grouped-nav"]}>
      <nav aria-label={@label} class={["armature-grouped-nav-links"]}>
        <section :for={group <- @groups} data-level={Map.get(group, :level)}>
          <Atoms.eyebrow>{group.label}</Atoms.eyebrow>
          <.nav_links items={group.items} />
        </section>
      </nav>
      <form
        id={@id <> "-form"}
        class={["armature-grouped-nav-picker"]}
        phx-submit={@event}
      >
        <Atoms.label for={@id <> "-choice"}>{@label}</Atoms.label>
        <div class={["armature-grouped-nav-choice"]}>
          <Atoms.select
            id={@id <> "-choice"}
            name="destination"
            prompt={@prompt}
            value={@current_destination}
            options={@picker_options}
            aria-describedby={@id <> "-hint"}
            phx-keydown={JS.dispatch("submit", to: "#" <> @id <> "-form")}
            phx-key="Enter"
          />
          <Atoms.button id={@id <> "-go"} type="submit" variant="secondary">{@go_label}</Atoms.button>
        </div>
        <p id={@id <> "-hint"}>{@hint}</p>
      </form>
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr(:mark, :list, required: true)

  defp brand_mark(assigns) do
    ~H"""
    <span :if={@mark != []} class={["armature-side-nav-mark"]} aria-hidden="true">{render_slot(@mark)}</span>
    """
  end

  attr(:items, :list, required: true)

  defp nav_links(assigns) do
    ~H"""
    <Atoms.link
      :for={item <- @items}
      id={Map.get(item, :id)}
      href={Map.get(item, :href)}
      patch={Map.get(item, :patch)}
      navigate={Map.get(item, :navigate)}
      aria-current={if Map.get(item, :current), do: "page"}
    >
      {item.label}
    </Atoms.link>
    """
  end

  defp picker_options(groups) do
    Enum.map(groups, fn group ->
      {group.label, Enum.map(group.items, &{&1.label, destination(&1)})}
    end)
  end

  defp current_destination(groups) do
    groups
    |> Enum.flat_map(& &1.items)
    |> Enum.find_value(&(Map.get(&1, :current) && destination(&1)))
  end

  defp destination(item) do
    Map.get(item, :patch) || Map.get(item, :navigate) || Map.get(item, :href)
  end
end
