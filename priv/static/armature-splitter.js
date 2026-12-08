/*
 * Armature splitter hook: the keys and drag of the APG Window Splitter for
 * the separator of Armature.Components.Layouts.split/1.
 *
 * Register it in your LiveSocket under the name the markup uses:
 *
 *   import ArmatureSplitter from "../../deps/armature/priv/static/armature-splitter.js";
 *   let liveSocket = new LiveSocket("/live", Socket, {
 *     hooks: { ArmatureSplitter },
 *     params: { _csrf_token: csrfToken },
 *   });
 *
 * The separator's value is the primary region's share of the split, a whole
 * percentage between its aria-valuemin and aria-valuemax. Left and Right
 * move it by the split's data-step, toward the arrow: in a right-to-left
 * page the primary region is on the right, so Right makes it smaller. Home
 * and End go to the minimum and the maximum. A drag moves it with the
 * pointer, a whole percentage at a time, and does not move focus.
 *
 * The application owns the position. The hook shows each move at once and
 * sends each settled position, after a key or on release after a drag, as
 * {value} to the split's data-resize-event; the application renders it back.
 *
 * The position is a class on the split, armature-split-at-N, so the hook
 * sets no inline styles. It has no dependencies, no inline script and no
 * eval, so it runs under a strict content security policy.
 */

var PREFIX = "armature-split-at-";

function separatorOf(split) {
  return split.querySelector(":scope > [role=separator]");
}

function number(element, name) {
  return Number(element.getAttribute(name));
}

function current(separator) {
  return number(separator, "aria-valuenow");
}

function clamp(separator, value) {
  return Math.min(number(separator, "aria-valuemax"), Math.max(number(separator, "aria-valuemin"), value));
}

function rtl(split) {
  return getComputedStyle(split).direction === "rtl";
}

// Shows value at once, before the server renders it back.
function show(split, separator, value) {
  split.classList.remove(PREFIX + current(separator));
  split.classList.add(PREFIX + value);
  separator.setAttribute("aria-valuenow", String(value));
}

// The whole percentage of the split's width at the pointer, from the
// primary region's side.
function atPointer(split, event) {
  var box = split.getBoundingClientRect();
  var from = rtl(split) ? box.right - event.clientX : event.clientX - box.left;
  return Math.round((from / box.width) * 100);
}

var ArmatureSplitter = {
  mounted: function () {
    var hook = this;
    var split = this.el;
    var separator = separatorOf(split);
    this.dragStart = null;

    separator.addEventListener("keydown", function (event) {
      hook.keydown(event);
    });

    // A press on the separator starts a drag and leaves focus where it is.
    separator.addEventListener("mousedown", function (event) {
      event.preventDefault();
    });

    separator.addEventListener("pointerdown", function (event) {
      if (event.button !== 0) return;
      event.preventDefault();
      separator.setPointerCapture(event.pointerId);
      hook.dragStart = current(separator);
      separator.classList.add("armature-pane-separator-dragging");
    });

    separator.addEventListener("pointermove", function (event) {
      if (hook.dragStart === null) return;
      var value = clamp(separator, atPointer(split, event));
      if (value !== current(separator)) show(split, separator, value);
    });

    function release() {
      if (hook.dragStart === null) return;
      var start = hook.dragStart;
      hook.dragStart = null;
      separator.classList.remove("armature-pane-separator-dragging");
      if (current(separator) !== start) hook.report(current(separator));
    }

    separator.addEventListener("pointerup", release);
    separator.addEventListener("pointercancel", release);
  },

  keydown: function (event) {
    if (event.altKey || event.ctrlKey || event.metaKey || event.shiftKey) return;
    var split = this.el;
    var separator = separatorOf(split);
    var step = Number(split.getAttribute("data-step"));
    var value = current(separator);
    var to;

    switch (event.key) {
      case "ArrowLeft":
        to = value + (rtl(split) ? step : -step);
        break;
      case "ArrowRight":
        to = value + (rtl(split) ? -step : step);
        break;
      case "Home":
        to = number(separator, "aria-valuemin");
        break;
      case "End":
        to = number(separator, "aria-valuemax");
        break;
      default:
        return;
    }

    event.preventDefault();
    to = clamp(separator, to);
    if (to === value) return;
    show(split, separator, to);
    this.report(to);
  },

  report: function (value) {
    this.pushEvent(this.el.getAttribute("data-resize-event"), { value: value });
  },
};

export default ArmatureSplitter;
