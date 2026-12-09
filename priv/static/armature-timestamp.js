/*
 * Armature timestamp hook: keeps a relative
 * Armature.Components.Atoms.timestamp/1 current, such as "5 minutes ago",
 * with no redraw from the server.
 *
 * Register it in your LiveSocket under the name the markup uses:
 *
 *   import ArmatureTimestamp from "../../deps/armature/priv/static/armature-timestamp.js";
 *   let liveSocket = new LiveSocket("/live", Socket, {
 *     hooks: { ArmatureTimestamp },
 *     params: { _csrf_token: csrfToken },
 *   });
 *
 * The element is phx-update="ignore", so LiveView merges only its data-*
 * attributes: the moment arrives in data-at, the exact words in data-exact
 * and the relative words in the other data attributes. The hook copies the
 * moment to datetime and writes both sets of words. It counts whole units
 * as the server does (Armature.Timestamp.relative/3): less than a minute
 * either way is "just now", then minutes, hours and days, with any part
 * unit dropped.
 *
 * One timer serves every timestamp on the page. It runs once a second while
 * any is mounted, and writes only words that have changed.
 *
 * It has no dependencies, no inline script and no eval.
 */
const MINUTE = 60;
const HOUR = 3600;
const DAY = 86400;

const mounted = new Set();
let timer = null;

function tick() {
  const now = Date.now();
  mounted.forEach(hook => hook.render(now));
}

function count(value, one, many) {
  return value === 1 ? one : many.replace("%{count}", String(value));
}

function amount(seconds, words) {
  if (seconds < MINUTE) return null;
  if (seconds < HOUR) return count(Math.floor(seconds / MINUTE), words.minute, words.minutes);
  if (seconds < DAY) return count(Math.floor(seconds / HOUR), words.hour, words.hours);
  return count(Math.floor(seconds / DAY), words.day, words.days);
}

function relative(at, now, words) {
  const seconds = Math.trunc((now - at) / 1000);
  const value = amount(Math.abs(seconds), words);
  if (value === null) return words.justNow;
  return (seconds > 0 ? words.past : words.future).replace("%{amount}", value);
}

const ArmatureTimestamp = {
  mounted() {
    mounted.add(this);
    this.render(Date.now());
    if (timer === null) timer = setInterval(tick, 1000);
  },

  updated() {
    this.render(Date.now());
  },

  destroyed() {
    mounted.delete(this);
    if (mounted.size === 0 && timer !== null) {
      clearInterval(timer);
      timer = null;
    }
  },

  render(now) {
    const words = this.el.dataset;
    const at = Date.parse(words.at);
    if (Number.isNaN(at)) return;
    if (this.el.getAttribute("datetime") !== words.at) this.el.setAttribute("datetime", words.at);
    this.write(".armature-timestamp-relative", relative(at, now, words));
    this.write(".armature-timestamp-exact", words.exact);
  },

  write(selector, text) {
    const part = this.el.querySelector(selector);
    if (part && part.textContent !== text) part.textContent = text;
  },
};

export default ArmatureTimestamp;
