defmodule FuelCalculatorWeb.FuelCalculatorLiveTest do
  use FuelCalculatorWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  test "renders initial state", %{conn: conn} do
    {:ok, _view, html} = live(conn, "/")

    assert html =~ "Fuel Calculator"
    assert html =~ "earth"
    assert html =~ "moon"
    assert html =~ "mars"
  end

  test "validates mass - negative number", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/")

    html =
      view
      |> element("form")
      |> render_change(%{"calculate_fuel_request" => %{"mass" => "-5"}})

    assert html =~ "must be greater than 0"
  end

  test "validates mass - invalid input", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/")

    html =
      view
      |> element("form")
      |> render_change(%{"calculate_fuel_request" => %{"mass" => "abc"}})

    assert html =~ "is invalid"
  end

  test "adds a step to flight path", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/")

    html =
      view
      |> element("form")
      |> render_submit(%{
        "calculate_fuel_request" => %{"new_action" => "launch", "new_planet" => "earth"}
      })

    assert html =~ "Launch"
    assert html =~ "earth"
  end

  test "removes a step from flight path", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/")

    view
    |> element("form")
    |> render_submit(%{
      "calculate_fuel_request" => %{"new_action" => "launch", "new_planet" => "earth"}
    })

    html =
      view
      |> element("button[phx-click='remove_step'][phx-value-index='0']")
      |> render_click()

    refute html =~ "phx-value-index=\"0\""
  end

  test "calculates result automatically when mass and flight path are set", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/")

    view
    |> element("form")
    |> render_submit(%{
      "calculate_fuel_request" => %{"new_action" => "launch", "new_planet" => "earth"}
    })

    html =
      view
      |> element("form")
      |> render_change(%{"calculate_fuel_request" => %{"mass" => "75000"}})

    assert html =~ "kg"
  end

  test "result is nil when flight path is empty", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/")

    html =
      view
      |> element("form")
      |> render_change(%{"calculate_fuel_request" => %{"mass" => "75000"}})

    refute html =~ "Total Fuel"
  end

  test "result is nil when mass is invalid", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/")

    view
    |> element("form")
    |> render_submit(%{
      "calculate_fuel_request" => %{"new_action" => "launch", "new_planet" => "earth"}
    })

    html =
      view
      |> element("form")
      |> render_change(%{"calculate_fuel_request" => %{"mass" => "-1"}})

    refute html =~ "Total Fuel"
  end
end
