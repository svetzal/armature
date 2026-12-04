/*
 * Armature dialog hook: shows Armature's dialogs and keeps focus where the
 * ARIA dialog patterns expect it. It serves
 * Armature.Components.Molecules.confirm_dialog/1,
 * Armature.Components.Organisms.dialog/1 and
 * Armature.Components.Organisms.sheet/1.
 *
 * Register it in your LiveSocket under the name the markup uses:
 *
 *   import ArmatureDialog from "../../deps/armature/priv/static/armature-dialog.js";
 *   let liveSocket = new LiveSocket("/live", Socket, {
 *     hooks: { ArmatureDialog },
 *     params: { _csrf_token: csrfToken },
 *   });
 *
 * The server owns whether the dialog is open and says so in
 * data-armature-open. The hook follows it:
 *
 * - When it becomes "true", the hook shows the native dialog as a modal, so
 *   the rest of the page is inert, and focuses the element named by
 *   data-armature-initial-focus, else the first focusable element outside the
 *   title bar, else the dismiss control (Cancel or Close).
 * - Tab and Shift+Tab wrap between the first and last control in the dialog.
 * - Escape clicks the dismiss control, so the server hears the same event
 *   as a click, and the dialog closes when the server says so.
 * - When it becomes "false", the hook closes the dialog and focus returns to
 *   the element that had it when the dialog opened, or, if that element is
 *   gone, to the element named by data-armature-return-focus.
 *
 * A non-modal sheet (data-armature-modal="false") opens with show(): focus
 * stays where it is, the page stays usable, Tab does not wrap, Escape works
 * while focus is in the sheet, and closing returns focus only if it was in
 * the sheet.
 *
 * It has no dependencies, no inline script and no eval.
 */

var FOCUSABLE =
  "button:not([disabled]), [href], input:not([disabled]):not([type=hidden]), select:not([disabled]), " +
  "textarea:not([disabled]), [tabindex]:not([tabindex='-1'])";

function wanted(hook) {
  return hook.el.dataset.armatureOpen === "true";
}

function dismissControl(hook) {
  return hook.el.querySelector("[data-armature-dismiss]");
}

function controls(hook) {
  return Array.prototype.slice.call(hook.el.querySelectorAll(FOCUSABLE));
}

function initialTarget(hook) {
  var named = document.getElementById(hook.el.dataset.armatureInitialFocus || "");
  if (named && hook.el.contains(named)) return named;

  var first = controls(hook).filter(function (control) {
    return !control.closest(".armature-dialog-header");
  })[0];
  return first || dismissControl(hook);
}

function modal(hook) {
  return hook.el.dataset.armatureModal !== "false";
}

// Closing a dialog that holds focus returns it natively to the element that
// had it when the dialog opened. When that element is gone, focus goes to the
// fallback instead of the page body. A non-modal sheet that does not hold
// focus leaves it where it is.
function returnFocus(hook, focusWasInside) {
  var opener = hook.opener;
  var fallback = document.getElementById(hook.el.dataset.armatureReturnFocus || "");
  hook.opener = null;

  if (!modal(hook) && !focusWasInside) return;
  if (!(opener && opener.isConnected) && fallback) fallback.focus();
}

function sync(hook) {
  var dialog = hook.el;

  if (wanted(hook) && !dialog.open) {
    hook.opener = document.activeElement;
    if (modal(hook)) {
      dialog.showModal();
      initialTarget(hook).focus();
    } else {
      // show() moves focus into the dialog; a non-modal sheet leaves it where
      // the person is working.
      dialog.show();
      if (hook.opener && hook.opener !== document.body) hook.opener.focus();
    }
  } else if (!wanted(hook) && dialog.open) {
    var focusWasInside = dialog.contains(document.activeElement);
    dialog.close();
    returnFocus(hook, focusWasInside);
  }
}

function onKeydown(hook, event) {
  // Escape asks the server through the dismiss control's own binding, and
  // the dialog closes when the server says so. Handling the key at once,
  // rather than after the native close, keeps a quick reopen in order.
  if (event.key === "Escape") {
    event.preventDefault();
    dismissControl(hook).click();
    return;
  }

  if (event.key !== "Tab" || !modal(hook)) return;

  var all = controls(hook);
  var first = all[0];
  var last = all[all.length - 1];

  if (event.shiftKey && document.activeElement === first) {
    event.preventDefault();
    last.focus();
  } else if (!event.shiftKey && document.activeElement === last) {
    event.preventDefault();
    first.focus();
  }
}

var ArmatureDialog = {
  mounted: function () {
    var hook = this;

    hook.el.addEventListener("keydown", function (event) {
      onKeydown(hook, event);
    });

    // LiveView patches an element it has locked for a pending event, such as
    // the dismiss control, without calling updated(), so the hook watches the
    // attribute itself.
    hook.observer = new MutationObserver(function () {
      sync(hook);
    });
    hook.observer.observe(hook.el, { attributes: true, attributeFilter: ["data-armature-open"] });

    sync(hook);
  },

  destroyed: function () {
    this.observer.disconnect();
  },
};

export default ArmatureDialog;
