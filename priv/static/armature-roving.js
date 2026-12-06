/*
 * Armature roving focus: the arrow-key and tab-stop model the keyboard hooks
 * share. armature-toolbar.js, armature-tabs.js, armature-menu.js,
 * armature-list.js and armature-grid.js import it from beside them, so it
 * ships with them in priv/static. It is not a hook and has no default export.
 *
 * It has no dependencies, no inline script, no eval and sets no inline
 * styles, so it runs under a strict content security policy.
 */

// The elements that can take focus inside a composite widget.
export var CONTROLS = "a[href], button, input, select, textarea, [tabindex]";

var NEXT = { horizontal: "ArrowRight", vertical: "ArrowDown" };
var PREVIOUS = { horizontal: "ArrowLeft", vertical: "ArrowUp" };

// A widget is horizontal unless its aria-orientation says vertical.
export function orientation(element) {
  return element.getAttribute("aria-orientation") === "vertical" ? "vertical" : "horizontal";
}

// A key held with Alt, Ctrl or Meta belongs to the browser or the platform.
export function modified(event) {
  return event.altKey || event.ctrlKey || event.metaKey;
}

// The item a movement key goes to from items[index]: the next or previous
// item along the axis, or the first or last for Home and End. Without wrap,
// the next or previous key at an end stays on the current item. Any other
// key is not movement and gives null.
export function step(items, index, key, axis, wrap) {
  var last = items.length - 1;

  if (key === NEXT[axis]) {
    if (index < last) return items[index + 1];
    return wrap ? items[0] : items[index];
  }
  if (key === PREVIOUS[axis]) {
    if (index > 0) return items[index - 1];
    return wrap ? items[last] : items[index];
  }
  if (key === "Home") return items[0];
  if (key === "End") return items[last];
  return null;
}

// Makes stop the one tab stop among items; the rest stay focusable by script.
export function setTabStop(items, stop) {
  items.forEach(function (item) {
    item.setAttribute("tabindex", item === stop ? "0" : "-1");
  });
}
