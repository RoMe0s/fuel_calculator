defmodule FuelCalculator.Services.GetRequiredFuelAmountTest do
  use ExUnit.Case

  alias FuelCalculator.Services.GetRequiredFuelAmount

  test "returns expected integer" do
    # Apollo 11 Mission
    assert 51898 =
             GetRequiredFuelAmount.call(
               [{"launch", "earth"}, {"land", "moon"}, {"launch", "moon"}, {"land", "earth"}],
               28801
             )

    # Mars Mission
    assert 33388 =
             GetRequiredFuelAmount.call(
               [{"launch", "earth"}, {"land", "mars"}, {"launch", "mars"}, {"land", "earth"}],
               14606
             )

    # Passenger Ship Mission
    assert 212_161 =
             GetRequiredFuelAmount.call(
               [
                 {"launch", "earth"},
                 {"land", "moon"},
                 {"launch", "moon"},
                 {"land", "mars"},
                 {"launch", "mars"},
                 {"land", "earth"}
               ],
               75432
             )
  end
end
