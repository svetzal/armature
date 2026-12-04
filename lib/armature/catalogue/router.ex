defmodule Armature.Catalogue.Router do
  @moduledoc """
  Mounts the development catalogue inside the consumer's browser scope.

  Import this module and call `armature_catalogue/2` inside a scope guarded by
  your application's `:dev_routes` compile-time flag. The routes inherit the
  scope's pipeline and root layout; load Armature's stylesheet in that layout.
  The catalogue's own styles ship with the page.
  """

  @doc """
  Mounts a catalogue for the required `:registry` and `:examples` modules.

  `:live_session_name` defaults to `:armature_catalogue`. Supply distinct atom
  names when mounting more than one catalogue in a router.

  `:title` configures the shell wordmark and brand path; it defaults to "Armature".

  The catalogue also serves Armature's `armature-fonts.css` and its Barlow
  files under `armature-fonts/` below its path. Each preview that renders in
  its own document links that stylesheet, so previews draw in Barlow like the
  rest of the catalogue.

  `:token_stylesheets` lists consumer CSS paths in load order. They are read
  at request time for token values and contrast checks. Use development routes
  only and load the same stylesheets in your layout.
  """
  defmacro armature_catalogue(path, options) do
    registry = Keyword.fetch!(options, :registry)
    examples = Keyword.fetch!(options, :examples)
    token_stylesheets = Keyword.get(options, :token_stylesheets, [])
    session = Keyword.get(options, :live_session_name, :armature_catalogue)
    title = Keyword.get(options, :title, "Armature")

    quote do
      scope unquote(path), alias: false do
        import Phoenix.LiveView.Router

        live_session unquote(session),
          on_mount: [
            {Armature.Catalogue.CatalogueLive,
             {unquote(registry), unquote(examples), unquote(token_stylesheets), unquote(title)}}
          ] do
          live("/", Armature.Catalogue.CatalogueLive, :index)
        end

        get("/armature-fonts/*file", Armature.Catalogue.Fonts, [])
      end
    end
  end
end
