/*
 * Armature treegrid hook: the keys, clicks and roving focus of the APG
 * Treegrid for Armature.Components.Organisms.tree_grid/1, single-select on
 * rows, with rows and cells both taking focus.
 *
 * Register it in your LiveSocket under the name the markup uses:
 *
 *   import ArmatureTreegrid from "../../deps/armature/priv/static/armature-treegrid.js";
 *   let liveSocket = new LiveSocket("/live", Socket, {
 *     hooks: { ArmatureTreegrid },
 *     params: { _csrf_token: csrfToken },
 *   });
 *
 * The treegrid is one Tab stop: the row or cell focused last, else the
 * selected row, else the first row. On a row the tree's keys move, expand
 * and collapse; in a cell the grid's keys move. Selection never follows
 * focus: Enter and Space select the focused row.
 *
 * The application owns expansion and selection. The hook sends the table's
 * data-expand-event with {keys, expanded} and data-select-event with
 * {keys, selected}, and the server renders the result. Collapsed parents
 * render no rows, so every body row on the page is visible.
 *
 * It imports armature-roving.js and armature-tree-row.js, which ship beside
 * it. It has no other dependencies, no inline script, no eval and sets no
 * inline styles, so it runs under a strict content security policy.
 */

import {
  cellAt,
  cellOf,
  cellStep,
  cellStops,
  focusTarget,
  noteFocus,
  positionOf as cellPosition,
  restoreFocus,
  rowAt,
  setTabStop,
  trackFocus,
} from "./armature-roving.js";
import { isParent, isExpanded, onChevron } from "./armature-tree-row.js";

function bodyRows(table) {
  return table.tBodies[0] ? Array.prototype.slice.call(table.tBodies[0].rows) : [];
}

function isBody(row) {
  return row.parentElement.tagName === "TBODY";
}

function level(row) {
  return Number(row.getAttribute("aria-level"));
}

// The row that holds row in its group: the nearest row above at one level up.
function parentRow(table, row) {
  var rows = bodyRows(table);
  for (var index = rows.indexOf(row) - 1; index >= 0; index--) {
    if (level(rows[index]) < level(row)) return rows[index];
  }
  return null;
}

// Whether element is in a row below parent's, inside parent's group.
function inside(table, parent, element) {
  var row = element && element.closest ? element.closest("tr") : null;
  if (!row || !isBody(row) || row === parent) return false;
  var rows = bodyRows(table);
  for (var index = rows.indexOf(parent) + 1; index < rows.length; index++) {
    if (level(rows[index]) <= level(parent)) return false;
    if (rows[index] === row) return true;
  }
  return false;
}

// A position is the grids' cell position, or, for a row that takes focus
// itself, its id with a column of "row".
function positionOf(element) {
  return element.tagName === "TR" ? { row: element.id, column: "row" } : cellPosition(element);
}

function elementAt(table, position) {
  if (position && position.column === "row") return rowAt(table, position);
  var cell = cellAt(table, position);
  return cell && focusTarget(cell);
}

function rove(hook) {
  var table = hook.el;
  var rows = bodyRows(table);
  var stop =
    elementAt(table, hook.position) ||
    table.querySelector("tbody tr[aria-selected=true]") ||
    rows[0];

  setTabStop(rows.concat(cellStops(table)), stop);
}

function chevronClick(table, event) {
  var row = event.target.closest("tr");
  if (!row || !isBody(row) || !isParent(row)) return null;
  var cell = cellOf(table, event.target);
  return cell === row.cells[0] && onChevron(row, event) ? row : null;
}

var ArmatureTreegrid = {
  mounted: function () {
    var hook = this;
    var table = this.el;
    this.position = null;

    table.addEventListener("keydown", function (event) {
      hook.keydown(event);
    });

    // A press on a parent row's chevron column leaves focus where it is.
    table.addEventListener("mousedown", function (event) {
      if (chevronClick(table, event)) event.preventDefault();
    });

    table.addEventListener("click", function (event) {
      var parent = chevronClick(table, event);
      if (parent) {
        var collapsing = isExpanded(parent);
        // Collapsing the parent that holds focus moves focus to it.
        if (collapsing && inside(table, parent, document.activeElement)) hook.focus(parent);
        hook.expand(parent, !collapsing);
        return;
      }

      var row = event.target.closest("tr");
      if (!row || !isBody(row) || event.target.closest("a, button, input, select, textarea")) return;
      hook.select(row);
    });

    // Focus that arrives by pointer or script also moves the tab stop.
    table.addEventListener("focusin", function (event) {
      var target = event.target;
      var cell = cellOf(table, target);
      var isRow = target.tagName === "TR" && isBody(target);
      if (isRow || (cell && focusTarget(cell) === target)) {
        hook.position = positionOf(isRow ? target : cell);
        rove(hook);
      }
    });

    trackFocus(this);
    rove(this);
  },

  beforeUpdate: function () {
    noteFocus(this);
  },

  updated: function () {
    rove(this);
    restoreFocus(this, elementAt(this.el, this.position));
  },

  focus: function (element) {
    this.position = positionOf(element.closest("th, td") || element);
    rove(this);
    var target = element.tagName === "TR" ? element : focusTarget(element);
    target.focus();
    target.scrollIntoView({ block: "nearest", inline: "nearest" });
  },

  expand: function (row, expanded) {
    this.pushEvent(this.el.getAttribute("data-expand-event"), {
      keys: [row.getAttribute("data-key")],
      expanded: String(expanded),
    });
  },

  select: function (row) {
    this.pushEvent(this.el.getAttribute("data-select-event"), {
      keys: [row.getAttribute("data-key")],
      selected: "true",
    });
  },

  keydown: function (event) {
    if (event.altKey || event.metaKey || event.shiftKey) return;
    var table = this.el;
    var target = event.target;
    var handled;

    if (target.tagName === "TR" && isBody(target) && target.closest("table") === table) {
      handled = this.rowKey(event, target);
    } else {
      var cell = cellOf(table, target);
      // Keys inside a cell with several controls belong to those controls.
      if (!cell || focusTarget(cell) !== target) return;
      handled = this.cellKey(event, cell);
    }

    if (handled) event.preventDefault();
  },

  // The tree's keys, with focus on a row.
  rowKey: function (event, row) {
    var table = this.el;
    var rows = bodyRows(table);
    var index = rows.indexOf(row);
    var to = null;

    // Ctrl+Home and Ctrl+End act as Home and End; the rest are not the row's.
    if (event.ctrlKey && event.key !== "Home" && event.key !== "End") return false;

    switch (event.key) {
      case "ArrowDown":
        to = rows[index + 1];
        break;
      case "ArrowUp":
        to = rows[index - 1];
        break;
      case "Home":
        to = rows[0];
        break;
      case "End":
        to = rows[rows.length - 1];
        break;
      case "ArrowRight":
        if (isParent(row) && !isExpanded(row)) this.expand(row, true);
        else if (row.getAttribute("aria-busy") !== "true") to = row.cells[0];
        break;
      case "ArrowLeft":
        if (isExpanded(row)) this.expand(row, false);
        else to = parentRow(table, row);
        break;
      case "Enter":
      case " ":
        this.select(row);
        break;
      default:
        return false;
    }

    if (to && to !== row) this.focus(to);
    return true;
  },

  // The grid's keys, with focus in a cell.
  cellKey: function (event, cell) {
    var row = cell.parentElement;

    if (!event.ctrlKey && (event.key === "Enter" || event.key === " ")) {
      // A control activates natively; a body cell selects its row.
      if (focusTarget(cell) !== cell) return false;
      if (isBody(row)) this.select(row);
      return true;
    }

    // From the first cell of a body row, back to the row.
    if (!event.ctrlKey && event.key === "ArrowLeft" && isBody(row) && cell === row.cells[0]) {
      this.focus(row);
      return true;
    }

    var to = cellStep(this.el, cell, event);
    if (!to) return false;
    if (to !== cell) this.focus(to);
    return true;
  },
};

export default ArmatureTreegrid;
