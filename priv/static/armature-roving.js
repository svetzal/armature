/*
 * Armature roving focus: the arrow-key and tab-stop model the keyboard hooks
 * share, with the table cell helpers of the grids and the Tab wrap of the
 * dialogs. armature-toolbar.js, armature-tabs.js, armature-menu.js,
 * armature-list.js, armature-calendar.js, armature-tree.js,
 * armature-grid.js, armature-treegrid.js, armature-dialog.js and
 * armature-date-picker.js import it from beside them, so it ships with them
 * in priv/static. It is not a hook and has no default export.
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

// The cells of a table row, header cells included, in order.
export function cells(row) {
  return Array.prototype.slice.call(row.cells);
}

// The cell of table that holds element, or null when element is outside it.
export function cellOf(table, element) {
  var cell = element && element.closest ? element.closest("th, td") : null;
  return cell && cell.closest("table") === table ? cell : null;
}

// A cell whose only content is one control is reached through that control.
export function focusTarget(cell) {
  var controls = cell.querySelectorAll(CONTROLS);
  if (controls.length === 1 && controls[0].textContent.trim() === cell.textContent.trim()) {
    return controls[0];
  }
  return cell;
}

// Keeps Tab and Shift+Tab inside a dialog: Tab on the last of stops goes to
// the first, and Shift+Tab on the first goes to the last. With no stops the
// key is left alone.
export function wrapTab(stops, event) {
  if (stops.length === 0) return;

  var first = stops[0];
  var last = stops[stops.length - 1];

  if (event.shiftKey && document.activeElement === first) {
    event.preventDefault();
    last.focus();
  } else if (!event.shiftKey && document.activeElement === last) {
    event.preventDefault();
    first.focus();
  }
}
