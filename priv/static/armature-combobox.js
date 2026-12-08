/*
 * Armature combobox hook: the APG Combobox with a listbox popup and list
 * autocomplete with manual selection, for
 * Armature.Components.Organisms.combobox/1. Register it in your LiveSocket:
 *
 *   import ArmatureCombobox from "../../deps/armature/priv/static/armature-combobox.js";
 *   let liveSocket = new LiveSocket("/live", Socket, {
 *     hooks: { ArmatureCombobox },
 *     params: { _csrf_token: csrfToken },
 *   });
 *
 * The application filters. As the words change, the hook sends the
 * element's data-search-event with { id, query }, and the application
 * renders the options for those words. Focus stays in the input; the option
 * in visual focus is its aria-activedescendant and is aria-selected.
 *
 * - Down and Up open the popup on the first or last option, then move
 *   through the options and wrap. Alt+Down opens it with no option in visual
 *   focus; Alt+Up closes it.
 * - Enter chooses the option in visual focus: the input shows its words,
 *   the hidden input takes its value and sends its input and change events,
 *   and the popup closes. With no option in visual focus, Enter closes the
 *   popup. Enter on a closed popup is left to the form.
 * - Escape closes the popup; on a closed popup it empties the input and
 *   clears the choice.
 * - Home, End, Left, Right and typing move visual focus back to the input.
 * - Leaving the field closes the popup. An empty input clears the choice;
 *   other words give way to the chosen option's words, or to none.
 * - A click in the input opens the popup; a click on an option chooses it.
 *
 * A polite status announces data-results each time the popup shows new
 * options. A redraw keeps the popup, its place and the visual focus. The
 * hook sets the position through the CSSOM, which a strict content security
 * policy allows. It has no dependencies, no inline script and no eval.
 */

function part(hook, suffix) {
  return hook.el.querySelector("#" + CSS.escape(hook.input.id + suffix));
}

function options(hook) {
  return Array.prototype.slice.call(hook.listbox.querySelectorAll("[role=option]"));
}

function signature(hook) {
  return options(hook)
    .map(function (option) {
      return option.dataset.value;
    })
    .join("\u0000");
}

function isOpen(hook) {
  return hook.popup.matches(":popover-open");
}

function place(hook) {
  var anchor = hook.input.getBoundingClientRect();
  var rtl = getComputedStyle(hook.el).direction === "rtl";

  hook.popup.style.top = anchor.bottom + "px";
  hook.popup.style.left = rtl ? "auto" : anchor.left + "px";
  hook.popup.style.right = rtl ? window.innerWidth - anchor.right + "px" : "auto";
  hook.popup.style.minWidth = anchor.width + "px";
}

function follow(hook, on) {
  var method = on ? "addEventListener" : "removeEventListener";
  window[method]("resize", hook.reposition);
  window[method]("scroll", hook.reposition, true);
}

function announce(hook) {
  hook.status.textContent = hook.el.dataset.results || "";
}

function setActive(hook, index) {
  var all = options(hook);
  hook.active = index >= 0 && index < all.length ? index : -1;

  all.forEach(function (option, at) {
    option.setAttribute("aria-selected", at === hook.active ? "true" : "false");
  });

  if (hook.active >= 0) {
    hook.input.setAttribute("aria-activedescendant", all[hook.active].id);
    all[hook.active].scrollIntoView({ block: "nearest" });
  } else {
    hook.input.removeAttribute("aria-activedescendant");
  }
}

function open(hook) {
  if (isOpen(hook)) return;

  place(hook);
  hook.popup.showPopover();
  hook.input.setAttribute("aria-expanded", "true");
  follow(hook, true);
  announce(hook);
}

function close(hook) {
  setActive(hook, -1);
  if (!isOpen(hook)) return;

  hook.popup.hidePopover();
  hook.input.setAttribute("aria-expanded", "false");
  follow(hook, false);
}

function search(hook) {
  hook.pushEvent(hook.el.dataset.searchEvent, { id: hook.input.id, query: hook.input.value });
}

function syncClear(hook) {
  hook.clear.hidden = hook.input.value === "" && hook.value.value === "";
}

function setWords(hook, words) {
  if (hook.input.value === words) return;

  hook.input.value = words;
  search(hook);
}

function setChoice(hook, value, label) {
  hook.el.dataset.selectedLabel = label;
  if (hook.value.value === value) return;

  hook.value.value = value;
  hook.value.dispatchEvent(new Event("input", { bubbles: true }));
  hook.value.dispatchEvent(new Event("change", { bubbles: true }));
}

function choose(hook, option) {
  setChoice(hook, option.dataset.value, option.dataset.label);
  setWords(hook, option.dataset.label);
  close(hook);
  syncClear(hook);
}

function clearChoice(hook) {
  setChoice(hook, "", "");
  setWords(hook, "");
  close(hook);
  syncClear(hook);
}

function leave(hook) {
  close(hook);

  if (hook.input.value === "") {
    clearChoice(hook);
  } else {
    setWords(hook, hook.value.value === "" ? "" : hook.el.dataset.selectedLabel || "");
    syncClear(hook);
  }
}

function step(hook, by) {
  var count = options(hook).length;
  if (count === 0) return setActive(hook, -1);
  if (hook.active < 0) return setActive(hook, by > 0 ? 0 : count - 1);

  setActive(hook, (hook.active + by + count) % count);
}

function keydown(hook, event) {
  switch (event.key) {
    case "ArrowDown":
      event.preventDefault();
      if (event.altKey) return open(hook);
      if (!isOpen(hook)) {
        open(hook);
        return setActive(hook, options(hook).length > 0 ? 0 : -1);
      }
      return step(hook, 1);
    case "ArrowUp":
      event.preventDefault();
      if (event.altKey) return close(hook);
      if (!isOpen(hook)) {
        open(hook);
        return setActive(hook, options(hook).length - 1);
      }
      return step(hook, -1);
    case "Enter":
      if (!isOpen(hook)) return;
      event.preventDefault();
      if (hook.active >= 0) return choose(hook, options(hook)[hook.active]);
      return close(hook);
    case "Escape":
      if (isOpen(hook)) {
        event.preventDefault();
        event.stopPropagation();
        return close(hook);
      }
      if (hook.input.value !== "" || hook.value.value !== "") {
        event.preventDefault();
        event.stopPropagation();
        clearChoice(hook);
      }
      return;
    case "Home":
    case "End":
    case "ArrowLeft":
    case "ArrowRight":
      return setActive(hook, -1);
    case "Tab":
      return close(hook);
  }
}

var ArmatureCombobox = {
  mounted: function () {
    var hook = this;

    hook.input = hook.el.querySelector("[role=combobox]");
    hook.value = part(hook, "-value");
    hook.clear = part(hook, "-clear");
    hook.popup = part(hook, "-popup");
    hook.listbox = part(hook, "-listbox");
    hook.status = part(hook, "-status");
    hook.active = -1;
    hook.shown = signature(hook);

    hook.reposition = function () {
      if (hook.el.isConnected && isOpen(hook)) {
        place(hook);
      } else {
        follow(hook, false);
      }
    };

    hook.input.addEventListener("keydown", function (event) {
      keydown(hook, event);
    });

    hook.input.addEventListener("input", function () {
      setActive(hook, -1);
      open(hook);
      search(hook);
      syncClear(hook);
    });

    hook.input.addEventListener("click", function () {
      open(hook);
    });

    // A press on an option or the clear button keeps focus in the input,
    // so leaving the field does not run before the click.
    [hook.listbox, hook.clear].forEach(function (target) {
      target.addEventListener("mousedown", function (event) {
        event.preventDefault();
      });
    });

    hook.listbox.addEventListener("click", function (event) {
      var option = event.target.closest("[role=option]");
      if (option) choose(hook, option);
    });

    hook.clear.addEventListener("click", function () {
      clearChoice(hook);
      hook.input.focus();
    });

    hook.el.addEventListener("focusout", function (event) {
      if (!hook.el.contains(event.relatedTarget)) leave(hook);
    });

    syncClear(hook);
  },

  updated: function () {
    var shown = signature(this);

    if (shown !== this.shown) {
      this.shown = shown;
      setActive(this, -1);
      if (isOpen(this)) announce(this);
    } else {
      setActive(this, this.active);
    }

    syncClear(this);
  },

  destroyed: function () {
    follow(this, false);
  },
};

export default ArmatureCombobox;
