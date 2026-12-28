/*
 * Armature slider hook: the keys of the APG Slider, the same in every
 * browser, and the filled track and value words that follow the thumb, for
 * Armature.Components.Molecules.field/1 with type="range".
 *
 * Register it in your LiveSocket under the name the markup uses:
 *
 *   import ArmatureSlider from "../../deps/armature/priv/static/armature-slider.js";
 *   let liveSocket = new LiveSocket("/live", Socket, {
 *     hooks: { ArmatureSlider },
 *     params: { _csrf_token: csrfToken },
 *   });
 *
 * Right and Up increase the value by one step, Left and Down decrease it. In
 * a right-to-left page Left and Right move the thumb in their direction, so
 * Left increases the value; browsers disagree on this, so the hook handles
 * every key itself. Page Up and Page Down move a tenth of the range, and at
 * least one step. Home and End go to the minimum and the maximum. The input
 * keeps the value in its range and on its steps, as it does for a pointer;
 * the hook only says where the key goes. Each change sends the native input
 * and change events, so a form's phx-change receives it as for any field.
 *
 * As the thumb moves, by key or pointer, the hook moves the filled track,
 * a class on the slider, armature-slider-at-N, and the value words in the
 * label row, with the unit in data-unit. The server renders the same after
 * each change.
 *
 * The server renders the same value, words and fill for what it is given
 * (Armature.Components.Molecules.field/1): a limit, step or value that is not
 * a number counts as not set, and a maximum below the minimum counts as the
 * minimum.
 *
 * It imports armature-roving.js, which ships beside it. It has no other
 * dependencies, no inline script, no eval and sets no inline styles, so it
 * runs under a strict content security policy.
 */

import { modified } from "./armature-roving.js";

var PREFIX = "armature-slider-at-";

function rangeOf(hook) {
  return hook.el.querySelector("input[type=range]");
}

function bound(input, name, fallback) {
  var number = Number(input.getAttribute(name) || NaN);
  return isNaN(number) ? fallback : number;
}

function limits(input) {
  var min = bound(input, "min", 0);
  var max = bound(input, "max", 100);
  var step = bound(input, "step", 1);
  return { min: min, max: Math.max(min, max), step: step > 0 ? step : 1 };
}

function sync(hook) {
  var input = rangeOf(hook);
  var range = limits(input);
  var value = Number(input.value);
  var share = range.max > range.min ? Math.round(((value - range.min) / (range.max - range.min)) * 100) : 0;
  var words = input.value + (hook.el.getAttribute("data-unit") || "");

  Array.prototype.slice.call(hook.el.classList).forEach(function (name) {
    if (name.indexOf(PREFIX) === 0 && name !== PREFIX + share) hook.el.classList.remove(name);
  });
  hook.el.classList.add(PREFIX + share);
  input.setAttribute("aria-valuetext", words);

  var shown = document.getElementById(input.id + "-value");
  if (shown) shown.textContent = words;
}

// Where a key goes, before the input settles it, or null for any other key.
function target(input, key) {
  var range = limits(input);
  var value = Number(input.value);
  var rtl = getComputedStyle(input).direction === "rtl";
  var page = Math.max(range.step, Math.round((range.max - range.min) / 10 / range.step) * range.step);

  switch (key) {
    case "ArrowRight":
      return value + (rtl ? -range.step : range.step);
    case "ArrowLeft":
      return value + (rtl ? range.step : -range.step);
    case "ArrowUp":
      return value + range.step;
    case "ArrowDown":
      return value - range.step;
    case "PageUp":
      return value + page;
    case "PageDown":
      return value - page;
    case "Home":
      return range.min;
    case "End":
      return range.max;
    default:
      return null;
  }
}

var ArmatureSlider = {
  mounted: function () {
    var hook = this;
    var input = rangeOf(this);

    input.addEventListener("keydown", function (event) {
      if (modified(event) || event.shiftKey) return;
      var to = target(input, event.key);
      if (to === null) return;

      event.preventDefault();
      var before = input.value;
      // Without float noise; the input puts it on a step within the range.
      input.value = String(Number(to.toFixed(12)));
      if (input.value === before) return;
      input.dispatchEvent(new Event("input", { bubbles: true }));
      input.dispatchEvent(new Event("change", { bubbles: true }));
    });

    input.addEventListener("input", function () {
      sync(hook);
    });

    sync(this);
  },

  updated: function () {
    sync(this);
  },
};

export default ArmatureSlider;
