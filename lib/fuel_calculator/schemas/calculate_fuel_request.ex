defmodule FuelCalculator.Schemas.CalculateFuelRequest do
  use Ecto.Schema

  import Ecto.Changeset

  alias FuelCalculator.Schemas.CalculateFuelRequestStep

  @primary_key false
  embedded_schema do
    field(:mass, :integer)

    embeds_many(:flight_path, CalculateFuelRequestStep)
  end

  def create_changeset(attrs \\ %{}),
    do: changeset(%__MODULE__{}, attrs)

  def changeset(%__MODULE__{} = request, attrs) do
    request
    |> cast(attrs, [:mass])
    |> validate_required([:mass])
    |> validate_number(:mass, greater_than: 0)
    |> cast_embed(:flight_path, required: true)
    |> validate_flight_path_not_empty()
  end

  defp validate_flight_path_not_empty(changeset) do
    case get_field(changeset, :flight_path) do
      [] -> add_error(changeset, :flight_path, "must have at least one step")
      _ -> changeset
    end
  end
end
