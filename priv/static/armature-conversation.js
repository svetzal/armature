/*
 * Armature conversation hook: keeps the newest message in view for
 * Armature.Components.Organisms.conversation/1.
 *
 * Register it in your LiveSocket under the name the markup uses:
 *
 *   import ArmatureConversation from "../../deps/armature/priv/static/armature-conversation.js";
 *   let liveSocket = new LiveSocket("/live", Socket, {
 *     hooks: { ArmatureConversation },
 *     params: { _csrf_token: csrfToken },
 *   });
 *
 * The log opens at the newest message. The reader is at the newest while the
 * end of the log is within --armature-target-size of the bottom of its view.
 * Whether to follow is decided from where the reader was before a patch:
 * beforeUpdate runs before the DOM changes, updated after. While following,
 * a new or longer message, or a change of the log's size, keeps the newest
 * in view. A reader who has scrolled back stays where they are.
 *
 * While the reader is away from the newest, the jump control shows. It
 * counts the messages added since the reader left, in the words of the
 * conversation's data-jump-text, data-new-message-text and
 * data-new-messages-text ("%{count}" is the grouped count). Activating it
 * goes to the newest and moves focus to the log. An "armature:show-newest"
 * event on the conversation, which Organisms.show_newest/2 dispatches, does
 * the same without moving focus.
 *
 * Every move is instant. Nothing runs on a timer. It has no dependencies, no
 * inline script and no eval.
 */

// The rows the log holds, not counting its empty words.
function rowCount(log) {
  return log.querySelectorAll(":scope > .armature-conversation-row").length;
}

// --armature-target-size in pixels, resolved in the log.
function nearEnd(log) {
  var probe = document.createElement("div");
  probe.style.blockSize = "var(--armature-target-size)";
  probe.style.position = "absolute";
  log.appendChild(probe);
  var size = probe.getBoundingClientRect().height;
  probe.remove();
  return size;
}

var ArmatureConversation = {
  mounted: function () {
    var hook = this;
    this.log = this.el.querySelector('[role="log"]');
    this.bar = this.el.querySelector(".armature-conversation-jump");
    this.words = this.bar.querySelector("span[id$='-jump-words']");
    this.button = this.bar.querySelector("button");
    this.following = true;
    this.rowsWhenLeft = 0;

    this.showNewest();

    this.onScroll = function () { hook.notePlace(); };
    this.log.addEventListener("scroll", this.onScroll, { passive: true });

    this.button.addEventListener("click", function () {
      hook.follow();
      hook.log.focus({ preventScroll: true });
    });
    this.el.addEventListener("armature:show-newest", function () { hook.follow(); });

    this.resizes = new ResizeObserver(function () {
      if (hook.following) hook.showNewest();
    });
    this.resizes.observe(this.log);
  },

  destroyed: function () {
    this.resizes.disconnect();
  },

  beforeUpdate: function () {
    this.notePlace();
  },

  updated: function () {
    if (this.following) this.showNewest();
    else this.showJump();
  },

  atNewest: function () {
    var log = this.log;
    return log.scrollHeight - log.scrollTop - log.clientHeight <= nearEnd(log);
  },

  // Remembers whether the reader is at the newest; a hidden log has no
  // place, so it keeps the last one.
  notePlace: function () {
    if (this.log.clientHeight === 0) return;
    var wasFollowing = this.following;
    this.following = this.atNewest();

    if (this.following) {
      this.hideJump();
    } else if (wasFollowing) {
      this.rowsWhenLeft = rowCount(this.log);
      this.showJump();
    }
  },

  follow: function () {
    this.following = true;
    this.showNewest();
    this.hideJump();
  },

  showNewest: function () {
    this.log.scrollTop = this.log.scrollHeight;
  },

  showJump: function () {
    var count = Math.max(rowCount(this.log) - this.rowsWhenLeft, 0);
    var data = this.el.dataset;
    var grouped = new Intl.NumberFormat(document.documentElement.lang || undefined).format(count);
    var words = count === 0 ? data.jumpText
      : count === 1 ? data.newMessageText
      : data.newMessagesText.replace("%{count}", grouped);

    if (this.words.textContent !== words) this.words.textContent = words;
    this.bar.hidden = false;
  },

  hideJump: function () {
    this.bar.hidden = true;
    this.words.textContent = this.el.dataset.jumpText;
  },
};

export default ArmatureConversation;
