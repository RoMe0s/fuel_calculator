defmodule FuelCalculatorWeb.FuelCalculatorLive do
  use FuelCalculatorWeb, :live_view

  alias FuelCalculator
  alias FuelCalculator.Schemas.{CalculateFuelRequest, CalculateFuelRequestStep}

  @planets CalculateFuelRequestStep.get_planets()
  @max_flight_path_steps 20

  def mount(_params, _session, socket) do
    changeset = CalculateFuelRequest.create_changeset()

    socket =
      socket
      |> assign_form(changeset)
      |> assign(planets: @planets, required_fuel_amount: nil)

    {:ok, socket}
  end

  def handle_event("validate", %{"calculate_fuel_request" => params}, socket) do
    # not sure about this conversions and hidden fields, maybe there is better approach
    current_params = changeset_to_params(socket.assigns.changeset)

    changeset =
      current_params
      |> Map.merge(params)
      |> CalculateFuelRequest.create_changeset()
      |> Map.put(:action, :validate)

    {:noreply, socket |> assign_form(changeset) |> maybe_calculate(changeset)}
  end

  def handle_event("add_step", %{"calculate_fuel_request" => params}, socket) do
    # not sure about this conversions and hidden fields, maybe there is better approach
    current_params = changeset_to_params(socket.assigns.changeset)
    current_steps = current_params["flight_path"] || []

    if length(current_steps) >= @max_flight_path_steps do
      {:noreply, socket}
    else
      new_step = %{
        "action" => params["new_action"],
        "planet" => params["new_planet"]
      }

      updated_params = Map.put(params, "flight_path", current_steps ++ [new_step])

      changeset =
        updated_params
        |> CalculateFuelRequest.create_changeset()
        |> Map.put(:action, :validate)

      {:noreply, socket |> assign_form(changeset) |> maybe_calculate(changeset)}
    end
  end

  def handle_event("remove_step", %{"index" => raw_index}, socket) do
    case Integer.parse(raw_index) do
      {index, ""} when index >= 0 ->
        # not sure about this conversions and hidden fields, maybe there is better approach
        current_params = changeset_to_params(socket.assigns.changeset)
        current_steps = current_params["flight_path"] || []
        updated_steps = List.delete_at(current_steps, index)
        updated_params = Map.put(current_params, "flight_path", updated_steps)

        changeset =
          updated_params
          |> CalculateFuelRequest.create_changeset()
          |> Map.put(:action, :validate)

        {:noreply, socket |> assign_form(changeset) |> maybe_calculate(changeset)}

      _ ->
        {:noreply, socket}
    end
  end

  defp maybe_calculate(socket, changeset) do
    if changeset.valid? do
      calculate(socket, changeset)
    else
      assign(socket, required_fuel_amount: nil)
    end
  end

  defp calculate(socket, changeset) do
    required_fuel_amount =
      changeset
      |> Ecto.Changeset.apply_changes()
      |> FuelCalculator.get_required_fuel_amount()

    assign(socket, required_fuel_amount: required_fuel_amount)
  end

  defp assign_form(socket, changeset),
    do: assign(socket, changeset: changeset, form: to_form(changeset))

  defp get_field_or_empty(changeset, field),
    do: Ecto.Changeset.get_field(changeset, field) || []

  defp changeset_to_params(changeset) do
    data = Ecto.Changeset.apply_changes(changeset)

    %{
      "mass" => data.mass,
      "flight_path" =>
        Enum.map(data.flight_path, &%{"action" => &1.action, "planet" => &1.planet})
    }
  end
end
