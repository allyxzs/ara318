defmodule ARA318.CLI do
  @moduledoc "Command-line interface for the ARA 318 binomial laboratory."

  @switches [n: :integer, p: :float, k: :integer, from: :integer, to: :integer, json: :boolean]

  def main(args) do
    case args do
      ["binomial" | options] -> run(options)
      _ -> usage()
    end
  end

  defp run(options) do
    {opts, rest, invalid} = OptionParser.parse(options, strict: @switches)

    with true <- rest == [] || {:error, "argumento inesperado: #{Enum.join(rest, " ")}"},
         true <- invalid == [] || {:error, "opção inválida: #{inspect(invalid)}"},
         {:ok, n} <- required(opts, :n),
         {:ok, p} <- required(opts, :p),
         :ok <- validate_inputs(n, p, opts),
         {:ok, report} <- build_report(n, p, opts) do
      if Keyword.get(opts, :json, false), do: print_json(report), else: print_report(report)
    else
      {:error, message} -> fail(message)
      false -> fail("argumentos inválidos; use --help para ver o formato")
    end
  end

  defp required(opts, key) do
    case Keyword.fetch(opts, key) do
      {:ok, value} -> {:ok, value}
      :error -> {:error, "faltou informar --#{key}"}
    end
  end

  defp validate_inputs(n, p, opts) do
    cond do
      n < 0 or n > 10_000 -> {:error, "--n precisa estar entre 0 e 10.000"}
      p < 0.0 or p > 1.0 -> {:error, "--p precisa estar entre 0 e 1"}
      Keyword.has_key?(opts, :k) and (Keyword.has_key?(opts, :from) or Keyword.has_key?(opts, :to)) ->
        {:error, "use --k ou o par --from/--to, não os dois"}
      Keyword.has_key?(opts, :k) and (opts[:k] < 0 or opts[:k] > n) ->
        {:error, "--k precisa estar entre 0 e n"}
      Keyword.has_key?(opts, :from) != Keyword.has_key?(opts, :to) ->
        {:error, "informe --from e --to juntos"}
      Keyword.has_key?(opts, :from) and (opts[:from] < 0 or opts[:to] > n or opts[:from] > opts[:to]) ->
        {:error, "o intervalo precisa satisfazer 0 <= from <= to <= n"}
      not Keyword.has_key?(opts, :k) and not Keyword.has_key?(opts, :from) ->
        {:error, "informe --k ou o intervalo --from/--to"}
      true -> :ok
    end
  end

  defp build_report(n, p, opts) do
    mean = ARA318.mean(n, p)
    variance = ARA318.variance(n, p)

    event =
      if Keyword.has_key?(opts, :k) do
        k = opts[:k]
        %{kind: "exactly", from: k, to: k, label: "P(X = #{k})", probability: ARA318.pmf(n, p, k), cdf: ARA318.cdf(n, p, k)}
      else
        first = opts[:from]
        last = opts[:to]
        %{kind: "range", from: first, to: last, label: "P(#{first} <= X <= #{last})", probability: ARA318.probability_in_range(n, p, first, last), cdf: ARA318.cdf(n, p, last)}
      end

    center = div(event.from + event.to, 2)
    chart_from = max(0, center - 4)
    chart_to = min(n, center + 4)
    chart = Enum.map(chart_from..chart_to, fn k -> %{successes: k, probability: ARA318.pmf(n, p, k)} end)

    {:ok, %{
      distribution: "binomial",
      trials: n,
      success_probability: p,
      event: event,
      mean: mean,
      variance: variance,
      standard_deviation: :math.sqrt(variance),
      chart: chart
    }}
  end

  defp print_report(report) do
    event = report.event

    IO.puts("╭──────────────────────────────────────────────────╮")
    IO.puts("│  ARA 318 · BINOMIAL PROBABILITY LAB               │")
    IO.puts("╰──────────────────────────────────────────────────╯")
    IO.puts(" Trials                 n = #{report.trials}")
    IO.puts(" Chance per trial       p = #{format(report.success_probability)}")
    IO.puts(" Event                  #{event.label}")
    IO.puts(" Probability            #{format(event.probability)}  (#{format(event.probability * 100)}%)")
    IO.puts(" Cumulative P(X <= #{event.to})  #{format(event.cdf)}")
    IO.puts("")
    IO.puts(" EXPECTED VALUES")
    IO.puts(" Mean                   #{format(report.mean)}")
    IO.puts(" Variance               #{format(report.variance)}")
    IO.puts(" Standard deviation    #{format(report.standard_deviation)}")
    IO.puts("")
    IO.puts(" PROBABILITY NEAR THE EVENT")

    Enum.each(report.chart, fn row ->
      bar_size = round(row.probability * 34)
      bar = String.duplicate("█", bar_size)
      marker = if row.successes >= event.from and row.successes <= event.to, do: " ◀", else: ""
      IO.puts("  k=#{String.pad_leading(Integer.to_string(row.successes), 3)}  #{String.pad_trailing(bar, 34, "·")}  #{format(row.probability)}#{marker}")
    end)
  end

  defp print_json(report), do: IO.puts(json_encode(report))

  defp json_encode(value) when is_map(value) do
    fields = Enum.map(value, fn {key, item} -> "#{json_string(to_string(key))}:#{json_encode(item)}" end)
    "{" <> Enum.join(fields, ",") <> "}"
  end

  defp json_encode(value) when is_list(value), do: "[" <> Enum.map_join(value, ",", &json_encode/1) <> "]"
  defp json_encode(value) when is_binary(value), do: json_string(value)
  defp json_encode(value) when is_float(value), do: Float.to_string(value)
  defp json_encode(value) when is_integer(value), do: Integer.to_string(value)
  defp json_encode(value) when is_atom(value), do: json_string(Atom.to_string(value))

  defp json_string(value) do
    escaped = value |> String.replace("\\", "\\\\") |> String.replace("\"", "\\\"")
    "\"" <> escaped <> "\""
  end

  defp format(value), do: :erlang.float_to_binary(value, decimals: 8)

  defp fail(message) do
    IO.puts(:stderr, "Erro: " <> message)
    System.halt(2)
  end

  defp usage do
    IO.puts("ARA 318 · laboratório de probabilidade binomial")
    IO.puts("Uso: ara318 binomial --n 10 --p 0.5 --k 4")
    IO.puts("  ou: ara318 binomial --n 10 --p 0.5 --from 3 --to 6")
    IO.puts("Opções: --n, --p, --k, --from, --to, --json")
  end
end
