/*
 * Armature attachments hook: keeps focus in place when a file leaves
 * Armature.Components.Organisms.attachments/1.
 *
 * Register it in your LiveSocket under the name the markup uses:
 *
 *   import ArmatureAttachments from "../../deps/armature/priv/static/armature-attachments.js";
 *   let liveSocket = new LiveSocket("/live", Socket, {
 *     hooks: { ArmatureAttachments },
 *     params: { _csrf_token: csrfToken },
 *   });
 *
 * Before a patch, the hook notes the file that holds focus, its place in the
 * list and which of its controls has focus (data-armature-attachment-control:
 * "open" or "remove"). After the patch, if that file has gone and focus went
 * with it, focus moves to the same control on the file now in its place, or
 * on the file before it when it was the last. A file without that control
 * gives focus to its first control. When no file is left, focus moves to the
 * group, which shows its empty words.
 *
 * It has no dependencies, no inline script and no eval.
 */
const FILE = "li.armature-attachment";
const CONTROL = "a[href], button:not([disabled])";

const ArmatureAttachments = {
  beforeUpdate() {
    const active = document.activeElement;
    const file = active && this.el.contains(active) ? active.closest(FILE) : null;
    this.held = file && {
      id: file.id,
      place: this.files().indexOf(file),
      control: active.dataset.armatureAttachmentControl,
    };
  },

  updated() {
    const held = this.held;
    this.held = null;
    if (!held || document.getElementById(held.id) || !this.focusLost()) return;

    const files = this.files();
    const file = files[Math.min(held.place, files.length - 1)];
    const control =
      file &&
      (file.querySelector(`[data-armature-attachment-control="${held.control}"]`) ||
        file.querySelector(CONTROL));
    (control || this.el).focus();
  },

  files() {
    return Array.from(this.el.querySelectorAll(FILE));
  },

  focusLost() {
    const active = document.activeElement;
    return !active || active === document.body || !active.isConnected;
  },
};

export default ArmatureAttachments;
