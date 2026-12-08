/*
 * Armature feed hook: the keys and loading of the APG Feed for
 * Armature.Components.Organisms.feed/1.
 *
 * Register it in your LiveSocket under the name the markup uses:
 *
 *   import ArmatureFeed from "../../deps/armature/priv/static/armature-feed.js";
 *   let liveSocket = new LiveSocket("/live", Socket, {
 *     hooks: { ArmatureFeed },
 *     params: { _csrf_token: csrfToken },
 *   });
 *
 * The feed is not a composite widget: each article is a Tab stop. With focus
 * on an article or inside one, Page Down and Page Up move focus to the next
 * or previous article. Past the last or the first, when the feed's
 * data-more-after or data-more-before is "true", they ask for more and move
 * focus to the next or previous article when it arrives. Ctrl+End and
 * Ctrl+Home move focus to the first focusable element after the feed and the
 * last one before it. A text area, a text input, a select or an editable
 * element inside an article keeps these keys.
 *
 * Focus that reaches the first or last article, or scrolling that brings it
 * into view, also asks for more in that direction. Asking sends
 * {direction: "before" | "after"} to the feed's data-load-event, once, while
 * the feed is not busy.
 *
 * Around each patch the hook keeps the reader's place: focus stays on its
 * element, or moves to the next article (else the previous one) when its
 * article left; the first article in view keeps its bottom edge where it
 * was, so its contents stay put even as it gains a divider; and when the
 * feed's end was in view it stays in view as articles arrive after the last.
 * The scroller is the nearest scrolling ancestor, else the page. Nothing
 * loads on a timer. It has no dependencies, no inline script and no eval.
 */

var FOCUSABLE =
  'a[href], area[href], button:not([disabled]), input:not([disabled]):not([type="hidden"]), ' +
  'select:not([disabled]), textarea:not([disabled]), [contenteditable=""], ' +
  '[contenteditable="true"], [tabindex]:not([tabindex="-1"])';

var TEXT_INPUTS = /^(text|search|email|url|tel|password|number|date|datetime-local|month|time|week)$/;

function articlesOf(feed) {
  return Array.prototype.slice.call(feed.querySelectorAll('[role="feed"] > article'));
}

function articleOf(feed, element) {
  var article = element && element.closest ? element.closest('article') : null;
  return article && feed.contains(article) ? article : null;
}

function articleByKey(feed, key) {
  return articlesOf(feed).find(function (article) { return article.dataset.key === key; }) || null;
}

function keysOf(feed) {
  return articlesOf(feed).map(function (article) { return article.dataset.key; });
}

// A control that uses Page Up, Page Down, Ctrl+Home and Ctrl+End itself.
function keepsKeys(element) {
  if (element.isContentEditable) return true;
  var name = element.tagName;
  if (name === "TEXTAREA" || name === "SELECT") return true;
  return name === "INPUT" && TEXT_INPUTS.test(element.type || "text");
}

function visible(element) {
  return element.getClientRects().length > 0 && getComputedStyle(element).visibility !== "hidden";
}

function focusables() {
  return Array.prototype.slice.call(document.querySelectorAll(FOCUSABLE)).filter(visible);
}

// The first focusable element after the feed, or the last one before it.
function outside(feed, after) {
  var candidates = focusables().filter(function (element) {
    if (feed.contains(element)) return false;
    var position = feed.compareDocumentPosition(element);
    return after ? position & Node.DOCUMENT_POSITION_FOLLOWING : position & Node.DOCUMENT_POSITION_PRECEDING;
  });
  return after ? candidates[0] : candidates[candidates.length - 1];
}

function scrollerOf(feed) {
  for (var element = feed.parentElement; element && element !== document.body; element = element.parentElement) {
    var overflow = getComputedStyle(element).overflowY;
    if ((overflow === "auto" || overflow === "scroll") && element.scrollHeight > element.clientHeight) return element;
  }
  return null;
}

// The part of the window the scroller shows, as {top, bottom}.
function viewOf(scroller) {
  if (!scroller) return { top: 0, bottom: window.innerHeight };
  var box = scroller.getBoundingClientRect();
  return { top: Math.max(box.top, 0), bottom: Math.min(box.bottom, window.innerHeight) };
}

function scrollBy(scroller, delta) {
  if (scroller) scroller.scrollTop += delta;
  else window.scrollBy(0, delta);
}

function inView(element, view) {
  var box = element.getBoundingClientRect();
  return box.bottom > view.top && box.top < view.bottom;
}

var ArmatureFeed = {
  mounted: function () {
    var hook = this;
    this.asked = null;
    this.pending = null;

    this.onKeydown = function (event) { hook.keydown(event); };
    this.onFocusin = function (event) {
      var article = articleOf(hook.el, event.target);
      if (article) hook.reach(article);
    };
    this.onScroll = function (event) {
      if (event.target === document || event.target.contains(hook.el)) hook.reachInView();
    };

    this.ends = this.endsInView();
    this.el.addEventListener("keydown", this.onKeydown);
    this.el.addEventListener("focusin", this.onFocusin);
    document.addEventListener("scroll", this.onScroll, { capture: true, passive: true });
  },

  destroyed: function () {
    document.removeEventListener("scroll", this.onScroll, { capture: true, passive: true });
  },

  keydown: function (event) {
    if (event.altKey || event.metaKey || keepsKeys(event.target)) return;
    var article = articleOf(this.el, event.target);

    if ((event.key === "PageDown" || event.key === "PageUp") && article && !event.ctrlKey) {
      event.preventDefault();
      this.page(article, event.key === "PageDown" ? "after" : "before");
    } else if ((event.key === "End" || event.key === "Home") && event.ctrlKey) {
      var target = outside(this.el, event.key === "End");
      if (!target) return;
      event.preventDefault();
      target.focus();
    }
  },

  page: function (article, direction) {
    var articles = articlesOf(this.el);
    var next = articles[articles.indexOf(article) + (direction === "after" ? 1 : -1)];

    if (next) {
      next.focus();
    } else if (this.more(direction)) {
      this.ask(direction);
      this.pending = { direction: direction, key: article.dataset.key };
    }
  },

  more: function (direction) {
    var more = direction === "after" ? this.el.dataset.moreAfter : this.el.dataset.moreBefore;
    return this.el.dataset.loadEvent !== undefined && more === "true";
  },

  // Asks for more articles in a direction, once until the feed has them.
  ask: function (direction) {
    if (!this.more(direction) || this.asked || this.busy()) return;
    this.asked = direction;
    this.pushEvent(this.el.dataset.loadEvent, { direction: direction });
  },

  busy: function () {
    var feed = this.el.querySelector('[role="feed"]');
    return feed.getAttribute("aria-busy") === "true";
  },

  reach: function (article) {
    var articles = articlesOf(this.el);
    if (article === articles[0]) this.ask("before");
    if (article === articles[articles.length - 1]) this.ask("after");
  },

  // Whether the first and the last article are in view.
  endsInView: function () {
    var articles = articlesOf(this.el);
    if (articles.length === 0) return { before: false, after: false };
    var view = viewOf(scrollerOf(this.el));
    return { before: inView(articles[0], view), after: inView(articles[articles.length - 1], view) };
  },

  // Asks for more at an end that a scroll has just brought into view.
  reachInView: function () {
    var was = this.ends;
    this.ends = this.endsInView();
    if (this.ends.before && !was.before) this.ask("before");
    if (this.ends.after && !was.after) this.ask("after");
  },

  beforeUpdate: function () {
    var active = document.activeElement;
    var article = this.el.contains(active) ? articleOf(this.el, active) : null;
    var keys = keysOf(this.el);
    var view = viewOf(scrollerOf(this.el));

    this.focus = article && {
      key: article.dataset.key,
      element: active,
      after: keys.slice(keys.indexOf(article.dataset.key) + 1),
      before: keys.slice(0, keys.indexOf(article.dataset.key)).reverse(),
    };

    // The anchor is the first article in view, measured at its bottom edge:
    // the first article gains a divider above it when articles arrive
    // before it, which moves its top edge but not its contents or bottom.
    var anchor = articlesOf(this.el).find(function (each) { return inView(each, view); });
    this.anchor = anchor && { key: anchor.dataset.key, bottom: anchor.getBoundingClientRect().bottom };
    this.atEnd = this.el.getBoundingClientRect().bottom <= view.bottom + 1;
  },

  updated: function () {
    this.restoreFocus();
    this.keepPlace();
    this.arrive();
    this.ends = this.endsInView();
    if (!this.busy()) this.asked = null;
  },

  restoreFocus: function () {
    var focus = this.focus;
    this.focus = null;
    if (!focus || this.el.contains(document.activeElement)) return;

    var article = articleByKey(this.el, focus.key);
    var target = article && (article.contains(focus.element) ? focus.element : article);
    var feed = this.el;

    if (!target) {
      var key = focus.after.concat(focus.before).find(function (each) { return articleByKey(feed, each); });
      target = key && articleByKey(feed, key);
    }

    if (target) target.focus({ preventScroll: true });
  },

  keepPlace: function () {
    var scroller = scrollerOf(this.el);
    var view = viewOf(scroller);

    if (this.atEnd) {
      var overshoot = this.el.getBoundingClientRect().bottom - view.bottom;
      if (overshoot > 0) scrollBy(scroller, overshoot);
    } else if (this.anchor) {
      var anchor = articleByKey(this.el, this.anchor.key);
      var delta = anchor ? anchor.getBoundingClientRect().bottom - this.anchor.bottom : 0;
      if (delta !== 0) scrollBy(scroller, delta);
    }
  },

  // Moves focus to the article that arrived after a Page Down or Page Up
  // asked for more.
  arrive: function () {
    var pending = this.pending;
    if (!pending) return;

    var articles = articlesOf(this.el);
    var from = articleByKey(this.el, pending.key);
    var next = from && articles[articles.indexOf(from) + (pending.direction === "after" ? 1 : -1)];

    if (next) {
      this.pending = null;
      next.focus();
    } else if (!this.busy()) {
      this.pending = null;
    }
  },
};

export default ArmatureFeed;
