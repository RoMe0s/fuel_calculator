defmodule FuelCalculator do
  @moduledoc """
  FuelCalculator keeps the contexts that define your domain
  and business logic.

  Contexts are also responsible for managing your data, regardless
  if it comes from the database, an external API or others.
  """

  alias FuelCalculator.Services.GetRequiredFuelAmount

  @doc """
  Calculates required fuel amount.
  """
  @spec get_required_fuel_amount(steps :: list(tuple()), initial_mass :: non_neg_integer()) ::
          non_neg_integer()
  defdelegate get_required_fuel_amount(steps, initial_mass),
    to: GetRequiredFuelAmount,
    as: :call
end
