defmodule Armature.Integration.IconWarningTest do
  # Compiles a caller to see the compiler's own warning, and captures the
  # shared stderr, so it runs apart from the async tests.
  use ExUnit.Case, async: false

  test "a literal unknown icon name warns at compile time" do
    source = """
    defmodule Example.UI.UnknownIcon do
      use Phoenix.Component

      def example(assigns), do: ~H|<Armature.Components.Atoms.icon name="missing" />|
    end
    """

    warnings = ExUnit.CaptureIO.capture_io(:stderr, fn -> Code.compile_string(source) end)

    assert warnings =~
             ~s(attribute "name" in component Armature.Components.Atoms.icon/1 must be one of)

    assert warnings =~ ~s(got: "missing")
  end
end
