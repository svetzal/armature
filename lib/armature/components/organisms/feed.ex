defmodule Armature.Components.Organisms.Feed do
  @moduledoc false
  # The feed of articles that loads more at either end.
  # `Armature.Components.Organisms` declares the contract.
  use Phoenix.Component

  alias Armature.Components.Atoms

  def feed(assigns) do
    assigns =
      assign(assigns,
        size: feed_size(assigns),
        empty?: assigns.articles == [] and not assigns.more_before and not assigns.more_after
      )

    ~H"""
    <div
      id={@id}
      class={["armature-feed"]}
      phx-hook="ArmatureFeed"
      data-load-event={@load_event}
      data-more-before={to_string(@more_before)}
      data-more-after={to_string(@more_after)}
    >
      <.feed_loading :if={@loading == "before"} id={@id <> "-loading-before"} text={@loading_text} />
      <div
        id={@id <> "-articles"}
        class={["armature-feed-articles"]}
        role="feed"
        aria-label={@label}
        aria-busy={@loading && "true"}
      >
        <article
          :for={{article, position} <- Enum.with_index(@articles, 1)}
          :key={article.key}
          id={"#{@id}-article-#{article.key}"}
          class={["armature-feed-article"]}
          tabindex="0"
          aria-labelledby={"#{@id}-article-#{article.key}-byline"}
          aria-describedby={"#{@id}-article-#{article.key}-body"}
          aria-posinset={position}
          aria-setsize={@size}
          data-key={article.key}
        >
          <div id={"#{@id}-article-#{article.key}-byline"} class={["armature-feed-byline"]}>
            {render_slot(@byline, article)}
          </div>
          <div id={"#{@id}-article-#{article.key}-body"} class={["armature-feed-body"]}>
            {render_slot(@body, article)}
          </div>
        </article>
      </div>
      <.feed_loading :if={@loading == "after"} id={@id <> "-loading-after"} text={@loading_text} />
      <p :if={@empty?} id={@id <> "-empty"} class={["armature-feed-empty"]}>{@empty_text}</p>
    </div>
    """
  end

  attr(:id, :string, required: true)
  attr(:text, :string, required: true)

  defp feed_loading(assigns) do
    ~H"""
    <p id={@id} class={["armature-feed-loading"]}>
      <Atoms.spinner label={@text} show_label />
    </p>
    """
  end

  # The feed's size, or -1 (unknown) while more can load at either end.
  defp feed_size(%{more_before: false, more_after: false, articles: articles}),
    do: length(articles)

  defp feed_size(_assigns), do: -1
end
