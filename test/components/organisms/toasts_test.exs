defmodule Armature.Components.Organisms.ToastsTest do
  use Armature.ComponentsCase, async: true
  alias Armature.Components.Organisms

  describe "toast_group" do
    setup do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.toast_group
            id="toasts"
            flash={%{"info" => "Saved.", "error" => "Could not publish.", "notice" => "Hidden."}}
          />
          <Organisms.toast_group id="quiet" flash={%{}} clear_event="clear" />
          """
        end)

      %{doc: doc}
    end

    test "puts an error in the assertive region", %{doc: doc} do
      assert text(doc, "#toasts-alerts[role=alert] #toasts-error .armature-notice-body > div") ==
               "Could not publish."
    end

    test "puts an info toast in the polite region", %{doc: doc} do
      assert text(doc, "#toasts-statuses[role=status] #toasts-info .armature-notice") ==
               "Saved."
    end

    test "keeps both regions when there is nothing to show", %{doc: doc} do
      assert present?(doc, "#quiet-alerts[role=alert]")
      assert present?(doc, "#quiet-statuses[role=status]")
      refute present?(doc, "#quiet [data-armature-toast]")
    end

    test "ignores a flash key that is not a toast kind", %{doc: doc} do
      assert doc |> LazyHTML.query("#toasts [data-armature-toast]") |> Enum.count() == 2
    end

    test "gives an error the error tone", %{doc: doc} do
      assert present?(doc, "#toasts-error .armature-notice.armature-tone-error")
    end

    test "gives an info toast the neutral tone", %{doc: doc} do
      assert present?(doc, "#toasts-info .armature-notice.armature-tone-neutral")
    end

    test "orders the polite region from warning through success to info" do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.toast_group
            id="all"
            flash={%{"info" => "I", "success" => "S", "warning" => "W"}}
          />
          """
        end)

      kinds =
        doc
        |> LazyHTML.query("#all-statuses [data-armature-toast]")
        |> LazyHTML.attribute("data-armature-toast")

      assert kinds == ~w(warning success info)
    end

    test "marks only the error toast as staying until dismissed", %{doc: doc} do
      assert present?(doc, "#toasts-error[data-armature-sticky]")
      refute present?(doc, "#toasts-info[data-armature-sticky]")
    end

    test "names a dismiss button Dismiss", %{doc: doc} do
      assert text(doc, "#toasts-info-dismiss .armature-sr-only") == "Dismiss"
    end

    test "a dismiss button clears its flash key", %{doc: doc} do
      assert [["push", %{"event" => "lv:clear-flash", "value" => %{"key" => "info"}}], _hide] =
               doc |> attribute("#toasts-info-dismiss", "phx-click") |> JSON.decode!()
    end

    test "a dismiss button hides its toast", %{doc: doc} do
      assert [_push, ["hide", %{"to" => "#toasts-info"}]] =
               doc |> attribute("#toasts-info-dismiss", "phx-click") |> JSON.decode!()
    end

    test "sends the caller's clear event when given one" do
      doc =
        document(fn assigns ->
          ~H"""
          <Organisms.toast_group id="custom" flash={%{"info" => "Saved."}} clear_event="clear" />
          """
        end)

      assert attribute(doc, "#custom-info-dismiss", "phx-click") =~ ~s("event":"clear")
      assert present?(doc, "#custom[data-armature-clear-event=clear]")
    end

    test "hides the connection toast until the connection is lost", %{doc: doc} do
      assert present?(doc, "#toasts-alerts #toasts-connection[hidden]")
      assert text(doc, "#toasts-connection .armature-notice-title") == "Connection lost"
      assert text(doc, "#toasts-connection .armature-notice-body > div") == "Reconnecting…"
      refute present?(doc, "#toasts-connection button")
    end

    test "carries the auto-dismiss time to its hook", %{doc: doc} do
      assert present?(doc, "#toasts[phx-hook=ArmatureToasts][data-armature-timeout='8000']")
    end
  end
end
