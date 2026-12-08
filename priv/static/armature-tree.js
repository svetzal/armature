/*
 * Armature tree hook: the keys, clicks and roving focus of the APG Tree View
 * for Armature.Components.Organisms.tree_view/1, single-select or
 * multi-select.
 *
 * Register it in your LiveSocket under the name the markup uses:
 *
 *   import ArmatureTree from "../../deps/armature/priv/static/armature-tree.js";
 *   let liveSocket = new LiveSocket("/live", Socket, {
 *     hooks: { ArmatureTree },
 *     params: { _csrf_token: csrfToken },
 *   });
 *
 * The tree is one Tab stop: the first visible selected node, else the first
 * node. The server renders that stop; while focus is in the tree the hook
 * makes the focused node the stop, through every LiveView patch, and puts it
 * back when focus leaves.
 *
 * The application owns expansion and selection. The hook never changes
 * either itself: it sends the tree's data-expand-event with
 * {keys, expanded} and its data-select-event with {keys, selected}, and the
 * server renders the result. Focus never waits for the server: it moves
 * between the nodes already on the page.
 *
 * It imports armature-roving.js, which ships beside it. It has no other
 * dependencies, no inline script, no eval and sets no inline styles, so it
 * runs under a strict content security policy.
 */

import { setTabStop } from "./armature-roving.js";

var NODE = "[role=treeitem]";

// The visible nodes in order. Collapsed parents render no children, so every
// node on the page is visible.
function nodes(tree) {
  return Array.prototype.slice.call(tree.querySelectorAll(NODE));
}

function key(node) {
  return node.getAttribute("data-key");
}

function words(node) {
  return node.querySelector(".armature-tree-words");
}

function isParent(node) {
  return node.hasAttribute("aria-expanded");
}

function isExpanded(node) {
  return node.getAttribute("aria-expanded") === "true";
}

function isSelected(node) {
  return node.getAttribute("aria-selected") === "true";
}

// The node that holds node in its group, or null at the top level.
function parentOf(tree, node) {
  var parent = node.parentElement.closest(NODE);
  return parent && tree.contains(parent) ? parent : null;
}

function firstChild(node) {
  return node.querySelector(":scope > [role=group] > " + NODE);
}

// The nodes at node's level under the same parent, node among them.
function siblings(node) {
  return Array.prototype.slice.call(node.parentElement.children).filter(function (each) {
    return each.matches(NODE);
  });
}

// Tab lands on the first visible selected node, else the first node.
function tabTarget(tree) {
  var all = nodes(tree);
  return all.filter(isSelected)[0] || all[0];
}

function rove(tree, focused) {
  var all = nodes(tree);
  if (all.length === 0) return;
  setTabStop(all, all.indexOf(focused) !== -1 ? focused : tabTarget(tree));
}

function focus(tree, node) {
  rove(tree, node);
  node.focus();
  node.scrollIntoView({ block: "nearest" });
}

// A click left of the words, in a left-to-right page, or right of them in a
// right-to-left one, is on the chevron column.
function onChevron(node, event) {
  var box = words(node).getBoundingClientRect();
  var rtl = getComputedStyle(node).direction === "rtl";
  return rtl ? event.clientX > box.right : event.clientX < box.left;
}

function rowOf(tree, target) {
  var row = target.closest(".armature-tree-row");
  return row && tree.contains(row) ? row.parentElement : null;
}

// The next visible node after from whose words start with character, wrapping.
function typeAhead(tree, from, character) {
  var all = nodes(tree);
  var start = all.indexOf(from);
  var wanted = character.toLocaleLowerCase();

  for (var offset = 1; offset <= all.length; offset++) {
    var node = all[(start + offset) % all.length];
    if (words(node).textContent.trim().toLocaleLowerCase().indexOf(wanted) === 0) return node;
  }
  return null;
}

var ArmatureTree = {
  mounted: function () {
    var hook = this;
    var tree = this.el;
    // The node last selected or unselected, where Shift+Space starts.
    this.anchor = null;

    tree.addEventListener("keydown", function (event) {
      hook.keydown(event);
    });

    // A press on a parent's chevron leaves focus where it is.
    tree.addEventListener("mousedown", function (event) {
      var node = rowOf(tree, event.target);
      if (node && isParent(node) && onChevron(node, event)) event.preventDefault();
    });

    tree.addEventListener("click", function (event) {
      var node = rowOf(tree, event.target);
      if (!node) return;

      if (isParent(node) && onChevron(node, event)) {
        // Collapsing the parent that holds focus moves focus to it.
        var collapsing = isExpanded(node);
        if (collapsing && node !== document.activeElement && node.contains(document.activeElement)) {
          focus(tree, node);
        }
        hook.expand([node], !collapsing);
      } else {
        focus(tree, node);
        hook.choose(node);
      }
    });

    // Focus that arrives by pointer or script also moves the tab stop.
    tree.addEventListener("focusin", function (event) {
      if (event.target.matches(NODE)) rove(tree, event.target);
    });

    // Leaving the tree puts the tab stop back on the selected node.
    tree.addEventListener("focusout", function (event) {
      if (!tree.contains(event.relatedTarget)) rove(tree, null);
    });

    rove(tree, null);
  },

  updated: function () {
    var focused = document.activeElement;
    rove(this.el, this.el.contains(focused) ? focused : null);
  },

  expand: function (targets, expanded) {
    this.pushEvent(this.el.getAttribute("data-expand-event"), {
      keys: targets.map(key),
      expanded: String(expanded),
    });
  },

  select: function (targets, selected) {
    this.pushEvent(this.el.getAttribute("data-select-event"), {
      keys: targets.map(key),
      selected: String(selected),
    });
  },

  multiple: function () {
    return this.el.getAttribute("aria-multiselectable") === "true";
  },

  // Enter, Space or a click on the words: select the node, or in a
  // multi-select tree select or unselect it and keep the rest.
  choose: function (node) {
    this.anchor = node;
    this.select([node], this.multiple() ? !isSelected(node) : true);
  },

  keydown: function (event) {
    var tree = this.el;
    var node = event.target;
    if (!node.matches || !node.matches(NODE) || event.altKey) return;

    var all = nodes(tree);
    var index = all.indexOf(node);
    var command = event.ctrlKey || event.metaKey;
    var multiple = this.multiple();
    var handled = true;

    if (command) {
      if (multiple && !event.shiftKey && event.key.toLowerCase() === "a") {
        this.select(all, !all.every(isSelected));
      } else {
        handled = false;
      }
    } else if (event.shiftKey && (event.key === "ArrowDown" || event.key === "ArrowUp")) {
      var reached = all[index + (event.key === "ArrowDown" ? 1 : -1)];
      if (multiple && reached) {
        focus(tree, reached);
        this.choose(reached);
      }
    } else if (event.shiftKey && event.key === " ") {
      if (multiple) {
        var from = all.indexOf(this.anchor);
        if (from === -1) from = index;
        this.select(all.slice(Math.min(from, index), Math.max(from, index) + 1), true);
      }
    } else {
      handled = this.navigate(event, node, all, index);
    }

    if (handled) event.preventDefault();
  },

  // The keys without Ctrl, Meta or Alt that move focus, expand and collapse,
  // and select. Returns whether the key was the tree's.
  navigate: function (event, node, all, index) {
    var tree = this.el;
    var target = null;

    switch (event.key) {
      case "ArrowDown":
        target = all[index + 1];
        break;
      case "ArrowUp":
        target = all[index - 1];
        break;
      case "Home":
        target = all[0];
        break;
      case "End":
        target = all[all.length - 1];
        break;
      case "ArrowRight":
        if (isParent(node) && !isExpanded(node)) this.expand([node], true);
        else if (isExpanded(node)) target = firstChild(node);
        break;
      case "ArrowLeft":
        if (isExpanded(node)) this.expand([node], false);
        else target = parentOf(tree, node);
        break;
      case "Enter":
      case " ":
        if (event.shiftKey) return false;
        this.choose(node);
        break;
      case "*":
        var collapsed = siblings(node).filter(function (each) {
          return isParent(each) && !isExpanded(each);
        });
        if (collapsed.length > 0) this.expand(collapsed, true);
        break;
      default:
        if (event.key.length !== 1 || event.key.trim() === "") return false;
        target = typeAhead(tree, node, event.key);
    }

    if (target && target !== node) focus(tree, target);
    return true;
  },
};

export default ArmatureTree;
