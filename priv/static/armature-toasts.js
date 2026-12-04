/*
 * Armature toasts hook: timing and focus for
 * Armature.Components.Organisms.toast_group/1.
 *
 * Register it in your LiveSocket under the name the markup uses:
 *
 *   import ArmatureToasts from "../../deps/armature/priv/static/armature-toasts.js";
 *   let liveSocket = new LiveSocket("/live", Socket, {
 *     hooks: { ArmatureToasts },
 *     params: { _csrf_token: csrfToken },
 *   });
 *
 * Without the hook every toast stays until a person dismisses it. The hook:
 *
 * - dismisses each toast but an error after data-armature-timeout
 *   milliseconds, through the toast's own dismiss button, so the server hears
 *   the same event as a click;
 * - pauses that timer while the pointer is over the toast or focus is in it,
 *   and resumes it with the time left;
 * - restarts the timer when a toast's message changes;
 * - returns focus, when a person dismisses a toast from its button, to the
 *   element that had focus before focus entered the stack.
 *
 * A toast never takes focus. The hook has no dependencies, no inline script
 * and no eval.
 */

function toasts(hook) {
  return Array.prototype.slice.call(hook.el.querySelectorAll("[data-armature-toast]"));
}

function dismissButton(toast) {
  return toast.querySelector("#" + CSS.escape(toast.id + "-dismiss"));
}

function timeout(hook) {
  return parseInt(hook.el.dataset.armatureTimeout, 10);
}

function stop(toast) {
  var timer = toast.armatureTimer;
  if (timer.handle) {
    clearTimeout(timer.handle);
    timer.handle = null;
    timer.remaining -= Date.now() - timer.started;
  }
}

function run(toast) {
  var timer = toast.armatureTimer;
  if (timer.handle || timer.held.size > 0) return;
  timer.started = Date.now();
  timer.handle = setTimeout(function () {
    timer.handle = null;
    dismissButton(toast).click();
  }, Math.max(timer.remaining, 0));
}

function hold(toast, reason, on) {
  var timer = toast.armatureTimer;
  if (on) {
    timer.held.add(reason);
    stop(toast);
  } else {
    timer.held.delete(reason);
    run(toast);
  }
}

function watch(toast) {
  toast.armatureTimer = { held: new Set(), handle: null, remaining: 0, started: 0, message: null };
  toast.addEventListener("mouseenter", function () { hold(toast, "pointer", true); });
  toast.addEventListener("mouseleave", function () { hold(toast, "pointer", false); });
  toast.addEventListener("focusin", function () { hold(toast, "focus", true); });
  toast.addEventListener("focusout", function (event) {
    if (!toast.contains(event.relatedTarget)) hold(toast, "focus", false);
  });
}

// Each toast but an error gets a timer, restarted when its message changes.
function schedule(hook) {
  toasts(hook).forEach(function (toast) {
    if (toast.dataset.armatureSticky !== undefined) return;
    if (!toast.armatureTimer) watch(toast);

    var timer = toast.armatureTimer;
    var message = toast.textContent;
    if (timer.message === message) return;

    timer.message = message;
    stop(toast);
    timer.remaining = timeout(hook);
    run(toast);
  });
}

var ArmatureToasts = {
  mounted: function () {
    var hook = this;
    hook.previousFocus = null;

    hook.onFocusIn = function (event) {
      if (!hook.el.contains(event.target)) hook.previousFocus = event.target;
    };
    document.addEventListener("focusin", hook.onFocusIn);

    // A person dismissing a toast from its button keeps their place in the page.
    hook.el.addEventListener("click", function (event) {
      var button = event.target.closest("[data-armature-icon-button]");
      var previous = hook.previousFocus;
      if (button && button.contains(document.activeElement) && previous && previous.isConnected) {
        previous.focus();
      }
    });

    schedule(hook);
  },

  updated: function () {
    schedule(this);
  },

  destroyed: function () {
    document.removeEventListener("focusin", this.onFocusIn);
    toasts(this).forEach(function (toast) {
      if (toast.armatureTimer) stop(toast);
    });
  },
};

export default ArmatureToasts;
