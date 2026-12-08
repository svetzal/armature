/*
 * Armature list hook: one tab stop, arrow-key movement and selection that
 * follows focus for the listbox in Armature.Components.Templates.list_inspector/1,
 * following the ARIA single-select listbox pattern.
 *
 * Register it in your LiveSocket under the name the markup uses:
 *
 *   import ArmatureList from "../../deps/armature/priv/static/armature-list.js";
 *   let liveSocket = new LiveSocket("/live", Socket, {
 *     hooks: { ArmatureList },
 *     params: { _csrf_token: csrfToken },
 *   });
 *
 * The list's markup works without it: every option is a Tab stop, and a
 * click or Enter selects it through LiveView's own bindings. When the hook
 * mounts it gives the options a roving tabindex, so the list is one tab stop
 * that Tab enters on the selected option, or the first when none is selected.
 * Up and Down move to the previous and next option, Home and End to the first
 * and last, without wrapping. Moving selects the option the focus lands on,
 * by clicking it, so the server receives the same event as a pointer click.
 * Space selects the focused option too. The option scrolls into view.
 *
 * A LiveView patch renders every option as a Tab stop again, so the hook
 * applies the roving tabindex after every update, keeping the focused option
 * as the tab stop while focus is in the list. A patch that moves the focused
 * option, such as options inserted above it, takes focus away; the hook gives
 * it back when the option is still in the list.
 *
 * It imports armature-roving.js, which ships beside it. It has no other
 * dependencies, no inline script, no eval and sets no inline styles, so it
 * runs under a strict content security policy.
 */

import { modified, step, setTabStop } from "./armature-roving.js";

function options(list) {
  return Array.prototype.slice.call(list.querySelectorAll("[role=option]"));
}

function rove(list, chosen) {
  var items = options(list);
  var stop =
    items.indexOf(chosen) !== -1
      ? chosen
      : items.filter(function (item) {
          return item.getAttribute("aria-selected") === "true";
        })[0] || items[0];

  setTabStop(items, stop);
}

function move(list, target) {
  rove(list, target);
  target.focus();
  target.scrollIntoView({ block: "nearest" });
  if (target.getAttribute("aria-selected") !== "true") target.click();
}

function onKeydown(list, event) {
  if (modified(event) || event.shiftKey) return;

  var items = options(list);
  var index = items.indexOf(event.target);
  if (index === -1) return;

  if (event.key === " ") {
    event.preventDefault();
    if (event.target.getAttribute("aria-selected") !== "true") event.target.click();
    return;
  }

  var target = step(items, index, event.key, "vertical", false);
  if (!target) return;

  // At an end the key does nothing, rather than scrolling the region.
  event.preventDefault();
  if (target !== event.target) move(list, target);
}

var ArmatureList = {
  mounted: function () {
    var list = this.el;

    list.addEventListener("keydown", function (event) {
      onKeydown(list, event);
    });

    // Focus that arrives by pointer or script also moves the tab stop.
    list.addEventListener("focusin", function (event) {
      if (options(list).indexOf(event.target) !== -1) rove(list, event.target);
    });

    rove(list, null);
  },

  beforeUpdate: function () {
    var focused = document.activeElement;
    this.focusedId = this.el.contains(focused) ? focused.id : null;
  },

  updated: function () {
    var focused = document.activeElement;
    if (this.focusedId && !this.el.contains(focused)) {
      var option = document.getElementById(this.focusedId);
      if (option && this.el.contains(option)) {
        option.focus({ preventScroll: true });
        focused = option;
      }
    }
    rove(this.el, this.el.contains(focused) ? focused : null);
  },
};

export default ArmatureList;
