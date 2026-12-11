/*
 * Armature popover placement, shared by the hooks whose popovers sit by an
 * anchor: armature-menu.js, armature-combobox.js and armature-date-picker.js
 * import it from beside them, so it ships with them in priv/static. It is
 * not a hook and has no default export.
 *
 * A placed popover is position: fixed in the top layer. These functions set
 * its edges from the anchor through the CSSOM, which a strict content
 * security policy allows, and keep it by the anchor while the page scrolls
 * or resizes.
 */

// Sets the panel's edges from the anchor: below it, aligned to its start
// edge in the writing direction. With `flip`, the panel goes above the anchor
// when there is no room below, and aligns to its end edge when there is no
// room past its start edge; data-placement says "below" or "above". With
// `matchWidth`, the panel is at least as wide as the anchor.
export function placeAt(panel, anchor, options) {
  var flip = Boolean(options && options.flip);
  var box = anchor.getBoundingClientRect();
  var rtl = getComputedStyle(anchor).direction === "rtl";
  var below = true;
  var atStart = true;

  if (flip) {
    var room = panel.getBoundingClientRect();
    var before = rtl ? box.right : window.innerWidth - box.left;
    var after = rtl ? window.innerWidth - box.left : box.right;

    below = window.innerHeight - box.bottom >= room.height || box.top < room.height;
    atStart = before >= room.width || after < room.width;
    panel.dataset.placement = below ? "below" : "above";
  }

  // The panel's left edge meets the anchor's left edge at the start of a
  // left-to-right line and at the end of a right-to-left one.
  var leftAligned = atStart !== rtl;

  panel.style.top = below ? box.bottom + "px" : "auto";
  panel.style.bottom = below ? "auto" : window.innerHeight - box.top + "px";
  panel.style.left = leftAligned ? box.left + "px" : "auto";
  panel.style.right = leftAligned ? "auto" : window.innerWidth - box.right + "px";
  if (options && options.matchWidth) panel.style.minWidth = box.width + "px";
}

// A listener for the page's scroll and resize that places the hook's popover
// again with `place` while `isOpen` holds, and stops following once the hook
// has left the page or the popover has closed. Keep it as hook.reposition.
export function repositioner(hook, isOpen, place) {
  return function () {
    if (hook.el.isConnected && isOpen(hook)) {
      place(hook);
    } else {
      follow(hook, false);
    }
  };
}

// Starts or stops hook.reposition following the page's scroll and resize.
export function follow(hook, on) {
  var method = on ? "addEventListener" : "removeEventListener";
  window[method]("resize", hook.reposition);
  window[method]("scroll", hook.reposition, true);
}
