defmodule FuelCalculatorWeb.FuelCalculatorLiveTest do
  use FuelCalculatorWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  test "renders initial state", %{conn: conn} do
    {:ok, _view, html} = live(conn, "/")

    assert html =~ "Fuel Calculator"
    assert html =~ "Earth"
    assert html =~ "Moon"
    assert html =~ "Mars"
  end

  test "validates mass - negative number", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/")

    html =
      view
      |> element("form#mass-form")
      |> render_change(%{"mass" => "-5"})

    assert html =~ "Mass should be greater than 0"
  end

  test "validates mass - invalid input", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/")

    html =
      view
      |> element("form#mass-form")
      |> render_change(%{"mass" => "abc"})

    assert html =~ "Invalid number"
  end

  test "adds a step to flight path", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/")

    view
    |> element("form#flight-form")
    |> render_change(%{"action" => "launch", "new_planet" => "earth"})

    html =
      view
      |> element("form#flight-form")
      |> render_submit()

    assert html =~ "launch"
    assert html =~ "earth"
  end

  test "removes a step from flight path", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/")

    view
    |> element("form#flight-form")
    |> render_submit()

    html =
      view
      |> element("button[phx-click='remove_step'][phx-value-index='0']")
      |> render_click()

    refute html =~ "phx-value-index=\"0\""
  end

  test "calculates result automatically when mass and flight path are set", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/")

    view
    |> element("form#flight-form")
    |> render_submit()

    html =
      view
      |> element("form#mass-form")
      |> render_change(%{"mass" => "75000"})

    assert html =~ "kg"
  end

  test "shows error for invalid action", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/")

    html =
      view
      |> element("form#flight-form")
      |> render_change(%{"action" => "invalid"})

    assert html =~ "Invalid action"
  end

  test "shows error for invalid planet", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/")

    html =
      view
      |> element("form#flight-form")
      |> render_change(%{"planet" => "pluto"})

    assert html =~ "Invalid planet"
  end

  test "result is nil when flight path is empty", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/")

    html =
      view
      |> element("form#mass-form")
      |> render_change(%{"mass" => "75000"})

    refute html =~ "Total Fuel"
  end

  test "result is nil when mass is invalid", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/")

    view
    |> element("form#flight-form")
    |> render_submit()

    html =
      view
      |> element("form#mass-form")
      |> render_change(%{"mass" => "-1"})

    refute html =~ "Total Fuel"
  end
end
