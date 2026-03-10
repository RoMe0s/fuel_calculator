defmodule FuelCalculator.Services.GetRequiredFuelAmountTest do
  use ExUnit.Case

  alias FuelCalculator.Schemas.{CalculateFuelRequest, CalculateFuelRequestStep}
  alias FuelCalculator.Services.GetRequiredFuelAmount

  test "returns expected integer" do
    # Apollo 11 Mission
    assert 51898 =
             GetRequiredFuelAmount.call(%CalculateFuelRequest{
               mass: 28801,
               flight_path: [
                 %CalculateFuelRequestStep{action: "launch", planet: "earth"},
                 %CalculateFuelRequestStep{action: "land", planet: "moon"},
                 %CalculateFuelRequestStep{action: "launch", planet: "moon"},
                 %CalculateFuelRequestStep{action: "land", planet: "earth"}
               ]
             })

    # Mars Mission
    assert 33388 =
             GetRequiredFuelAmount.call(%CalculateFuelRequest{
               mass: 14606,
               flight_path: [
                 %CalculateFuelRequestStep{action: "launch", planet: "earth"},
                 %CalculateFuelRequestStep{action: "land", planet: "mars"},
                 %CalculateFuelRequestStep{action: "launch", planet: "mars"},
                 %CalculateFuelRequestStep{action: "land", planet: "earth"}
               ]
             })

    # Passenger Ship Mission
    assert 212_161 =
             GetRequiredFuelAmount.call(%CalculateFuelRequest{
               mass: 75432,
               flight_path: [
                 %CalculateFuelRequestStep{action: "launch", planet: "earth"},
                 %CalculateFuelRequestStep{action: "land", planet: "moon"},
                 %CalculateFuelRequestStep{action: "launch", planet: "moon"},
                 %CalculateFuelRequestStep{action: "land", planet: "mars"},
                 %CalculateFuelRequestStep{action: "launch", planet: "mars"},
                 %CalculateFuelRequestStep{action: "land", planet: "earth"}
               ]
             })
  end
end
