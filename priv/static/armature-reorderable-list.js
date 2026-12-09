/*
 * Armature reorderable list hook: the moves of
 * Armature.Components.Organisms.reorderable_list/1.
 *
 * Register it in your LiveSocket under the name the markup uses:
 *
 *   import ArmatureReorderableList from "../../deps/armature/priv/static/armature-reorderable-list.js";
 *   let liveSocket = new LiveSocket("/live", Socket, {
 *     hooks: { ArmatureReorderableList },
 *     params: { _csrf_token: csrfToken },
 *   });
 *
 * Space or Enter on an item's move button (a click) picks the item up and
 * presses the button; the Up and Down arrow keys, Home and End move it in
 * the list; Space or Enter drops it; Escape, or focus leaving the button,
 * puts it back. A drag that starts on a move button moves the item to the
 * place under the pointer and drops it on release. Each pick-up, move, drop
 * and cancel is announced in the list's polite status.
 *
 * A drop away from where the item started pushes the list's
 * data-reorder-event with {id, position}, counted from 1. The server's
 * redraw is the truth: once it has answered, the items stand in the order
 * of their data-armature-position, so a refused move goes back. The picked
 * state is set through LiveView's JS commands, so a redraw keeps it.
 *
 * It has no dependencies, no inline script and no eval.
 */
const MOVE = "[data-armature-move]";
const PICKED = "data-armature-picked";
const DRAGGING = "data-armature-dragging";
// How far a pointer travels on a move button before it is a drag, in CSS pixels.
const DRAG_THRESHOLD = 4;

const ArmatureReorderableList = {
  mounted() {
    this.picked = null;
    this.drag = null;
    this.rearranging = false;
    this.suppressClick = false;

    this.onClick = event => {
      const button = event.target.closest(MOVE);
      if (!button) return;
      if (this.suppressClick) {
        this.suppressClick = false;
        return;
      }
      const item = button.closest("li");
      if (this.picked && this.picked.item === item) this.drop();
      else {
        if (this.picked) this.cancel();
        this.pickUp(item);
      }
    };

    this.onKeydown = event => {
      if (!this.picked || !event.target.closest(MOVE)) return;
      const position = this.position(this.picked.item);
      const target = {
        ArrowUp: position - 1,
        ArrowDown: position + 1,
        Home: 1,
        End: this.items().length,
      }[event.key];
      if (event.key === "Escape") {
        event.preventDefault();
        this.endDrag();
        this.cancel();
      } else if (target !== undefined) {
        event.preventDefault();
        this.moveTo(target);
      }
    };

    // Focus leaving the move button cancels the move. Focus that falls to
    // nothing, because a redraw moved the item, goes back to the button;
    // the check waits until the focus change and any redraw are done.
    this.onFocusout = event => {
      if (this.picked && !this.rearranging && !this.drag && event.target.closest(MOVE))
        setTimeout(() => this.settleFocus());
    };

    // A press anywhere but the picked item's move button cancels the move.
    this.onOutsidePointerdown = event => {
      if (this.picked && !this.button(this.picked.item).contains(event.target)) this.cancel();
    };

    this.onPointerdown = event => {
      const button = event.target.closest(MOVE);
      if (!button || !event.isPrimary || event.button !== 0) return;
      this.drag = { button, item: button.closest("li"), y: event.clientY, started: false };
      button.setPointerCapture(event.pointerId);
    };

    this.onPointermove = event => {
      if (!this.drag) return;
      if (!this.drag.started) {
        if (Math.abs(event.clientY - this.drag.y) < DRAG_THRESHOLD) return;
        this.drag.started = true;
        this.js().setAttribute(this.el, DRAGGING, "");
        if (!this.picked || this.picked.item !== this.drag.item) {
          if (this.picked) this.cancel();
          this.pickUp(this.drag.item);
        }
      }
      this.moveTo(this.positionAt(event.clientY));
    };

    this.onPointerup = () => {
      if (!this.drag) return;
      const started = this.drag.started;
      this.endDrag();
      if (started && this.picked) {
        this.suppressClick = true;
        this.drop();
      }
    };

    this.onPointercancel = () => {
      if (!this.drag) return;
      const started = this.drag.started;
      this.endDrag();
      if (started && this.picked) this.cancel();
    };

    this.el.addEventListener("click", this.onClick);
    this.el.addEventListener("keydown", this.onKeydown);
    this.el.addEventListener("focusout", this.onFocusout);
    this.el.addEventListener("pointerdown", this.onPointerdown);
    this.el.addEventListener("pointermove", this.onPointermove);
    this.el.addEventListener("pointerup", this.onPointerup);
    this.el.addEventListener("pointercancel", this.onPointercancel);
    document.addEventListener("pointerdown", this.onOutsidePointerdown, true);
  },

  destroyed() {
    document.removeEventListener("pointerdown", this.onOutsidePointerdown, true);
  },

  // A redraw keeps the picked item picked up, at the place the redraw
  // gives it; Escape returns it there.
  updated() {
    if (!this.picked) return;
    const item = document.getElementById(this.picked.id);
    if (!item || !this.list().contains(item)) {
      this.picked = null;
      return;
    }
    this.picked.item = item;
    this.picked.from = this.position(item);
  },

  settleFocus() {
    if (!this.picked) return;
    const button = this.button(this.picked.item);
    const active = document.activeElement;
    if (active === button) return;
    if ((!active || active === document.body) && button.isConnected) button.focus();
    else this.cancel();
  },

  list() {
    return this.el.querySelector(".armature-reorderable-list");
  },

  items() {
    return Array.from(this.list().children);
  },

  position(item) {
    return this.items().indexOf(item) + 1;
  },

  // The position the pointer is over: one more than the number of other
  // items whose middle is above it.
  positionAt(y) {
    const others = this.items().filter(item => item !== this.picked.item);
    return (
      1 +
      others.filter(item => {
        const box = item.getBoundingClientRect();
        return box.top + box.height / 2 < y;
      }).length
    );
  },

  button(item) {
    return item.querySelector(MOVE);
  },

  pickUp(item) {
    this.picked = { item, id: item.id, from: this.position(item) };
    this.js().setAttribute(this.button(item), "aria-pressed", "true");
    this.js().setAttribute(item, PICKED, "");
    this.announce("picked", item);
  },

  moveTo(target) {
    const { item } = this.picked;
    const count = this.items().length;
    const position = Math.min(Math.max(target, 1), count);
    if (position === this.position(item)) return;
    this.place(item, position);
    this.announce("moved", item);
  },

  drop() {
    const { item, id, from } = this.picked;
    const position = this.position(item);
    const focused = document.activeElement === this.button(item);
    this.release(item);
    this.announce("dropped", item);
    if (position === from) return;
    this.pushEvent(this.el.dataset.reorderEvent, { id, position }, () => {
      this.restore();
      const moved = document.getElementById(id);
      const active = document.activeElement;
      if (focused && moved && (!active || active === document.body)) this.button(moved).focus();
    });
  },

  cancel() {
    const { item, from } = this.picked;
    this.place(item, from);
    this.release(item);
    this.announce("cancelled", item);
  },

  release(item) {
    this.picked = null;
    this.js().setAttribute(this.button(item), "aria-pressed", "false");
    this.js().removeAttribute(item, PICKED);
  },

  endDrag() {
    this.drag = null;
    this.js().removeAttribute(this.el, DRAGGING);
  },

  // Put the items back in the order the server last drew.
  restore() {
    const items = this.items();
    const order = [...items].sort(
      (a, b) => Number(a.dataset.armaturePosition) - Number(b.dataset.armaturePosition)
    );
    if (order.every((item, index) => item === items[index])) return;
    this.rearrange(() => order.forEach(item => this.list().appendChild(item)));
  },

  place(item, position) {
    this.rearrange(() => {
      const others = this.items().filter(other => other !== item);
      this.list().insertBefore(item, others[position - 1] || null);
    });
  },

  // Moving an element in the document takes focus from it; give it back.
  rearrange(change) {
    const focused = document.activeElement;
    this.rearranging = true;
    change();
    if (focused && focused !== document.activeElement && this.el.contains(focused)) focused.focus();
    this.rearranging = false;
  },

  announce(kind, item) {
    const words = this.el.dataset[kind]
      .replace("%{label}", item.dataset.label)
      .replace("%{position}", this.position(item))
      .replace("%{count}", this.items().length);
    this.el.querySelector("[role=status]").textContent = words;
  },
};

export default ArmatureReorderableList;
