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
 * It imports armature-roving.js, which ships beside it. It has no other
 * dependencies, no inline script, no eval and sets no inline styles, so it
 * runs under a strict content security policy.
 */

import { CONTROLS, setTabStop } from "./armature-roving.js";

function bodyRows(table) {
  return table.tBodies[0] ? Array.prototype.slice.call(table.tBodies[0].rows) : [];
}

function allRows(table) {
  return Array.prototype.slice.call(table.rows);
}

function cells(row) {
  return Array.prototype.slice.call(row.cells);
}

function isBody(row) {
  return row.parentElement.tagName === "TBODY";
}

function level(row) {
  return Number(row.getAttribute("aria-level"));
}

function isParent(row) {
  return row.hasAttribute("aria-expanded");
}

function isExpanded(row) {
  return row.getAttribute("aria-expanded") === "true";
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

// A position names a row by its key, so it survives a re-render; a column
// of "row" means the row itself.
function positionOf(element) {
  var row = element.closest("tr");
  var where = isBody(row) ? row.getAttribute("data-key") : "header";
  if (element === row) return { row: where, column: "row" };
  return { row: where, column: cells(row).indexOf(element.closest("th, td")) };
}

function elementAt(table, position) {
  if (!position) return null;
  var row = allRows(table).filter(function (candidate) {
    return position.row === "header" ? !isBody(candidate) : candidate.getAttribute("data-key") === position.row;
  })[0];
  if (!row) return null;
  if (position.column === "row") return row;
  var cell = cells(row)[position.column];
  return cell ? focusTarget(cell) : null;
}

function rove(hook) {
  var table = hook.el;
  var rows = bodyRows(table);
  var stop =
    elementAt(table, hook.position) ||
    table.querySelector("tbody tr[aria-selected=true]") ||
    rows[0];

  var reached = rows.slice();
  allRows(table).forEach(function (row) {
    cells(row).forEach(function (cell) {
      reached.push(focusTarget(cell));
    });
  });
  setTabStop(reached, stop);
}

function wordsOf(row) {
  return row.querySelector(".armature-tree-words");
}

// A click from the cell's inline start to the words is on the chevron
// column.
function onChevron(row, event) {
  var box = wordsOf(row).getBoundingClientRect();
  var rtl = getComputedStyle(row).direction === "rtl";
  return rtl ? event.clientX > box.right : event.clientX < box.left;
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

    rove(this);
  },

  beforeUpdate: function () {
    this.hadFocus = this.el.contains(document.activeElement);
  },

  // A patch that moves the focused row, such as rows added above it, takes
  // focus away; the remembered position gives it back.
  updated: function () {
    rove(this);
    if (this.hadFocus && !this.el.contains(document.activeElement)) {
      var target = elementAt(this.el, this.position);
      if (target) target.focus({ preventScroll: true });
    }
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
    var table = this.el;
    var row = cell.parentElement;
    var rows = allRows(table);
    var rowIndex = rows.indexOf(row);
    var column = cells(row).indexOf(cell);
    var last = rows[rows.length - 1];
    var to = null;

    if (event.ctrlKey) {
      if (event.key === "Home") to = rows[0].cells[0];
      else if (event.key === "End") to = last.cells[last.cells.length - 1];
      else return false;
    } else {
      switch (event.key) {
        case "Enter":
        case " ":
          // A control activates natively; a body cell selects its row.
          if (focusTarget(cell) !== cell) return false;
          if (isBody(row)) this.select(row);
          return true;
        case "ArrowDown":
          to = rows[rowIndex + 1] ? rows[rowIndex + 1].cells[column] : cell;
          break;
        case "ArrowUp":
          to = rows[rowIndex - 1] ? rows[rowIndex - 1].cells[column] : cell;
          break;
        case "ArrowRight":
          to = row.cells[column + 1] || cell;
          break;
        case "ArrowLeft":
          // From the first cell of a body row, back to the row.
          if (column === 0 && isBody(row)) {
            this.focus(row);
            return true;
          }
          to = row.cells[column - 1] || cell;
          break;
        case "Home":
          to = row.cells[0];
          break;
        case "End":
          to = row.cells[row.cells.length - 1];
          break;
        default:
          return false;
      }
    }

    if (to && to !== cell) this.focus(to);
    return true;
  },
};

export default ArmatureTreegrid;
