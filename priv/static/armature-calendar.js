/*
 * Armature calendar hook: the keyboard model of the grid in the APG Date
 * Picker Dialog for Armature.Components.Organisms.calendar/1.
 *
 * Register it in your LiveSocket under the name the markup uses:
 *
 *   import ArmatureCalendar from "../../deps/armature/priv/static/armature-calendar.js";
 *   let liveSocket = new LiveSocket("/live", Socket, {
 *     hooks: { ArmatureCalendar },
 *     params: { _csrf_token: csrfToken },
 *   });
 *
 * The server renders the month and makes one day the grid's Tab stop. Each
 * day is a native button, so without the hook Enter, Space and a click choose
 * it and the month buttons work. The hook adds the movement keys:
 *
 * - Left and Right move to the previous and next day; Up and Down to the
 *   same weekday a week before or after.
 * - Home and End move to the first and last day of the week.
 * - Page Up and Page Down move to the same day a month before or after, and
 *   with Shift a year; in a shorter month, to its last day.
 *
 * The calendar never shows a month with no day between its min and max.
 * Page Up and Page Down stop at the month of the bound they would pass, on
 * the bound's day. An arrow, Home or End that would leave for such a month
 * does nothing.
 *
 * The focused day becomes the grid's Tab stop. When the day is in another
 * month, the hook sends the calendar's navigate event with that month and
 * focuses the day once the month renders. Another hook can ask for a day by
 * dispatching an "armature:calendar-focus" event on the calendar with
 * { detail: { date: "YYYY-MM-DD" } }; the date picker does this when it
 * opens. A date in a month outside the bounds goes to the nearer bound.
 *
 * It imports armature-roving.js, which ships beside it. It has no other
 * dependencies, no inline script and no eval, and sets no inline styles.
 */

import { modified, setTabStop } from "./armature-roving.js";

var DAY = 86400000;

function parse(iso) {
  var parts = iso.split("-");
  return Date.UTC(Number(parts[0]), Number(parts[1]) - 1, Number(parts[2]));
}

function format(time) {
  return new Date(time).toISOString().slice(0, 10);
}

function firstOfMonth(time) {
  var date = new Date(time);
  return Date.UTC(date.getUTCFullYear(), date.getUTCMonth(), 1);
}

// The same day `months` months away, or that month's last day when it is
// shorter.
function addMonths(time, months) {
  var date = new Date(time);
  var first = Date.UTC(date.getUTCFullYear(), date.getUTCMonth() + months, 1);
  var target = new Date(first);
  var last = new Date(Date.UTC(target.getUTCFullYear(), target.getUTCMonth() + 1, 0)).getUTCDate();
  return Date.UTC(target.getUTCFullYear(), target.getUTCMonth(), Math.min(date.getUTCDate(), last));
}

// ISO day number: Monday 1 to Sunday 7.
function isoDay(time) {
  return new Date(time).getUTCDay() || 7;
}

function target(time, event, weekStart) {
  var sinceStart = (isoDay(time) - weekStart + 7) % 7;

  switch (event.key) {
    case "ArrowLeft":
      return time - DAY;
    case "ArrowRight":
      return time + DAY;
    case "ArrowUp":
      return time - 7 * DAY;
    case "ArrowDown":
      return time + 7 * DAY;
    case "Home":
      return time - sinceStart * DAY;
    case "End":
      return time + (6 - sinceStart) * DAY;
    case "PageUp":
      return addMonths(time, event.shiftKey ? -12 : -1);
    case "PageDown":
      return addMonths(time, event.shiftKey ? 12 : 1);
    default:
      return null;
  }
}

var PAGE_KEYS = ["PageUp", "PageDown"];

function lastOfMonth(time) {
  var date = new Date(time);
  return Date.UTC(date.getUTCFullYear(), date.getUTCMonth() + 1, 0);
}

// The day to move to: `time`, unless its month has no day within the
// calendar's bounds. Then the nearer bound when `clamp` is set, else null.
function bounded(hook, time, clamp) {
  var min = hook.el.dataset.min && parse(hook.el.dataset.min);
  var max = hook.el.dataset.max && parse(hook.el.dataset.max);

  if (min && lastOfMonth(time) < min) return clamp ? min : null;
  if (max && firstOfMonth(time) > max) return clamp ? max : null;
  return time;
}

function days(hook) {
  return Array.prototype.slice.call(hook.el.querySelectorAll("[role=grid] [data-date]"));
}

function day(hook, iso) {
  return hook.el.querySelector('[role=grid] [data-date="' + iso + '"]');
}

function focusDay(hook, iso) {
  var button = day(hook, iso);

  if (button) {
    setTabStop(days(hook), button);
    button.focus();
    hook.pending = null;
    return;
  }

  // The day is in another month: ask the application for that month, then
  // focus the day when it renders.
  hook.pending = iso;
  hook.pushEvent(hook.el.dataset.navigateEvent, {
    id: hook.el.id,
    month: format(firstOfMonth(parse(iso))),
  });
}

function onKeydown(hook, event) {
  var button = event.target.closest("[data-date]");
  if (!button || modified(event)) return;
  if (event.shiftKey && event.key !== "PageUp" && event.key !== "PageDown") return;

  // While another month is on its way, keys count from the day it will focus,
  // so two quick presses of Page Up move two months.
  var from = hook.pending || button.dataset.date;
  var next = target(parse(from), event, Number(hook.el.dataset.weekStart));
  if (next === null) return;

  event.preventDefault();
  next = bounded(hook, next, PAGE_KEYS.indexOf(event.key) !== -1);
  if (next !== null) focusDay(hook, format(next));
}

var ArmatureCalendar = {
  mounted: function () {
    var hook = this;
    hook.pending = null;

    hook.el.addEventListener("keydown", function (event) {
      onKeydown(hook, event);
    });

    hook.el.addEventListener("armature:calendar-focus", function (event) {
      focusDay(hook, format(bounded(hook, parse(event.detail.date), true)));
    });
  },

  // A redraw restores the server's Tab stop; keep it on the focused day, or
  // focus the day a month change was waiting for.
  updated: function () {
    if (this.pending && day(this, this.pending)) {
      focusDay(this, this.pending);
      return;
    }

    var focused = document.activeElement && document.activeElement.closest("[role=grid] [data-date]");
    if (focused && this.el.contains(focused)) setTabStop(days(this), focused);
  },
};

export default ArmatureCalendar;
