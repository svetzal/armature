defmodule Armature.Components.Organisms.FeedTest do
  use Armature.ComponentsCase, async: true
  alias Armature.Components.Organisms

  describe "feed" do
    defp feed_document(attrs) do
      document(fn assigns ->
        assigns = assign(assigns, attrs)

        ~H"""
        <Organisms.feed
          id="activity"
          label="Activity"
          articles={@articles}
          more_before={@more_before}
          more_after={@more_after}
          loading={@loading}
          load_event="activity-load"
        >
          <:byline :let={entry}>{entry.who}</:byline>
          <:body :let={entry}>
            <p>{entry.what}</p>
          </:body>
        </Organisms.feed>
        """
      end)
    end

    @entries [
      %{key: "a", who: "Ada", what: "updated an invoice"},
      %{key: "b", who: "Alan", what: "closed a question"}
    ]

    defp feed_with(overrides),
      do:
        feed_document(
          Map.merge(
            %{articles: @entries, more_before: false, more_after: false, loading: nil},
            Map.new(overrides)
          )
        )

    test "carries its load event to the feed hook" do
      doc = feed_with([])

      assert attribute(doc, "#activity", "phx-hook") == "ArmatureFeed"
      assert attribute(doc, "#activity", "data-load-event") == "activity-load"
    end

    test "is a feed named by its label" do
      assert attribute(feed_with([]), "#activity-articles[role=feed]", "aria-label") == "Activity"
    end

    test "is not busy when nothing is loading" do
      refute present?(feed_with([]), "[role=feed][aria-busy]")
    end

    test "each article is a Tab stop" do
      assert present?(
               feed_with([]),
               "#activity-articles > article#activity-article-b[tabindex='0']"
             )
    end

    test "each article is labelled by its byline" do
      doc = feed_with([])

      article = "#activity-articles > article#activity-article-b[data-key=b]"
      assert attribute(doc, article, "aria-labelledby") == "activity-article-b-byline"
      assert text(doc, "#activity-article-b-byline") == "Alan"
    end

    test "each article is described by its body" do
      doc = feed_with([])

      article = "#activity-articles > article#activity-article-b[data-key=b]"
      assert attribute(doc, article, "aria-describedby") == "activity-article-b-body"
      assert text(doc, "#activity-article-b-body") == "closed a question"
    end

    test "each article has its position in the feed" do
      assert attribute(feed_with([]), "#activity-article-b", "aria-posinset") == "2"
    end

    test "each article has the feed's size" do
      assert attribute(feed_with([]), "#activity-article-b", "aria-setsize") == "2"
    end

    for more_end <- ~w(before after) do
      @tag more: [{:"more_#{more_end}", true}]
      test "the feed's size is unknown while more can load #{more_end}", %{more: more} do
        assert attribute(feed_with(more), "#activity-article-a", "aria-setsize") == "-1"
      end

      @tag more: [{:"more_#{more_end}", true}]
      test "tells the hook that more can load #{more_end}", %{more: more} do
        assert attribute(feed_with(more), "#activity", "data-more-#{unquote(more_end)}") == "true"
      end
    end

    test "loading makes the feed busy" do
      doc = feed_with(more_after: true, loading: "after")
      assert attribute(doc, "[role=feed]", "aria-busy") == "true"
    end

    test "loading more after shows Loading only below the articles" do
      doc = feed_with(more_after: true, loading: "after")
      assert text(doc, "#activity-loading-after [role=status]") == "Loading"
      refute present?(doc, "#activity-loading-before")
      assert present?(doc, "#activity-articles + #activity-loading-after")
    end

    test "loading more before shows its loading row only above the articles" do
      doc = feed_with(more_before: true, loading: "before")
      assert present?(doc, "#activity-loading-before + #activity-articles")
      refute present?(doc, "#activity-loading-after")
    end

    test "a feed without articles shows No items" do
      assert text(feed_with(articles: []), "#activity-empty") == "No items"
    end

    test "a feed without articles hides No items while more can load" do
      refute present?(feed_with(articles: [], more_after: true), "#activity-empty")
    end

    test "a feed with articles hides No items" do
      refute present?(feed_with([]), "#activity-empty")
    end

    test "the words are parameters" do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.feed
            id="quiet"
            label="Quiet"
            articles={[]}
            more_after
            loading="after"
            loading_text="Chargement"
          >
            <:byline :let={entry}>{entry.key}</:byline>
            <:body :let={entry}>{entry.key}</:body>
          </Organisms.feed>
          <Organisms.feed id="none" label="None" articles={[]} empty_text="Rien">
            <:byline :let={entry}>{entry.key}</:byline>
            <:body :let={entry}>{entry.key}</:body>
          </Organisms.feed>
          """
        end)

      assert text(doc, "#quiet-loading-after [role=status]") == "Chargement"
      assert text(doc, "#none-empty") == "Rien"
    end
  end
end
