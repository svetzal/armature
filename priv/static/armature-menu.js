/*
 * Armature menu hook: the keyboard model of the ARIA menu button pattern for
 * Armature.Components.Organisms.action_menu/1.
 *
 * Register it in your LiveSocket under the name the markup uses:
 *
 *   import ArmatureMenu from "../../deps/armature/priv/static/armature-menu.js";
 *   let liveSocket = new LiveSocket("/live", Socket, {
 *     hooks: { ArmatureMenu },
 *     params: { _csrf_token: csrfToken },
 *   });
 *
 * The menu is a native popover that its trigger opens through
 * popovertarget, so without the hook a click opens and closes it, a click
 * outside or Escape closes it, focus returns to the trigger, and Tab reaches
 * the items. The hook adds the rest of the pattern:
 *
 * - Enter, Space or Down on the trigger opens the menu with focus on the
 *   first item; Up opens it on the last item.
 * - Down and Up move to the next and previous item and wrap; Home and End
 *   go to the first and last item.
 * - A printable character moves to the next item whose words start with it.
 * - Enter or Space activates the item, natively, and the menu closes. An
 *   item marked aria-disabled does nothing and leaves the menu open.
 * - Escape closes the menu and returns focus to the trigger.
 * - Tab and Shift+Tab close the menu and move on from the trigger.
 *
 * The trigger's aria-expanded follows the popover. The menu sits below the
 * trigger, or above it when there is no room below, aligned to the trigger's
 * start edge, or its end edge when there is no room. The hook sets that
 * position through the CSSOM, which a strict content security policy allows.
 * It has no dependencies, no inline script and no eval.
 */

function trigger(hook) {
  return hook.el.querySelector("[aria-haspopup=menu]");
}

function menu(hook) {
  return hook.el.querySelector("[role=menu]");
}

function items(hook) {
  return Array.prototype.slice.call(menu(hook).querySelectorAll("[role=menuitem]"));
}

function open(hook) {
  return menu(hook).matches(":popover-open");
}

function disabled(item) {
  return item.getAttribute("aria-disabled") === "true";
}

function words(item) {
  return item.textContent.trim().toLowerCase();
}

function place(hook) {
  var list = menu(hook);
  var anchor = trigger(hook).getBoundingClientRect();
  var room = list.getBoundingClientRect();
  var below = window.innerHeight - anchor.bottom >= room.height || anchor.top < room.height;
  var start = window.innerWidth - anchor.left >= room.width || anchor.right < room.width;

  list.dataset.placement = below ? "below" : "above";
  list.style.top = below ? anchor.bottom + "px" : "auto";
  list.style.bottom = below ? "auto" : window.innerHeight - anchor.top + "px";
  list.style.left = start ? anchor.left + "px" : "auto";
  list.style.right = start ? "auto" : window.innerWidth - anchor.right + "px";
}

function follow(hook, on) {
  var method = on ? "addEventListener" : "removeEventListener";
  window[method]("resize", hook.reposition);
  window[method]("scroll", hook.reposition, true);
}

function focusItem(hook, which) {
  var all = items(hook);
  var target = which === "last" ? all[all.length - 1] : all[0];
  if (target) target.focus();
}

// The popover shows at once, so the item takes focus before the next key.
function show(hook, which) {
  if (!open(hook)) {
    menu(hook).showPopover();
    place(hook);
  }
  focusItem(hook, which);
}

function close(hook) {
  if (open(hook)) menu(hook).hidePopover();
}

function onTriggerKeydown(hook, event) {
  if (event.altKey || event.ctrlKey || event.metaKey || event.shiftKey) return;

  if (event.key === "ArrowDown" || event.key === "Enter" || event.key === " ") {
    event.preventDefault();
    show(hook, "first");
  } else if (event.key === "ArrowUp") {
    event.preventDefault();
    show(hook, "last");
  }
}

function onMenuKeydown(hook, event) {
  var all = items(hook);
  var index = all.indexOf(document.activeElement);

  if (event.key === "Tab") {
    // Closing returns focus to the trigger; the Tab then moves on from it.
    close(hook);
    return;
  }

  if (event.altKey || event.ctrlKey || event.metaKey || index === -1) return;

  var target;

  if (event.key === "ArrowDown") {
    target = all[(index + 1) % all.length];
  } else if (event.key === "ArrowUp") {
    target = all[(index - 1 + all.length) % all.length];
  } else if (event.key === "Home") {
    target = all[0];
  } else if (event.key === "End") {
    target = all[all.length - 1];
  } else if (event.key.length === 1 && event.key !== " ") {
    var key = event.key.toLowerCase();
    for (var step = 1; step <= all.length && !target; step++) {
      var candidate = all[(index + step) % all.length];
      if (words(candidate).indexOf(key) === 0) target = candidate;
    }
    if (!target) return;
  } else {
    return;
  }

  event.preventDefault();
  target.focus();
}

var ArmatureMenu = {
  mounted: function () {
    var hook = this;
    var list = menu(hook);

    trigger(hook).addEventListener("keydown", function (event) {
      onTriggerKeydown(hook, event);
    });

    list.addEventListener("keydown", function (event) {
      onMenuKeydown(hook, event);
    });

    // An enabled item closes the menu, which returns focus to the trigger
    // before the item's own action runs. A disabled item has no action and
    // leaves the menu open.
    list.addEventListener("click", function (event) {
      var item = event.target.closest("[role=menuitem]");
      if (item && !disabled(item)) close(hook);
    });

    // While open, the menu follows its trigger when the page scrolls or
    // resizes.
    hook.reposition = function () {
      if (hook.el.isConnected && open(hook)) {
        place(hook);
      } else {
        follow(hook, false);
      }
    };

    // Before a pointer shows the menu, place it below the trigger so it
    // never appears elsewhere first; the toggle event places it again once
    // the menu has a size.
    list.addEventListener("beforetoggle", function (event) {
      if (event.newState === "open") place(hook);
    });

    list.addEventListener("toggle", function (event) {
      var expanded = event.newState === "open";
      trigger(hook).setAttribute("aria-expanded", String(expanded));
      follow(hook, expanded);
      // A pointer opens the menu through popovertarget, not show().
      if (expanded && !list.contains(document.activeElement)) {
        place(hook);
        focusItem(hook, "first");
      }
    });
  },
};

export default ArmatureMenu;
