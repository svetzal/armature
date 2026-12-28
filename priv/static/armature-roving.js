/*
 * Armature roving focus: the arrow-key and tab-stop model the keyboard hooks
 * share, with the cell model of the grids (positions, tab stops, movement
 * keys and focus recovery), the type-ahead of the menu and the tree, and the
 * Tab wrap of the dialogs.
 * armature-toolbar.js, armature-tabs.js, armature-menu.js, armature-list.js,
 * armature-calendar.js, armature-tree.js, armature-grid.js,
 * armature-treegrid.js, armature-dialog.js, armature-date-picker.js,
 * armature-slider.js and armature-splitter.js import it from beside them, so
 * it ships with them in priv/static. It is not a hook and has no default
 * export.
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

// The next item after items[index] whose words start with character, in any
// case, wrapping back to the current item; null when none does. wordsOf gives
// an item's words.
export function typeAhead(items, index, character, wordsOf) {
  var wanted = character.toLowerCase();

  for (var ahead = 1; ahead <= items.length; ahead++) {
    var item = items[(index + ahead) % items.length];
    if (wordsOf(item).trim().toLowerCase().indexOf(wanted) === 0) return item;
  }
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

// The rows of a grid, header row included, in order. A hidden row, such as
// the marker a stream-fed table keeps in its body, is not part of the grid.
export function tableRows(table) {
  return Array.prototype.filter.call(table.rows, function (row) {
    return !row.hidden;
  });
}

// Whether row is in the table's header.
export function inHeader(row) {
  return row.parentElement.tagName === "THEAD";
}

// A position names the cell by its row's id, so it survives a re-render
// that moves or replaces the row.
export function positionOf(cell) {
  var row = cell.parentElement;
  return { row: inHeader(row) ? "header" : row.id, column: cells(row).indexOf(cell) };
}

// The row a position names, or null when it is not on the page.
export function rowAt(table, position) {
  if (!position) return null;
  var row = tableRows(table).filter(function (candidate) {
    return position.row === "header" ? inHeader(candidate) : candidate.id === position.row;
  })[0];
  return row || null;
}

// The cell a position names, or null when it is not on the page.
export function cellAt(table, position) {
  var row = rowAt(table, position);
  return row ? cells(row)[position.column] || null : null;
}

// The element that takes focus for each cell of the grid, in order.
export function cellStops(table) {
  var stops = [];
  tableRows(table).forEach(function (row) {
    cells(row).forEach(function (cell) {
      stops.push(focusTarget(cell));
    });
  });
  return stops;
}

// The cell a movement key goes to from cell. Up and Down move one row, Left
// and Right one column, without wrapping: at an edge the key stays on the
// current cell. Home and End go to the ends of the row, and with Ctrl to the
// first and last cell of the grid. Any other key is not movement and gives
// null.
export function cellStep(table, cell, event) {
  var all = tableRows(table);
  var row = cell.parentElement;
  var rowIndex = all.indexOf(row);
  var column = cells(row).indexOf(cell);
  var last = all[all.length - 1];

  if (event.ctrlKey && event.key === "Home") return all[0].cells[0];
  if (event.ctrlKey && event.key === "End") return last.cells[last.cells.length - 1];
  if (event.ctrlKey) return null;

  switch (event.key) {
    case "ArrowDown":
      return all[rowIndex + 1] ? all[rowIndex + 1].cells[column] : cell;
    case "ArrowUp":
      return all[rowIndex - 1] ? all[rowIndex - 1].cells[column] : cell;
    case "ArrowRight":
      return row.cells[column + 1] || cell;
    case "ArrowLeft":
      return row.cells[column - 1] || cell;
    case "Home":
      return row.cells[0];
    case "End":
      return row.cells[row.cells.length - 1];
    default:
      return null;
  }
}

// Whether focus is in the hook's element, kept in hook.hadFocus from focus
// events rather than read when a patch begins: a stream that resets removes
// the focused row during the patch, so focus has already fallen to the body
// by then. Focus leaves only when it goes somewhere else, or to the body from
// an element that is still on the page; a removed element does not count.
// Call trackFocus when the hook mounts, noteFocus before an update and
// restoreFocus after it.
export function trackFocus(hook) {
  hook.el.addEventListener("focusin", function () {
    hook.hadFocus = true;
  });
  hook.el.addEventListener("focusout", function (event) {
    if (event.relatedTarget && hook.el.contains(event.relatedTarget)) return;
    var left = event.target;
    queueMicrotask(function () {
      if (left.isConnected) hook.hadFocus = false;
    });
  });
}

export function noteFocus(hook) {
  if (hook.el.contains(document.activeElement)) hook.hadFocus = true;
}

// A patch that moves or replaces the focused element, such as rows reordered
// by a sort or a stream streamed again, takes focus away; this gives it to
// target, the element at the remembered position, if there is one. Focus that
// a person moved elsewhere stays there.
export function restoreFocus(hook, target) {
  var active = document.activeElement;
  var lost = !active || active === document.body;
  if (hook.hadFocus && lost && target) target.focus({ preventScroll: true });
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
