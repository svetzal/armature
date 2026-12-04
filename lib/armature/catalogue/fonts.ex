defmodule Armature.Catalogue.Fonts do
  @moduledoc false
  # Serves Armature's font stylesheet and Barlow files below the catalogue's
  # path, so previews that render in their own document load Barlow without
  # the host serving anything. Only these three files are served.
  @behaviour Plug

  import Plug.Conn

  @files %{
    "armature-fonts.css" => "text/css",
    "fonts/barlow-400.woff2" => "font/woff2",
    "fonts/barlow-600.woff2" => "font/woff2"
  }

  @impl true
  def init(options), do: options

  @impl true
  def call(%{path_params: %{"file" => segments}} = conn, _options) do
    file = Enum.join(segments, "/")

    case Map.fetch(@files, file) do
      {:ok, type} ->
        conn
        |> put_resp_content_type(type, nil)
        |> send_file(200, Application.app_dir(:armature, Path.join("priv/static", file)))

      :error ->
        send_resp(conn, 404, "Not found")
    end
  end
end
