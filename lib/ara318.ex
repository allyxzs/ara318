defmodule ARA318 do
  @moduledoc """
  Binomial probability tools for a fixed number of independent trials.

  `n` is the number of trials, `p` is the probability of success in one
  trial, and `k` is the number of successes.
  """

  @doc "Probability of exactly `k` successes in `n` trials."
  def pmf(n, p, k) when n >= 0 and p >= 0.0 and p <= 1.0 do
    cond do
      k < 0 or k > n -> 0.0
      p == 0.0 -> if(k == 0, do: 1.0, else: 0.0)
      p == 1.0 -> if(k == n, do: 1.0, else: 0.0)
      true ->
        log_choose = log_combination(n, k)
        :math.exp(log_choose + k * :math.log(p) + (n - k) * :math.log(1.0 - p))
    end
  end

  @doc "Probability that the number of successes is at most `k`."
  def cdf(_n, _p, k) when k < 0, do: 0.0
  def cdf(n, _p, k) when k >= n, do: 1.0
  def cdf(n, p, k) when n >= 0 and p >= 0.0 and p <= 1.0 do
    Enum.reduce(0..k, 0.0, fn count, acc -> acc + pmf(n, p, count) end)
  end

  @doc "Probability that the number of successes is between `first` and `last`, inclusive."
  def probability_in_range(n, p, first, last) when first <= last do
    Enum.reduce(first..last, 0.0, fn count, acc -> acc + pmf(n, p, count) end)
  end

  def mean(n, p), do: n * p
  def variance(n, p), do: n * p * (1.0 - p)

  defp log_combination(_n, 0), do: 0.0
  defp log_combination(n, k) do
    smaller = min(k, n - k)

    if smaller == 0 do
      0.0
    else
      Enum.reduce(1..smaller, 0.0, fn i, acc ->
        acc + :math.log(n - smaller + i) - :math.log(i)
      end)
    end
  end
end
