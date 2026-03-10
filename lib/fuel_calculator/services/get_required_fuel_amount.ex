defmodule FuelCalculator.Services.GetRequiredFuelAmount do
  @moduledoc """
  Calculates required fuel amount.
  """

  alias FuelCalculator.Schemas.{CalculateFuelRequest, CalculateFuelRequestStep}

  @spec call(CalculateFuelRequest.t()) :: non_neg_integer()
  def call(request) do
    total_mass =
      request.flight_path
      |> Enum.reverse()
      |> get_total_mass_with_fuel(request.mass, get_planets_gravity())

    total_mass - request.mass
  end

  defp get_planets_gravity do
    %{
      "earth" => 9.807,
      "moon" => 1.62,
      "mars" => 3.711
    }
  end

  defp get_total_mass_with_fuel(reversed_steps, initial_mass, planets_graivity) do
    Enum.reduce(reversed_steps, initial_mass, fn %CalculateFuelRequestStep{} = step, total_mass ->
      get_required_fuel_amount_recursively(step.action, total_mass, planets_graivity[step.planet])
    end)
  end

  defp get_required_fuel_amount_recursively("launch", mass, gravity) do
    required_fuel_amount =
      mass
      |> Kernel.*(gravity)
      |> Kernel.*(0.042)
      |> Kernel.-(33)
      |> Float.floor()
      |> trunc()

    if required_fuel_amount > 0 do
      mass + get_required_fuel_amount_recursively("launch", required_fuel_amount, gravity)
    else
      mass
    end
  end

  defp get_required_fuel_amount_recursively("land", mass, gravity) do
    required_fuel_amount =
      mass
      |> Kernel.*(gravity)
      |> Kernel.*(0.033)
      |> Kernel.-(42)
      |> Float.floor()
      |> trunc()

    if required_fuel_amount > 0 do
      mass + get_required_fuel_amount_recursively("land", required_fuel_amount, gravity)
    else
      mass
    end
  end
end
