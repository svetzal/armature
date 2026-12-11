# Run with OPEN=0 PORT=4021 elixir examples/preview.exs for a headless preview.
Mix.install([
  {:phoenix_playground, "~> 0.1.9"},
  {:armature, path: Path.expand("..", __DIR__)}
])

defmodule PreviewLayout do
  use Phoenix.Component
  # Keep the one-file preview self-contained: the playground re-evaluates this
  # script on requests, so simultaneous font requests can race module compilation.
  @font_stylesheet Enum.reduce(
                     [400, 600],
                     File.read!(Path.expand("../priv/static/armature-fonts.css", __DIR__)),
                     fn weight, css ->
                       font =
                         File.read!(
                           Path.expand("../priv/static/fonts/barlow-#{weight}.woff2", __DIR__)
                         )

                       String.replace(
                         css,
                         "fonts/barlow-#{weight}.woff2",
                         "data:font/woff2;base64," <> Base.encode64(font)
                       )
                     end
                   )
  @stylesheet @font_stylesheet <> File.read!(Path.expand("../priv/static/armature.css", __DIR__))

  # The playground's layout builds its LiveSocket from window.hooks, so every
  # hook shipped in priv/static joins that object before the socket's views
  # mount. A hook is a file whose module ends in `export default ArmatureX;`.
  # A shared module, such as armature-roving.js, exports names and has no
  # default export; hooks import it from beside them. Each shared module's
  # source goes once into the outer function, without its export keywords,
  # and every hook's import lines from "./armature-*.js" are dropped. That
  # holds while each import is one line with no `as`, and the top-level
  # names are unique across the shared modules. An application imports the
  # modules in app.js instead; see guides/components.md.
  @static_scripts Enum.sort(Path.wildcard(Path.expand("../priv/static/armature-*.js", __DIR__)))
  @local_import ~r/^import .* from "\.\/armature-[\w-]+\.js";\n/m

  @shared (for path <- @static_scripts,
               source = File.read!(path),
               source =~ ~r/^export /m,
               not (source =~ ~r/^export default /m),
               into: "" do
             source
             |> String.replace(@local_import, "")
             |> String.replace(~r/^export /m, "")
           end)

  @hooks (for path <- @static_scripts,
              source = File.read!(path),
              [_, hook] <- [Regex.run(~r/^export default (Armature\w+);$/m, source)],
              reduce: "(function () {\n" <> @shared do
            script ->
              source =
                source
                |> String.replace(@local_import, "")
                |> String.replace("export default #{hook};", "window.hooks.#{hook} = #{hook};")

              script <> "(function () {\n" <> source <> "\n})();\n"
          end) <> "})();\n"

  def root(assigns) do
    assigns = assign(assigns, stylesheet: @stylesheet, hooks: @hooks)

    content = ~H"""
    <style>
      <%= Phoenix.HTML.raw(@stylesheet) %>
    </style>
    <script>
      <%= Phoenix.HTML.raw(@hooks) %>
    </script>
    {@inner_content}
    """

    PhoenixPlayground.Layout.render("root.html", assign(assigns, :inner_content, content))
  end
end

defmodule PreviewRouter do
  use Phoenix.Router
  import Armature.Catalogue.Router

  pipeline :browser do
    plug(:accepts, ["html"])
    plug(:fetch_session)
    plug(:put_root_layout, html: {PreviewLayout, :root})
    plug(:protect_from_forgery)
    plug(:put_secure_browser_headers)
  end

  scope "/" do
    pipe_through(:browser)

    armature_catalogue("/",
      registry: Armature.UI.Registry,
      examples: Armature.Catalogue.BaselineExamples
    )
  end
end

PhoenixPlayground.start(
  plug: PreviewRouter,
  port: String.to_integer(System.get_env("PORT", "4020")),
  open_browser: System.get_env("OPEN", "1") == "1"
)
