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
 * least one step. Home and End go to the minimum and the maximum. Each
 * change sends the native input and change events, so a form's phx-change
 * receives it as for any field.
 *
 * As the thumb moves, by key or pointer, the hook moves the filled track,
 * a class on the slider, armature-slider-at-N, and the value words in the
 * label row, with the unit in data-unit. The server renders the same after
 * each change.
 *
 * It has no dependencies, no inline script, no eval and sets no inline
 * styles, so it runs under a strict content security policy.
 */

var PREFIX = "armature-slider-at-";

function rangeOf(hook) {
  return hook.el.querySelector("input[type=range]");
}

function bound(input, name, fallback) {
  var number = parseFloat(input.getAttribute(name));
  return isNaN(number) ? fallback : number;
}

function limits(input) {
  var min = bound(input, "min", 0);
  var max = bound(input, "max", 100);
  var step = bound(input, "step", 1);
  return { min: min, max: Math.max(min, max), step: step > 0 ? step : 1 };
}

// The value on the nearest step, within the range, without float noise.
function settle(range, value) {
  var steps = Math.round((value - range.min) / range.step);
  var decimals = (String(range.step).split(".")[1] || "").length;
  var settled = Number((range.min + steps * range.step).toFixed(decimals));
  return Math.min(range.max, Math.max(range.min, settled));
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
      if (event.altKey || event.ctrlKey || event.metaKey || event.shiftKey) return;
      var to = target(input, event.key);
      if (to === null) return;

      event.preventDefault();
      var value = settle(limits(input), to);
      if (value === Number(input.value)) return;
      input.value = String(value);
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
