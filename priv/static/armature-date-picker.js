/*
 * Armature date picker hook: the dialog of the APG Date Picker Dialog for
 * Armature.Components.Organisms.date_picker/1. Register it with the
 * calendar hook, which moves focus inside the grid:
 *
 *   import ArmatureCalendar from "../../deps/armature/priv/static/armature-calendar.js";
 *   import ArmatureDatePicker from "../../deps/armature/priv/static/armature-date-picker.js";
 *   let liveSocket = new LiveSocket("/live", Socket, {
 *     hooks: { ArmatureCalendar, ArmatureDatePicker },
 *     params: { _csrf_token: csrfToken },
 *   });
 *
 * The dialog is a native popover that the calendar button opens through
 * popovertarget, so without the hook a click opens it, and a click outside
 * or Escape closes it and returns focus to the button. The hook adds the
 * rest of the pattern:
 *
 * - Opening places the dialog below the input, aligned to its start edge,
 *   and focuses the input's date, else today. If the calendar shows another
 *   month, the calendar hook asks the application for it first.
 * - Choosing an enabled day sets the input's value, sends its input and
 *   change events, closes the dialog and returns focus to the button. A
 *   disabled day does nothing.
 * - Tab and Shift+Tab wrap inside the dialog.
 *
 * The button's aria-expanded follows the dialog, and a redraw keeps it and
 * the dialog's position. The hook sets the position through the CSSOM,
 * which a strict content security policy allows. It imports
 * armature-popover.js and armature-roving.js, which ship beside it. It has
 * no other dependencies, no inline script and no eval.
 */

import { placeAt, repositioner, follow } from "./armature-popover.js";
import { wrapTab } from "./armature-roving.js";

var STOPS = "button:not([tabindex='-1']), [tabindex='0']";

function input(hook) {
  return hook.el.querySelector("input[type=date]");
}

function button(hook) {
  return hook.el.querySelector("[aria-haspopup=dialog]");
}

function dialog(hook) {
  return hook.el.querySelector("[role=dialog]");
}

function calendar(hook) {
  return dialog(hook).querySelector(".armature-calendar");
}

function open(hook) {
  return dialog(hook).matches(":popover-open");
}

function place(hook) {
  placeAt(dialog(hook), input(hook));
}

function today(hook) {
  var marked = calendar(hook).querySelector("[aria-current=date]");
  return marked ? marked.dataset.date : null;
}

function focusStart(hook) {
  var date = input(hook).value || today(hook);
  if (!date) return;

  calendar(hook).dispatchEvent(new CustomEvent("armature:calendar-focus", { detail: { date: date } }));
}

function choose(hook, day) {
  var field = input(hook);
  field.value = day.dataset.date;
  field.dispatchEvent(new Event("input", { bubbles: true }));
  field.dispatchEvent(new Event("change", { bubbles: true }));
  // Hiding a popover that holds focus returns focus to its invoker.
  dialog(hook).hidePopover();
}

// The dialog's Tab stops: its buttons and the calendar's one focusable day.
function stops(hook) {
  return Array.prototype.slice.call(dialog(hook).querySelectorAll(STOPS));
}

var ArmatureDatePicker = {
  mounted: function () {
    var hook = this;
    var panel = dialog(hook);

    hook.reposition = repositioner(hook, open, place);

    panel.addEventListener("beforetoggle", function (event) {
      if (event.newState === "open") place(hook);
    });

    panel.addEventListener("toggle", function (event) {
      var expanded = event.newState === "open";
      button(hook).setAttribute("aria-expanded", String(expanded));
      follow(hook, expanded);
      if (expanded) focusStart(hook);
    });

    panel.addEventListener("click", function (event) {
      var day = event.target.closest("[role=grid] [data-date]");
      if (day && day.getAttribute("aria-disabled") !== "true") choose(hook, day);
    });

    panel.addEventListener("keydown", function (event) {
      if (event.key === "Tab") wrapTab(stops(hook), event);
    });
  },
};

export default ArmatureDatePicker;
