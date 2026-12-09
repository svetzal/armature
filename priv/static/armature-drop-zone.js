/*
 * Armature drop zone hook: the drag-over state of
 * Armature.Components.Organisms.drop_zone/1.
 *
 * Register it in your LiveSocket under the name the markup uses:
 *
 *   import ArmatureDropZone from "../../deps/armature/priv/static/armature-drop-zone.js";
 *   let liveSocket = new LiveSocket("/live", Socket, {
 *     hooks: { ArmatureDropZone },
 *     params: { _csrf_token: csrfToken },
 *   });
 *
 * While files are dragged over the zone, it carries data-armature-dragover.
 * The state ends when the files leave the zone, are dropped, or the drag is
 * cancelled. A drag of something that is not files leaves it at rest.
 * LiveView's phx-drop-target adds the dropped files to the upload; this
 * hook only shows the state. The attribute is set through LiveView's JS
 * commands, so a redraw during the drag keeps it.
 *
 * It has no dependencies, no inline script and no eval.
 */
const STATE = "data-armature-dragover";

const carriesFiles = event =>
  Array.from(event.dataTransfer?.types || []).includes("Files");

const ArmatureDropZone = {
  mounted() {
    this.depth = 0;

    this.onEnter = event => {
      if (!carriesFiles(event)) return;
      this.depth += 1;
      if (this.depth === 1) this.js().setAttribute(this.el, STATE, "");
    };

    this.onLeave = event => {
      if (!carriesFiles(event) || this.depth === 0) return;
      this.depth -= 1;
      if (this.depth === 0) this.rest();
    };

    this.onEnd = () => this.rest();

    this.el.addEventListener("dragenter", this.onEnter);
    this.el.addEventListener("dragleave", this.onLeave);
    this.el.addEventListener("drop", this.onEnd);
    window.addEventListener("dragend", this.onEnd);
    window.addEventListener("drop", this.onEnd);
  },

  destroyed() {
    window.removeEventListener("dragend", this.onEnd);
    window.removeEventListener("drop", this.onEnd);
  },

  rest() {
    this.depth = 0;
    this.js().removeAttribute(this.el, STATE);
  },
};

export default ArmatureDropZone;
