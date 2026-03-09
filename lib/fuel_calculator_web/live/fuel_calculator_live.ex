defmodule FuelCalculatorWeb.FuelCalculatorLive do
  use FuelCalculatorWeb, :live_view

  alias FuelCalculator

  def mount(_params, _session, socket) do
    {:ok,
     assign(socket,
       planets: [
         %{value: "earth", label: "Earth"},
         %{value: "moon", label: "Moon"},
         %{value: "mars", label: "Mars"}
       ],
       mass: nil,
       mass_error: nil,
       flight_path: [],
       new_action: "launch",
       new_action_error: nil,
       new_planet: "earth",
       new_planet_error: nil,
       result: nil
     )}
  end

  def handle_event("update_mass", %{"mass" => mass}, socket) do
    {mass, error} =
      case Integer.parse(mass) do
        {val, ""} when val > 0 -> {val, nil}
        {_val, ""} -> {nil, "Mass should be greater than 0"}
        _ -> {nil, "Invalid number"}
      end

    socket = assign(socket, mass: mass, mass_error: error)
    {:noreply, maybe_calculate(socket)}
  end

  def handle_event("validate", params, socket) do
    {:noreply, socket |> validate_action(params) |> validate_planet(params)}
  end

  def handle_event("add_step", _params, socket) do
    new_step = %{action: socket.assigns.new_action, planet: socket.assigns.new_planet}
    updated_path = socket.assigns.flight_path ++ [new_step]
    socket = assign(socket, :flight_path, updated_path)
    {:noreply, maybe_calculate(socket)}
  end

  def handle_event("remove_step", %{"index" => index}, socket) do
    index = String.to_integer(index)
    updated_path = socket.assigns.flight_path |> List.delete_at(index)
    socket = assign(socket, :flight_path, updated_path)
    {:noreply, maybe_calculate(socket)}
  end

  defp validate_action(socket, params) do
    {action, error} =
      if params["action"] in ["launch", "land"] do
        {params["action"], nil}
      else
        {nil, "Invalid action"}
      end

    assign(socket, new_action: action, new_action_error: error)
  end

  defp validate_planet(socket, params) do
    {planet, error} =
      if params["planet"] in ["earth", "moon", "mars"] do
        {params["planet"], nil}
      else
        {nil, "Invalid planet"}
      end

    assign(socket, new_planet: planet, new_planet_error: error)
  end

  defp maybe_calculate(socket) do
    if socket.assigns.mass && socket.assigns.mass > 0 && length(socket.assigns.flight_path) > 0 do
      calculate(socket)
    else
      assign(socket, result: nil)
    end
  end

  defp calculate(socket) do
    result =
      socket.assigns.flight_path
      |> Enum.map(&{&1.action, &1.planet})
      |> FuelCalculator.get_required_fuel_amount(socket.assigns.mass)

    assign(socket, result: result)
  end
end
