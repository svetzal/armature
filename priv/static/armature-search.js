/*
 * Armature search hook: returns focus to the search field after a person
 * clears the search, for Armature.Components.Molecules.table_toolbar/1.
 *
 * Register it in your LiveSocket under the name the markup uses:
 *
 *   import ArmatureSearch from "../../deps/armature/priv/static/armature-search.js";
 *   let liveSocket = new LiveSocket("/live", Socket, {
 *     hooks: { ArmatureSearch },
 *     params: { _csrf_token: csrfToken },
 *   });
 *
 * A clear action is a button whose data-clears names the search field's id:
 * the toolbar's clear button, or the clear action of an empty state. A press
 * on one, by pointer or keyboard, sends the search event with an empty query.
 * When the render that empties the field arrives, the hook moves focus to the
 * field, so clearing never leaves focus on the page body. It waits for that
 * render because LiveView keeps the typed value of a focused field.
 *
 * A query emptied any other way, such as by the server, leaves focus where
 * it is.
 *
 * It has no dependencies, no inline script, no eval and sets no inline
 * styles, so it runs under a strict content security policy.
 */

function field(hook) {
  return hook.el.querySelector("input[type=search]");
}

var ArmatureSearch = {
  mounted: function () {
    var hook = this;
    this.clearing = false;

    // A clear action can sit outside the toolbar, in an empty state.
    this.onClick = function (event) {
      var search = field(hook);
      var action = event.target.closest ? event.target.closest("[data-clears]") : null;
      if (search && action && action.getAttribute("data-clears") === search.id) {
        hook.clearing = true;
      }
    };
    document.addEventListener("click", this.onClick);
  },

  updated: function () {
    var search = field(this);
    if (this.clearing && search && search.value === "") {
      this.clearing = false;
      search.focus();
    }
  },

  destroyed: function () {
    document.removeEventListener("click", this.onClick);
  },
};

export default ArmatureSearch;
