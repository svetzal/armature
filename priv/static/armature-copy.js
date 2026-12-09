/*
 * Armature copy hook: the copy button of
 * Armature.Components.Molecules.identifier/1.
 *
 * Register it in your LiveSocket under the name the markup uses:
 *
 *   import ArmatureCopy from "../../deps/armature/priv/static/armature-copy.js";
 *   let liveSocket = new LiveSocket("/live", Socket, {
 *     hooks: { ArmatureCopy },
 *     params: { _csrf_token: csrfToken },
 *   });
 *
 * Activating the button marked data-armature-copy writes the text of the
 * identifier's code element to the clipboard, then puts data-copied
 * ("Copied") in the polite status after the button. When the clipboard is
 * unavailable or refuses, it puts data-failed in the status instead and
 * selects the identifier's text, so a person can copy it another way. The
 * words clear after 4 seconds, or when the next copy replaces them. The
 * status is phx-update="ignore", so a redraw does not clear it early.
 *
 * It has no dependencies, no inline script and no eval.
 */
const CLEAR_AFTER = 4000;

const ArmatureCopy = {
  mounted() {
    this.onClick = event => {
      if (event.target.closest("[data-armature-copy]")) this.copy();
    };
    this.el.addEventListener("click", this.onClick);
  },

  destroyed() {
    clearTimeout(this.timer);
  },

  async copy() {
    const text = this.el.querySelector("code").textContent;
    try {
      await navigator.clipboard.writeText(text);
      this.say(this.el.dataset.copied, false);
    } catch (_error) {
      this.select();
      this.say(this.el.dataset.failed, true);
    }
  },

  select() {
    const range = document.createRange();
    range.selectNodeContents(this.el.querySelector("code"));
    const selection = window.getSelection();
    selection.removeAllRanges();
    selection.addRange(range);
  },

  say(words, failed) {
    const status = this.el.querySelector('[role="status"]');
    clearTimeout(this.timer);
    status.textContent = words;
    status.toggleAttribute("data-failed", failed);
    this.timer = setTimeout(() => {
      status.textContent = "";
      status.removeAttribute("data-failed");
    }, CLEAR_AFTER);
  },
};

export default ArmatureCopy;
