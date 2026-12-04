/*
 * Armature dialog hook: shows Armature.Components.Molecules.confirm_dialog/1
 * as a modal and keeps focus where the ARIA alert dialog pattern expects it.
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
 *   the rest of the page is inert. Focus goes to the first control, Cancel,
 *   the least destructive action.
 * - Tab and Shift+Tab wrap between the first and last control in the dialog.
 * - Escape closes the dialog natively; the hook then clicks Cancel, so the
 *   server hears the same event as a click.
 * - When it becomes "false", the hook closes the dialog and focus returns to
 *   the element that had it when the dialog opened, or, if that element is
 *   gone, to the element named by data-armature-return-focus.
 *
 * It has no dependencies, no inline script and no eval.
 */

var FOCUSABLE =
  "button:not([disabled]), [href], input:not([disabled]), select:not([disabled]), " +
  "textarea:not([disabled]), [tabindex]:not([tabindex='-1'])";

function wanted(hook) {
  return hook.el.dataset.armatureOpen === "true";
}

function cancelButton(hook) {
  return hook.el.querySelector("#" + CSS.escape(hook.el.id + "-cancel"));
}

// Closing a modal dialog returns focus natively to the element that had it
// when the dialog opened. When that element is gone, focus goes to the
// fallback instead of the page body.
function returnFocus(hook) {
  var opener = hook.opener;
  var fallback = document.getElementById(hook.el.dataset.armatureReturnFocus || "");
  hook.opener = null;

  if (!(opener && opener.isConnected) && fallback) fallback.focus();
}

function sync(hook) {
  var dialog = hook.el;

  if (wanted(hook) && !dialog.open) {
    hook.opener = document.activeElement;
    dialog.showModal();
  } else if (!wanted(hook) && dialog.open) {
    dialog.close();
    returnFocus(hook);
  }
}

function onKeydown(hook, event) {
  if (event.key !== "Tab") return;

  var controls = Array.prototype.slice.call(hook.el.querySelectorAll(FOCUSABLE));
  var first = controls[0];
  var last = controls[controls.length - 1];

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

    // A close the server did not ask for is Escape: tell the server through
    // Cancel's own binding.
    hook.el.addEventListener("close", function () {
      if (wanted(hook)) cancelButton(hook).click();
    });

    sync(hook);
  },

  updated: function () {
    sync(this);
  },
};

export default ArmatureDialog;
