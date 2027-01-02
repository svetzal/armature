defmodule Armature.MixProject do
  use Mix.Project

  @version "0.10.0"
  @source_url "https://github.com/svetzal/armature"

  def project do
    [
      app: :armature,
      version: @version,
      elixir: "~> 1.15",
      elixirc_paths: elixirc_paths(Mix.env()),
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      description:
        "The structure under a Phoenix design system: levels, composition rules, " <>
          "a token contract and accessible baseline components.",
      package: package(),
      name: "Armature",
      source_url: @source_url,
      docs: docs(),
      dialyzer: [
        plt_add_apps: [:ex_unit],
        plt_local_path: "priv/plts",
        plt_core_path: "priv/plts"
      ],
      # Fixtures the integration suite compiles on purpose, not test files.
      test_ignore_filters: [~r{^integration_test/support/}],
      test_coverage: [
        summary: [threshold: 80],
        ignore_modules: [~r/^Example\./, First, Inner, Primitive]
      ]
    ]
  end

  def application do
    [extra_applications: [:logger]]
  end

  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  defp deps do
    [
      {:phoenix_live_view, "~> 1.1"},
      {:phoenix_html, "~> 4.1"},

      # Development and testing
      {:bandit, "~> 1.0", only: :test},
      {:lazy_html, ">= 0.1.0", only: :test},
      {:ex_doc, "~> 0.40", only: :dev, runtime: false},
      {:credo, "~> 1.7", only: [:dev, :test], runtime: false},
      {:mix_audit, "~> 2.1", only: [:dev, :test], runtime: false},
      {:dialyxir, "~> 1.4", only: [:dev, :test], runtime: false}
    ]
  end

  defp package do
    [
      maintainers: ["Stacey Vetzal"],
      licenses: ["MIT"],
      links: %{"GitHub" => @source_url},
      files:
        ~w(lib priv/static priv/catalogue priv/icons guides usage-rules.md usage-rules .formatter.exs mix.exs README.md CHANGELOG.md LICENSE.md)
    ]
  end

  defp docs do
    [
      main: "readme",
      source_ref: "v#{@version}",
      source_url: @source_url,
      extras: [
        "README.md",
        "guides/tokens.md",
        "guides/components.md",
        "guides/catalogue.md",
        "guides/design-library.md",
        "guides/roadmap.md",
        "CHARTER.md",
        "CHANGELOG.md",
        "LICENSE.md"
      ]
    ]
  end
end
