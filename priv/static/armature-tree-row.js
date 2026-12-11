/*
 * Armature tree rows: what a tree item and a treegrid row have in common.
 * armature-tree.js and armature-treegrid.js import it from beside them, so
 * it ships with them in priv/static. It is not a hook and has no default
 * export.
 *
 * It has no dependencies, no inline script, no eval and sets no inline
 * styles, so it runs under a strict content security policy.
 */

// A row with aria-expanded is a parent, open or closed.
export function isParent(row) {
  return row.hasAttribute("aria-expanded");
}

export function isExpanded(row) {
  return row.getAttribute("aria-expanded") === "true";
}

// The words that name the row, after its indent and chevron.
export function words(row) {
  return row.querySelector(".armature-tree-words");
}

// A click from the row's inline start to its words is on the chevron
// column: left of the words in a left-to-right page, right of them in a
// right-to-left one.
export function onChevron(row, event) {
  var box = words(row).getBoundingClientRect();
  var rtl = getComputedStyle(row).direction === "rtl";
  return rtl ? event.clientX > box.right : event.clientX < box.left;
}
