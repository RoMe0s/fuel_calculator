defmodule FuelCalculator.Schemas.CalculateFuelRequestStep do
  use Ecto.Schema

  import Ecto.Changeset

  @planets ~w(earth moon mars)
  @actions ~w(launch land)

  def get_planets, do: @planets

  @primary_key false
  embedded_schema do
    field(:action, :string)
    field(:planet, :string)
  end

  def create_changeset(attrs),
    do: changeset(%__MODULE__{}, attrs)

  def changeset(%__MODULE__{} = step, attrs) do
    step
    |> cast(attrs, [:action, :planet])
    |> validate_required([:action, :planet])
    |> validate_inclusion(:action, @actions)
    |> validate_inclusion(:planet, @planets)
  end
end
