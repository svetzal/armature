/*
 * Armature grid hook: one tab stop and cell-by-cell arrow-key movement for
 * Armature.Components.Organisms.data_table/1 when people sort or select from
 * it, following the ARIA data grid pattern.
 *
 * Register it in your LiveSocket under the name the markup uses:
 *
 *   import ArmatureGrid from "../../deps/armature/priv/static/armature-grid.js";
 *   let liveSocket = new LiveSocket("/live", Socket, {
 *     hooks: { ArmatureGrid },
 *     params: { _csrf_token: csrfToken },
 *   });
 *
 * The table's markup works without it: every sort button and row-label
 * button is a Tab stop, and a click or Enter activates it. When the hook
 * mounts, the grid becomes one tab stop. Tab enters it on the cell focused
 * last, else on a cell in the selected row, else on the first data cell.
 * The header row is part of the grid. A hidden row, such as the marker a
 * stream-fed table keeps in its body, is not.
 *
 * Up and Down move one row, Left and Right one column, without wrapping.
 * Home and End move to the first and last cell in the row, and Ctrl+Home and
 * Ctrl+End to the first and last cell in the grid. A cell whose only content
 * is one control, such as a sort button or a row-label button, gives focus to
 * that control, so Enter and Space activate it natively.
 *
 * In a selectable grid, selection follows focus between body rows: Up, Down,
 * Ctrl+Home and Ctrl+End select the row the focus lands on, by clicking it,
 * so the server receives the same event as a pointer click. Left, Right, Home
 * and End stay in the row and do not change the selection, and the header
 * row never does. Enter and Space select the focused body row.
 *
 * A LiveView patch removes the tabindex values the hook set, so after every
 * update the hook gives the tab stop back to the remembered cell. The server
 * renders every cell the hook focuses with tabindex="-1", so a patch never
 * leaves the focused cell unfocusable and focus stays on it. That includes
 * LiveView's acknowledgement of a row's selection event, which patches the
 * row without calling the hook.
 *
 * It imports armature-roving.js, which ships beside it. It has no other
 * dependencies, no inline script, no eval and sets no inline styles, so it
 * runs under a strict content security policy.
 */

import { CONTROLS, setTabStop } from "./armature-roving.js";

// A hidden row, such as the marker a stream-fed table keeps in its body,
// is not part of the grid.
function rows(table) {
  return Array.prototype.filter.call(table.rows, function (row) {
    return !row.hidden;
  });
}

function cells(row) {
  return Array.prototype.slice.call(row.cells);
}

function headerRow(row) {
  return row.parentElement.tagName === "THEAD";
}

// A cell whose only content is one control is reached through that control.
function focusTarget(cell) {
  var controls = cell.querySelectorAll(CONTROLS);
  if (controls.length === 1 && controls[0].textContent.trim() === cell.textContent.trim()) {
    return controls[0];
  }
  return cell;
}

function cellOf(table, element) {
  var cell = element && element.closest ? element.closest("th, td") : null;
  return cell && cell.closest("table") === table ? cell : null;
}

// A position names the cell by its row's id, so it survives a re-render
// that moves or replaces the row.
function positionOf(cell) {
  var row = cell.parentElement;
  return { row: headerRow(row) ? "header" : row.id, column: cells(row).indexOf(cell) };
}

function cellAt(table, position) {
  if (!position) return null;
  var row = rows(table).filter(function (candidate) {
    return position.row === "header" ? headerRow(candidate) : candidate.id === position.row;
  })[0];
  return row ? cells(row)[position.column] || null : null;
}

function selectedRow(table) {
  return table.querySelector("tbody tr[aria-selected=true]");
}

function firstDataCell(table) {
  var body = rows(table).filter(function (row) {
    return !headerRow(row);
  });
  return body[0] ? body[0].cells[0] : null;
}

function stopCell(hook) {
  var table = hook.el;
  var selected = selectedRow(table);
  return cellAt(table, hook.position) || (selected && selected.cells[0]) || firstDataCell(table);
}

function rove(hook) {
  var table = hook.el;
  var stop = stopCell(hook);
  var target = stop && focusTarget(stop);

  var reached = [];
  rows(table).forEach(function (row) {
    cells(row).forEach(function (cell) {
      reached.push(focusTarget(cell));
    });
  });
  setTabStop(reached, target);

  return target;
}

function selectable(row) {
  return !headerRow(row) && row.hasAttribute("aria-selected");
}

function select(row, target) {
  if (selectable(row) && row.getAttribute("aria-selected") !== "true") target.click();
}

function move(hook, cell, selecting) {
  hook.position = positionOf(cell);
  var target = rove(hook);
  target.focus();
  cell.scrollIntoView({ block: "nearest", inline: "nearest" });
  if (selecting) select(cell.parentElement, target);
}

function destination(table, cell, event) {
  var all = rows(table);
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

function onKeydown(hook, event) {
  if (event.altKey || event.metaKey || event.shiftKey) return;

  var table = hook.el;
  var cell = cellOf(table, event.target);
  // Keys inside a cell with several controls belong to those controls.
  if (!cell || focusTarget(cell) !== event.target) return;

  if ((event.key === "Enter" || event.key === " ") && !event.ctrlKey) {
    // A control activates natively; a plain body cell selects its row.
    if (event.target !== cell) return;
    event.preventDefault();
    select(cell.parentElement, cell);
    return;
  }

  var target = destination(table, cell, event);
  if (!target) return;

  // At an edge the key does nothing, rather than scrolling the region.
  event.preventDefault();
  if (target === cell) return;

  var vertical = target.parentElement !== cell.parentElement;
  move(hook, target, vertical);
}

var ArmatureGrid = {
  mounted: function () {
    var hook = this;

    hook.el.addEventListener("keydown", function (event) {
      onKeydown(hook, event);
    });

    // Focus that arrives by pointer or script also moves the tab stop, so
    // Tab returns to the cell the person last used.
    hook.el.addEventListener("focusin", function (event) {
      var cell = cellOf(hook.el, event.target);
      if (cell && focusTarget(cell) === event.target) {
        hook.position = positionOf(cell);
        rove(hook);
      }
    });

    // Whether focus is in the grid, kept from focus events rather than read
    // when a patch begins: a stream that resets removes the focused row
    // during the patch, so focus has already fallen to the body by then.
    // Focus leaves only when it goes somewhere else, or to the body from an
    // element that is still on the page; a removed element does not count.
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

    rove(hook);
  },

  beforeUpdate: function () {
    if (this.el.contains(document.activeElement)) this.hadFocus = true;
  },

  // A patch that moves or replaces the focused cell, such as rows reordered
  // by a sort or a stream streamed again, takes focus away; the remembered
  // position gives it back. Focus that a person moved elsewhere stays there.
  updated: function () {
    rove(this);
    var active = document.activeElement;
    var lost = !active || active === document.body;
    if (this.hadFocus && lost) {
      var cell = cellAt(this.el, this.position);
      if (cell) focusTarget(cell).focus({ preventScroll: true });
    }
  },
};

export default ArmatureGrid;
