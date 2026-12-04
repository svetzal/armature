/*
 * Armature tabs hook: the keyboard model of the APG tabs pattern, with manual
 * activation, for Armature.Components.Organisms.tabs/1.
 *
 * Register it in your LiveSocket under the name the markup uses:
 *
 *   import ArmatureTabs from "../../deps/armature/priv/static/armature-tabs.js";
 *   let liveSocket = new LiveSocket("/live", Socket, {
 *     hooks: { ArmatureTabs },
 *     params: { _csrf_token: csrfToken },
 *   });
 *
 * The server renders the selected tab as the tab list's only Tab stop, and a
 * click, Enter or Space on a tab selects it through the tab's own binding.
 * The hook adds the movement keys:
 *
 * - Left and Right (Up and Down when the tab list is vertical) move focus to
 *   the previous or next tab and wrap; Home and End go to the first and last.
 * - Moving focus does not select. The focused tab is the Tab stop while focus
 *   is in the tab list, so Tab moves on into the panel.
 * - When focus leaves the tab list, the selected tab is the Tab stop again,
 *   so focus returning to the tab list lands on it.
 *
 * A LiveView patch resets the Tab stop to the server's, so the hook applies it
 * again after every update.
 *
 * It has no dependencies, no inline script and no eval.
 */

var NEXT = { horizontal: "ArrowRight", vertical: "ArrowDown" };
var PREVIOUS = { horizontal: "ArrowLeft", vertical: "ArrowUp" };

function tablist(hook) {
  return hook.el.querySelector(":scope > [role=tablist]");
}

function tabs(hook) {
  return Array.prototype.slice.call(tablist(hook).querySelectorAll(":scope > [role=tab]"));
}

function selected(hook) {
  return tablist(hook).querySelector(':scope > [role=tab][aria-selected="true"]');
}

function rove(hook, stop) {
  tabs(hook).forEach(function (tab) {
    tab.setAttribute("tabindex", tab === stop ? "0" : "-1");
  });
}

function onKeydown(hook, event) {
  if (event.altKey || event.ctrlKey || event.metaKey) return;

  var all = tabs(hook);
  var index = all.indexOf(event.target);
  if (index === -1) return;

  var axis = tablist(hook).getAttribute("aria-orientation") === "vertical" ? "vertical" : "horizontal";
  var target;

  if (event.key === NEXT[axis]) {
    target = all[(index + 1) % all.length];
  } else if (event.key === PREVIOUS[axis]) {
    target = all[(index - 1 + all.length) % all.length];
  } else if (event.key === "Home") {
    target = all[0];
  } else if (event.key === "End") {
    target = all[all.length - 1];
  } else {
    return;
  }

  event.preventDefault();
  rove(hook, target);
  target.focus();
}

var ArmatureTabs = {
  mounted: function () {
    var hook = this;
    var list = tablist(hook);

    list.addEventListener("keydown", function (event) {
      onKeydown(hook, event);
    });

    list.addEventListener("focusout", function (event) {
      if (!list.contains(event.relatedTarget)) rove(hook, selected(hook));
    });
  },

  updated: function () {
    var focused = tabs(this).indexOf(document.activeElement) !== -1;
    rove(this, focused ? document.activeElement : selected(this));
  },
};

export default ArmatureTabs;
