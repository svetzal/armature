/*
 * Armature date and time hook: mutes a date or time input while every part
 * is empty, for Armature.Components.Atoms.input/1 with type "date" or
 * "time". Register it in your LiveSocket under the name the markup uses:
 *
 *   import ArmatureDateTime from "../../deps/armature/priv/static/armature-date-time.js";
 *   let liveSocket = new LiveSocket("/live", Socket, {
 *     hooks: { ArmatureDateTime },
 *     params: { _csrf_token: csrfToken },
 *   });
 *
 * The browser draws the parts in shadow markup that a page cannot style one
 * by one, so the hook marks the whole input. It sets data-empty while the
 * value is empty and the browser holds no partial entry, and removes it
 * once any part has a value. The stylesheet draws a data-empty input in
 * muted words, like a placeholder. Typing into a part changes no value
 * until the input is complete, so the hook also checks after each key.
 *
 * It has no dependencies, no inline script and no eval, and sets no inline
 * styles.
 */

function sync(input) {
  if (input.value === "" && !input.validity.badInput) {
    input.setAttribute("data-empty", "");
  } else {
    input.removeAttribute("data-empty");
  }
}

var ArmatureDateTime = {
  mounted: function () {
    var input = this.el;
    var check = function () {
      sync(input);
    };

    ["input", "change", "keyup"].forEach(function (name) {
      input.addEventListener(name, check);
    });
    sync(input);
  },

  // A redraw removes the attribute the server does not render.
  updated: function () {
    sync(this.el);
  },
};

export default ArmatureDateTime;
