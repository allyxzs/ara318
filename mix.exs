defmodule ARA318.MixProject do
  use Mix.Project

  def project do
    [
      app: :ara318,
      version: "1.0.0",
      elixir: "~> 1.14",
      start_permanent: Mix.env() == :prod,
      escript: [main_module: ARA318.CLI],
      deps: []
    ]
  end

  def application do
    [extra_applications: [:logger]]
  end
end
