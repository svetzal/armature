/*
 * Armature composer hook: Enter sends for
 * Armature.Components.Organisms.composer/1.
 *
 * Register it in your LiveSocket under the name the markup uses:
 *
 *   import ArmatureComposer from "../../deps/armature/priv/static/armature-composer.js";
 *   let liveSocket = new LiveSocket("/live", Socket, {
 *     hooks: { ArmatureComposer },
 *     params: { _csrf_token: csrfToken },
 *   });
 *
 * The hook sits on the composer's text area. Enter, Ctrl+Enter or Cmd+Enter
 * submits the form through the composer's send button (<id>-send), as a
 * click on it would. Shift+Enter is left to the browser, which starts a new
 * line; Alt+Enter starts one here, because browsers differ on it. A key pressed while an input method is composing
 * belongs to that composition. When the message is only spaces or the send
 * button is disabled, Enter does nothing at all.
 *
 * The application clears the composer by resetting its form when it takes
 * a message. LiveView blurs the focused element while a submit is on its
 * way, so the reset reaches the box, and refocuses that element after the
 * reply. When focus is in the composer at the submit, such as on the send
 * button after a click, the hook moves it to the box first, so the reader
 * can write the next message.
 *
 * It has no dependencies, no inline script and no eval.
 */
const ArmatureComposer = {
  mounted() {
    this.el.addEventListener("keydown", event => this.keydown(event));
    // LiveView blurs the focused element when a form submits and refocuses
    // it after the reply. This listener runs first: when focus is in the
    // composer, such as on the send button after a click, it moves to the
    // box, so the box is what LiveView refocuses.
    this.onSubmit = () => {
      const composer = this.el.closest(".armature-composer");
      if (composer && composer.contains(document.activeElement)) this.el.focus();
    };
    this.form = this.el.form;
    if (this.form) this.form.addEventListener("submit", this.onSubmit);
  },

  destroyed() {
    if (this.form) this.form.removeEventListener("submit", this.onSubmit);
  },

  keydown(event) {
    if (event.key !== "Enter") return;
    if (event.isComposing || event.keyCode === 229) return;
    if (event.shiftKey) return;

    event.preventDefault();
    // Browsers differ on Alt+Enter in a text area; start the new line here.
    if (event.altKey) {
      this.el.setRangeText("\n", this.el.selectionStart, this.el.selectionEnd, "end");
      this.el.dispatchEvent(new Event("input", { bubbles: true }));
      return;
    }

    const send = document.getElementById(`${this.el.id}-send`);
    const form = this.el.form;
    if (!form || !send || send.disabled || this.el.value.trim() === "") return;
    form.requestSubmit(send);
  },
};

export default ArmatureComposer;
